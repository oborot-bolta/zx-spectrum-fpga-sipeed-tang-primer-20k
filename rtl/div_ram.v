// ============================================================================
// div_ram.v -- DivMMC RAM (512K = 64 banks x 8K) + ZX RAM (1 MB = 128 banks
//             x 8K, Pentagon 1024) in the 128 MB DDR3 (M1)
// ----------------------------------------------------------------------------
// Why DDR3: one 8K DivMMC bank takes four 18Kb BSRAM blocks.  The device has
// 46 blocks and 41 are already used (48K = 24, 16K ROM = 8, DivMMC ROM = 4,
// misc = 5, this RAM = 4).  A real DivMMC has 512K of RAM and esxDOS pages it
// in 8K banks with port $E3, so the only home for it on GW2A-18 is the
// external DDR3 through the Gowin DDR3 MIG (128-bit user data, one burst =
// 16 bytes).
//
// Clock domains
//   * clk = video_clk, 25.2 MHz : CPU side: 16-byte read line cache, request
//                                 queue, wait_n
//   * dc  = clk_out, ~99.6 MHz  : DDR3 MIG user interface FSM
// Crossing: one request word + a toggle in each direction.  The word is held
// stable for >=2 destination clocks before the toggle moves and the receiver
// samples it only after the synchronised toggle, so the payload needs no
// gray coding.  Only one request is inside the DDR FSM at a time.
//
// CPU behaviour (window $2000-$3FFF while the overlay is mapped):
//   read hit   -> q is the cached byte, no wait state
//   read miss  -> wait_n low until the 16-byte line comes back from DDR3
//   write      -> queued; wait_n low only while the queue is full.  The cached
//                 line is patched when it matches, so write-then-read works
//   A write is a masked DDR3 burst (one byte lane enabled), so no
//   read-modify-write is needed.  Reads and writes share one queue, so a read
//   always sees the writes queued before it.
//
// DDR3 details
//   * app_addr is a 16-bit WORD address: the Gowin MIG acquires/returns one DQ
//     (16 bits) per address, so a 128-bit user burst occupies 8 addresses.
//     Gowin IPUG281, 4.4.5: "burst_mode BL8 ... one write/read occupies 8
//     addresses".  The official Tang 20K DDR test also does addr <= addr + 8.
//     A line therefore sits at {bank, line[8:0], 3'b000}; the low 3 bits are
//     always 0 because a burst is 8 words = 16 bytes.
//   * lane 0 / mask bit 0 = lowest byte of the burst, mask bit = 1 means
//     "do not write" (the Sipeed reference ties wr_data_mask to 16'h0000)
//   * app_burst_number = 0 (single burst), burst = 1
// ============================================================================
`default_nettype none

module div_ram #(
    parameter MULTI = 0,
    // Bus-trace ring (rtl/dbg/trace_buf.v).  0 = the tr_* port below is dead
    // and the trace banks 192..255 (512 KB) are not wiped at cold start.
    parameter TRACE_EN = 0,
    // Last 16-byte line wiped at cold start.  512K DivMMC (64 x 8K) is always
    // there; the 128 x 8K ZX banks (1 MB, Pentagon 1024) exist only in a MULTI
    // build -- with MULTI=0 sys_hit is tied low and banks 64..191 cannot be
    // addressed at all.  Wiping them in a 48K build would only add ~1.3 ms to
    // the cold start and wrap the 16-bit progress field of the telemetry
    // frame (zx_top.v prog_dbg = {cold_a,1'b0}[15:0]).  A trace build wipes
    // everything through bank 255 (256 x 512 lines), so a dump can never show
    // a line from an earlier session.
    parameter [16:0] COLD_LAST = (TRACE_EN != 0) ? 17'd131071 :
                                 (MULTI != 0) ? 17'd98303 : 17'd32767,
    parameter SVC_EN = 0,
    parameter GS_EN = 0 // only behind gs_service, which partitions the clients
) (
    // ------------------------------------------------------- CPU (video_clk)
    input  wire         clk,
    input  wire         rst_n,
    input  wire         sel,          // divmmc_map (video_clk, already 2FF)
    input  wire         mapram,       // $E3 bit 6: RAM bank 3 at $0000-$1FFF
    input  wire [15:0]  addr,         // CPU address bus
    input  wire [5:0]   bank,         // $E3 bank (clk7 domain)
    input  wire         nMREQ,
    input  wire         nRD,
    input  wire         nWR,
    input  wire [7:0]   din,
    output wire [7:0]   q,            // cached byte, registered on clk
    output wire         wait_n,       // 0 = stretch the current T state
    input  wire         calib,        // init_calib_complete (dc domain)
    output wire         cold_ready,   // DDR3 wiped since reset -> CPU may run

    // ------------------------------------------------- diagnostics (M1)
    // Saturating counters for the bring-up log: they answer "did the CPU ever
    // touch the window, and did the DDR3 side ever finish the request?" -- the
    // two questions a $FF/0 read alone cannot tell apart.
    output reg  [7:0]   st_rd_req,    // read misses enqueued
    output reg  [7:0]   st_rd_ack,    // read lines installed from DDR3
    output reg  [7:0]   st_wr_req,    // writes enqueued
    output reg  [7:0]   st_wr_ack,    // writes completed by the DDR3 side
    output wire [7:0]   st_stat,      // {ddr_fault, tag_v, bank[5:0]}

    // ------------------------------------------------------ debug (zx_auto11)
    // The DDR window was completely dead in auto10 (st_rd_req = st_wr_req = 0,
    // tag_v = 0, q = $FF) although the esxDOS ROM ran: ddr_ok never went high,
    // i.e. cal_v[1] or cold_v[1] stayed low, and the cold wipe never finished.
    // These three outputs make that handshake visible in the telemetry frame.
    output wire [7:0]   dbg_cold,     // {cold_done, calib, cal_d1, dstate, cmd_rdy, wrdy}
    output wire [17:0]  dbg_prog,     // {cold_a[16:0], 1'b0}  wipe line counter
    output wire         dbg_ddr_ok,   // ddr_ok (cal_v[1] & cold_v[1] & ~ddr_fault)
    output wire         dbg_cal_v1,   // calib synchronised into the CPU domain

    // ------------------------------------------------------- DDR (clk_out)
    input  wire         dc,
    input  wire         dc_rst_n,
    output reg  [27:0]  app_addr,
    output reg  [2:0]   app_cmd,
    output wire         app_cmd_en,
    input  wire         app_cmd_rdy,
    output reg  [127:0] app_wdata,
    output reg  [15:0]  app_wmask,
    output wire         app_wen,
    output wire         app_wend,
    input  wire         app_wrdy,
    input  wire [127:0] app_rdata,
    input  wire         app_rvalid,

    // Optional ZX RAM decode, synchronous with clk and held through WAIT.
    input  wire         sys_sel,
    input  wire [6:0]   sys_bank,     // physical 8K page 0..127, independent
                                      // of addr[15:13]

    // Service full lines (clk). Hold valid and payload until valid && ready.
    // Out-of-range banks are never ready. Read data is valid with done.
    input  wire         svc_valid,
    output wire         svc_ready,
    input  wire         svc_write,
    input  wire [10:0]  svc_bank,
    input  wire [8:0]   svc_line,
    input  wire [127:0] svc_wdata,
    output reg          svc_done,
    output reg  [127:0] svc_rdata,

    // Trace full lines (clk). Same handshake as the service port, lowest
    // priority. Only the trace banks 192..255 are reachable; with TRACE_EN = 0
    // tr_ready is tied low, so the port can be left unconnected.
    input  wire         tr_valid,
    output wire         tr_ready,
    input  wire         tr_write,
    input  wire [14:0]  tr_line,
    input  wire [127:0] tr_wdata,
    output reg          tr_done,
    output reg [127:0]  tr_rdata
);
    localparam [2:0] CMD_WR = 3'd0;
    localparam [2:0] CMD_RD = 3'd1;

    // =====================================================================
    // CPU side: synchronisers, cache, queue
    // =====================================================================
    reg  [1:0] cal_v   = 2'b00;
    reg  [5:0] bank_s1 = 6'd0, bank_s2 = 6'd0;
    reg        cold_fail = 1'b0;       // dc domain: failed wipe or abandoned transaction
    reg  [1:0] wipe_fail_v = 2'b00;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cal_v   <= 2'b00;
            bank_s1 <= 6'd0;
            bank_s2 <= 6'd0;
            wipe_fail_v <= 2'b00;
        end else begin
            cal_v   <= {cal_v[0], calib};
            bank_s1 <= bank;
            bank_s2 <= bank_s1;
            wipe_fail_v <= {wipe_fail_v[0], cold_fail};
        end
    end

    // ---- DDR health ------------------------------------------------------
    // If the DDR3 stops answering (a read or a full write queue unserved for
    // 4096 clk ~ 162 us; a real DDR3 access, refresh included, is < 1 us), or
    // the MIG loses calibration after it has once been up, ddr_fault latches:
    // the overlay window then behaves like the pre-calibration case ($FF, no
    // wait states, requests dropped) and the CPU keeps running instead of
    // hanging -- and, worse, of being handed bytes of a foreign cache line.
    // Only a board reset clears the flag.
    reg  [11:0] stuck_cnt = 12'd0;
    reg         ddr_fault = 1'b0;
    reg         cal_ever  = 1'b0;
    reg  [3:0]  cal_lost  = 4'd0;      // consecutive cal_v low samples (16 clk)

    wire       ddr_ok = cal_v[1] & cold_v[1] & ~wipe_fail_v[1] & ~ddr_fault;
    wire [5:0] bank_v = bank_s2;

    // Cold-start gate: the DDR3 keeps its contents across an FPGA
    // reconfiguration (and across a board reset -- the MIG is reset, the SDRAM
    // is not), while the esxDOS boot marker at $3B1D lives in that very RAM.
    // A stale $AA there sends the ROM down its "already initialised" short
    // path, which calls into RAM code that was never installed.  So the DDR
    // side wipes all 64 x 8K DivMMC banks and, in a MULTI build, the 128 x 8K
    // ZX banks too (1.5 MB) to zero after calibration, and the CPU is held in
    // reset until that wipe has finished (cold_ready).  This reproduces a real
    // power-on: marker absent -> full esxDOS init.  The wipe costs ~2 ms in a
    // MULTI build (~0.66 ms for DivMMC only) at ~2 clk_out cycles per 16-byte
    // line; calibration dominates the 1.6 s cold start.
    reg [1:0]  cold_v = 2'b00;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) cold_v <= 2'b00;
        else        cold_v <= {cold_v[0], cold_done};
    assign cold_ready = cold_v[1];

    // ---- 16-byte line cache, one entry (a Z80 fetch stream is sequential) ----
    reg  [7:0] line [0:15];
    reg  [16:0] tag  = 17'd0;          // {physical bank[7:0], offset[12:4]}
    reg         tag_v = 1'b0;
    // Set for one clk while the line array is being written from fill_data.
    // During that cycle the tag already matches but the line still holds the
    // old bytes, so `hit` must stay low: it would hand the CPU stale data and
    // it would also make rd_miss fire again for the same line.
    reg         tag_upd = 1'b0;

    // $0000-$1FFF is DivMMC RAM bank 3 while mapram is set: the CPLD forces
    // bankout=011 whenever A13=0 (divmmc.vhd:222), so both the cache tag and
    // the DDR3 word must use bank 3 there, not the $E3 bank.
    // Number of 8K banks in DDR3: 64 DivMMC + 128 ZX = 192, so the physical
    // bank index is 8 bits wide (0..191).  The +64 is a full 8-bit operation:
    // 64+127 = 191 does not fit a 7-bit sum and would silently wrap to 63
    // (caught by the sys_bank=127 / DDR3 bank 191 case in tb_div_ram).
    wire sys_hit = (MULTI == 1) && sys_sel;
    wire div_sel = sel & ~sys_hit;
    wire mapram_hit = div_sel & mapram & (addr[15:14] == 2'b00) & ~addr[13];
    wire [7:0] sys_phys = 8'd64 + {1'b0, sys_bank};
    wire [7:0] cur_bank = sys_hit ? sys_phys :
                          mapram_hit ? 8'd3 : {2'b00, bank_v};

    wire [16:0] cur_tag = {cur_bank, addr[12:4]};
    // `line_match`: the cache holds this line (data valid next clk in tag_upd).
    // `hit`: the cache may hand the byte to the CPU right now.
    wire        line_match = tag_v & (tag == cur_tag);
    wire        hit        = line_match & ~tag_upd;

    reg  [7:0]  q_r = 8'h00;
    always @(posedge clk) q_r <= line[addr[3:0]];

    // Until the DDR3 is calibrated the window reads as $FF and never stalls.
    assign q = ddr_ok ? q_r : 8'hFF;

    // ---- request generation ----
    wire ram_sel = sys_hit |
                   (div_sel & (addr[15:13] == 3'b001)) | // $2000-$3FFF, overlay
                   mapram_hit;                         // $0000-$1FFF, bank 3
    wire rd_stb  = ~nMREQ & ~nRD;                      // memory read level
    wire wr_stb  = ~nMREQ & ~nWR;                      // memory write level

    // The CPLD never writes the DivMMC RAM through the $0000-$1FFF window
    // ("not a(13)" in ramwr, divmmc.vhd:165), and it locks bank 3 out of the
    // $2000-$3FFF window while mapram is active ("not conmem and mapram and
    // bank3").  `mapram` arrives here already ANDed with ~conmem.
    wire wr_block = mapram_hit |
                    (div_sel & mapram & (bank_v == 6'd3) & (addr[15:13] == 3'b001));

    reg         wr_taken = 1'b0;                       // this write was queued
    reg         rd_pend  = 1'b0;                       // read waiting for data
    reg  [16:0] rd_tag   = 17'd0;

    // `~tag_upd` is what keeps one miss to one DDR read: in the cycle after a
    // fill the tag already matches but `hit` is still low, and without this
    // term a CPU read that is still stretched would enqueue a second read of
    // the same line (rtl review 12.12.2026).
    wire rd_miss = rd_stb & ram_sel & ddr_ok & ~hit & ~tag_upd & ~rd_pend;
    wire wr_new  = wr_stb & ram_sel & ddr_ok & ~wr_taken & ~wr_block;

    // A read ack is being consumed in this cycle: the whole line is about to be
    // replaced from fill_data, so a cache patch now would be overwritten.
    wire fill_now = (ack_ff[1] != ack_seen) & m_busy & (rq_src == 2'd0) & rq_word[29];

    // A T state is stretched only in these two cases (see "wait states" below).
    wire rd_need = rd_stb & ram_sel & ddr_ok & ~hit;   // miss, fill in flight
    wire wr_need = wr_stb & ram_sel & ddr_ok & ~wr_taken & ~wr_block & q_full;

    // request word: {rd, bank[7:0], addr[12:0], byte}
    wire [29:0] rd_word = {1'b1, cur_bank, addr[12:0], 8'h00};
    wire [29:0] wr_word = {1'b0, cur_bank, addr[12:0], din};

    // ---- 4-entry request queue (single clock, plain binary pointers) ----
    reg [29:0] qfifo [0:3];
    reg [2:0]  qw = 3'd0, qr = 3'd0;
    wire q_empty = (qw == qr);
    wire q_full  = (qw[2] != qr[2]) && (qw[1:0] == qr[1:0]);

    // ---- mailbox to the DDR domain ----
    reg [29:0] rq_word  = 30'd0;       // stable while the toggle is in flight
    // Same bundled-data CDC as rq_word.  Owner, and owner 1 also becomes
    // physical bank bit 8: 0 = CPU FIFO (banks 0..191), 1 = service
    // (256..415/511), 2 = trace (192..255).
    reg  [1:0] rq_src   = 2'd0;
    reg [127:0] rq_sdata;
    reg        m_busy   = 1'b0;
    reg        rq_tog   = 1'b0;
    reg  [1:0] ack_ff   = 2'b00;
    reg        ack_seen = 1'b0;

    // Bypass the CPU FIFO only when even this edge's enqueue is idle.
    assign svc_ready = (SVC_EN != 0) && ddr_ok && cold_ready &&
                       !m_busy && q_empty && !rd_miss && !wr_new &&
                       (svc_bank >= 11'd256) && (svc_bank <= (GS_EN ? 11'd511 : 11'd415));

    // The trace must never take the slot an enqueue or the service port needs,
    // and it must not depend on svc_ready (no combinational loop): svc_ready
    // above only looks at the CPU side and m_busy.  Priority is not zero
    // interference: a trace line already in the mailbox when the CPU misses on
    // the next clk delays that fill until the trace transaction completes;
    // DDR backpressure can extend this delay.
    assign tr_ready = (TRACE_EN != 0) && ddr_ok && cold_ready &&
                      !m_busy && q_empty && !rd_miss && !wr_new &&
                      !(svc_valid && svc_ready);

    // ---- watchdog --------------------------------------------------------
    wire [29:0] qhead = qfifo[qr[1:0]];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            qw       <= 3'd0;
            qr       <= 3'd0;
            rd_pend  <= 1'b0;
            wr_taken <= 1'b0;
            tag_v    <= 1'b0;
            tag_upd  <= 1'b0;
            m_busy   <= 1'b0;
            rq_src   <= 2'd0;
            svc_done <= 1'b0;
            svc_rdata <= 128'd0;
            tr_done  <= 1'b0;
            tr_rdata <= 128'd0;
            rq_tog   <= 1'b0;
            ack_ff   <= 2'b00;
            ack_seen <= 1'b0;
            stuck_cnt <= 12'd0;
            ddr_fault <= 1'b0;
            cal_ever  <= 1'b0;
            cal_lost  <= 4'd0;
            st_rd_req <= 8'd0;
            st_rd_ack <= 8'd0;
            st_wr_req <= 8'd0;
            st_wr_ack <= 8'd0;
        end else begin
            ack_ff <= {ack_ff[0], ack_tog};
            svc_done <= 1'b0;
            tr_done  <= 1'b0;
            tag_upd <= 1'b0;

            // one write per T2: drop the flag when the strobe ends
            if (!wr_stb) wr_taken <= 1'b0;

            // ---- enqueue ----
            if (rd_miss && !q_full) begin
                qfifo[qw[1:0]] <= rd_word;
                qw       <= qw + 3'd1;
                rd_pend  <= 1'b1;
                rd_tag   <= cur_tag;
                if (st_rd_req != 8'hFF) st_rd_req <= st_rd_req + 8'd1;
            end else if (wr_new && !q_full) begin
                qfifo[qw[1:0]] <= wr_word;
                qw       <= qw + 3'd1;
                wr_taken <= 1'b1;
                if (line_match & ~fill_now) line[addr[3:0]] <= din; // write-through patch
                if (st_wr_req != 8'hFF) st_wr_req <= st_wr_req + 8'd1;
            end

            // ---- mailbox: pop one request, wait for its ack ----
            // Priority: the CPU FIFO, then the service port, then the trace.
            // The trace only ever writes a whole line, and it is dropped (by
            // tr_ready) rather than queued when either of the other two needs
            // this slot.
            if (!m_busy && !q_empty) begin
                rq_word <= qhead;
                rq_src  <= 2'd0;
                m_busy  <= 1'b1;
                rq_tog  <= ~rq_tog;
                qr      <= qr + 3'd1;
            end else if (svc_valid && svc_ready) begin
                rq_word  <= {~svc_write, svc_bank[7:0], svc_line, 12'd0};
                rq_src   <= 2'd1;
                rq_sdata <= svc_wdata;
                m_busy   <= 1'b1;
                rq_tog   <= ~rq_tog;
            end else if (tr_valid && tr_ready) begin
                rq_word  <= {~tr_write, 8'd192 + {2'd0, tr_line[14:9]},
                             tr_line[8:0], 4'd0, 8'h00};
                rq_src   <= 2'd2;
                rq_sdata <= tr_wdata;
                m_busy   <= 1'b1;
                rq_tog   <= ~rq_tog;
            end

            // ---- ack from the DDR domain (consumed whether busy or not) ----
            if (ack_ff[1] != ack_seen) begin
                ack_seen <= ack_ff[1];
                if (m_busy) begin
                    m_busy <= 1'b0;
                    if (rq_src == 2'd1) begin
                        // Only the service owner completes on svc_done: the
                        // gs_service/TRD clients clear their request on it, so
                        // a trace ack must not be seen as theirs.
                        svc_done <= !GS_EN || !ddr_fault;
                        if (rq_word[29]) svc_rdata <= fill_data;
                    end else if (rq_src == 2'd2) begin
                        // The trace owner completes only tr_done: svc_done here
                        // would tear the gs_service/TRD client's request.
                        tr_done <= 1'b1;
                        if (rq_word[29]) tr_rdata <= fill_data;
                    end else if (rq_word[29]) begin
                        // read: install the 16-byte line (fill_data is stable)
                        line[ 0] <= fill_data[  7:  0];
                        line[ 1] <= fill_data[ 15:  8];
                        line[ 2] <= fill_data[ 23: 16];
                        line[ 3] <= fill_data[ 31: 24];
                        line[ 4] <= fill_data[ 39: 32];
                        line[ 5] <= fill_data[ 47: 40];
                        line[ 6] <= fill_data[ 55: 48];
                        line[ 7] <= fill_data[ 63: 56];
                        line[ 8] <= fill_data[ 71: 64];
                        line[ 9] <= fill_data[ 79: 72];
                        line[10] <= fill_data[ 87: 80];
                        line[11] <= fill_data[ 95: 88];
                        line[12] <= fill_data[103: 96];
                        line[13] <= fill_data[111:104];
                        line[14] <= fill_data[119:112];
                        line[15] <= fill_data[127:120];
                        tag      <= rd_tag;
                        tag_v    <= 1'b1;
                        tag_upd  <= 1'b1;
                        rd_pend  <= 1'b0;
                        if (st_rd_ack != 8'hFF) st_rd_ack <= st_rd_ack + 8'd1;
                    end else begin
                        if (st_wr_ack != 8'hFF) st_wr_ack <= st_wr_ack + 8'd1;
                    end
                end
            end

            // ---- DDR health ---------------------------------------------------
            // Calibration was up and went away, or a T state has been waiting
            // on the DDR for 4095 clk (~162 us): latch the fault.  From then
            // on ddr_ok = 0, so q reads $FF, no wait state is asserted and no
            // request is enqueued -- the machine stays usable, the overlay is
            // simply dead until a board reset.
            // A single low sample of the 2FF is not a lost calibration: an
            // asynchronous reset glitch or a CDC skew can drop one sample and
            // would otherwise kill the overlay for the whole session.  Require
            // 16 in a row (640 ns) -- a real MIG loss stays low forever.
            if (~cal_v[1]) begin
                if (cal_lost != 4'hF)      cal_lost  <= cal_lost + 4'd1;
                else if (cal_ever)         ddr_fault <= 1'b1;
            end else
                cal_lost <= 4'd0;
            if (ddr_ok) cal_ever <= 1'b1;

            // The DDR-side wipe gave up (MIG stopped accepting commands):
            // latch it here, where ddr_fault lives.
            if (wipe_fail_v[1]) ddr_fault <= 1'b1;

            // Bound every outstanding transfer, not only a CPU wait: a service
            // transaction taken by the mailbox (m_busy) blocks the port even
            // while the ZX only polls $F3 from ROM, so it must time out too.
            if (m_busy ? (ack_ff[1] == ack_seen) : (rd_need | wr_need)) begin
                if (stuck_cnt != 12'hFFF) stuck_cnt <= stuck_cnt + 12'd1;
                else                      ddr_fault <= 1'b1;
            end else begin
                stuck_cnt <= 12'd0;
            end
        end
    end

    // ---- wait states ----
    assign wait_n = ~(rd_need | wr_need);

    assign st_stat = {ddr_fault, tag_v, bank_v};

    // =====================================================================
    // DDR side (clk_out): one transaction at a time, valid/ready
    // =====================================================================
    // The Gowin MIG user interface has two ready/valid pairs:
    //   cmd_en    & cmd_ready    -- command accepted (addr/cmd stable then);
    //   wr_data_en& wr_data_rdy  -- one 128-bit write beat accepted, and
    //                               wr_data_end marks the burst's last beat.
    // auto11 proved the old split sequence wrong: the MIG accepted three write
    // commands (cold_a 0..2) and then held cmd_ready low forever -- it wedged
    // waiting for the write data of an accepted command.  The Sipeed DDR3
    // reference (tester.v) drives cmd_en and wr_data_en in the SAME clock,
    // gated by both ready lines, with app_burst_number = 0 (one 128-bit beat).
    // So a transaction presents address, command and data together and is
    // accepted only in a cycle where every required ready line is high.  The
    // enables are combinational from the registered `pres` flag, which keeps
    // them on exactly the sampled edge (a registered pulse one cycle later
    // could miss the window when rdy falls).
    reg  [1:0]   cal_d     = 2'b00;
    reg  [1:0]   rtg       = 2'b00;
    reg          rtg_seen  = 1'b0;
    reg  [2:0]   dstate    = 3'd0;
    reg  [127:0] fill_data = 128'd0;
    reg          ack_tog   = 1'b0;
    reg          pres      = 1'b0;      // a transaction is presented to the MIG
    reg          tx_rd     = 1'b0;      // 1 = read, 0 = write

    // Cold-start wipe (see cold_ready above): COLD_LAST+1 lines x 16 zero
    // bytes.  MULTI wipes 98304 lines = 1.5 MB = 64 x 8K DivMMC (banks 0..63)
    // plus 128 x 8K ZX RAM (banks 64..191); a 48K build wipes only the 32768
    // DivMMC lines, because it never addresses the ZX banks.  Mask 0 = write
    // every lane.  COLD_LAST is a module parameter (see header).
    reg          cold_done = 1'b0;
    reg  [16:0]  cold_a    = 17'd0;
    // 17 bits: bit 16 is the timeout flag itself, so the stop condition is one
    // bit instead of a 16-input compare into every enable (that path was at
    // the 100 MHz ddr_clk limit).
    reg  [16:0]  cold_stk  = 17'd0;     // cycles without progress (MIG wedge)

    wire [7:0]  w_bank = rq_word[28:21];
    wire [12:0] w_off  = rq_word[20:8];
    wire [7:0]  w_dat  = rq_word[7:0];

    // A write needs both channels, a read only the command channel.
    wire tx_acc = pres & app_cmd_rdy & (tx_rd | app_wrdy);

    assign app_cmd_en = tx_acc;
    assign app_wen    = pres & ~tx_rd & app_cmd_rdy & app_wrdy;
    assign app_wend   = app_wen;

    // dc_rst_n is the raw board reset: synchronise its release into clk_out
    // (async assert, sync deassert), otherwise the FSM could leave reset on a
    // metastable edge.  The MIG itself is reset from the same async signal.
    reg [1:0] dc_rst_ff = 2'b00;
    always @(posedge dc or negedge dc_rst_n)
        if (!dc_rst_n) dc_rst_ff <= 2'b00;
        else           dc_rst_ff <= {dc_rst_ff[0], 1'b1};
    wire dc_rst_s = dc_rst_ff[1];

    always @(posedge dc or negedge dc_rst_s) begin
        if (!dc_rst_s) begin
            cal_d      <= 2'b00;
            rtg        <= 2'b00;
            rtg_seen   <= 1'b0;
            dstate     <= 3'd0;
            ack_tog    <= 1'b0;
            app_addr   <= 28'd0;
            app_cmd    <= CMD_WR;
            app_wdata  <= 128'd0;
            app_wmask  <= 16'hFFFF;
            cold_done  <= 1'b0;
            cold_a     <= 17'd0;
            cold_stk   <= 17'd0;
            cold_fail  <= 1'b0;
            pres       <= 1'b0;
            tx_rd      <= 1'b0;
        end else begin
            cal_d <= {cal_d[0], calib};
            rtg   <= {rtg[0], rq_tog};

            if (cold_fail) begin
                // Terminal until board reset. Only successful wipe completion
                // may assert cold_done; never race two independent CDC flags.
                pres <= 1'b0;
                dstate <= 3'd0;
            end else if (!cal_d[1]) begin
                // An abandoned request cannot be acknowledged safely. Report
                // a sticky failure even if cal_v misses the short dip.
                if (cold_done && (dstate != 0 || rtg[1] != rtg_seen))
                    cold_fail <= 1'b1;
                rtg_seen <= rtg[1];
                pres     <= 1'b0;
                dstate   <= 3'd0;
                cold_stk <= 17'd0;
            end else if (!cold_done) begin
                // ---- cold-start wipe: zero the whole ZX region (1.5 MB) ------
                // No CPU request can arrive here: the CPU is held in reset
                // until cold_ready, and ddr_ok is low in the meantime.
                rtg_seen <= rtg[1];
                if (!pres) begin
                    app_addr  <= {cold_a, 3'b000};
                    app_cmd   <= CMD_WR;
                    app_wdata <= 128'd0;
                    app_wmask <= 16'h0000;      // mask 0 = write every lane
                    tx_rd     <= 1'b0;
                    pres      <= 1'b1;
                    cold_stk  <= 17'd0;
                end else if (tx_acc) begin
                    pres <= 1'b0;
                    if (cold_a == COLD_LAST) cold_done <= 1'b1;
                    else                     cold_a    <= cold_a + 17'd1;
                end else if (!cold_stk[16]) begin
                    cold_stk <= cold_stk + 17'd1;
                end else begin
                    // Commands stopped being accepted: the MIG is wedged.
                    // Give up, keep the overlay window dead (ddr_ok stays
                    // low) and let the CPU-side timeout release the CPU.
                    cold_fail <= 1'b1;
                    pres      <= 1'b0;
                end
            end else case (dstate)
            3'd0: if (rtg[1] != rtg_seen) begin
                rtg_seen  <= rtg[1];
                // 16-bit WORD address, 8 words per 128-bit line (16 B):
                // bank stride 4096 words = 8 KB, line stride 8 words = 16 B.
                // CPU 0..191, two TRD slots 256..415, optional GS 416..511.
                app_addr  <= {7'd0, (rq_src == 2'd1), w_bank, w_off[12:4], 3'b000};
                app_cmd   <= rq_word[29] ? CMD_RD : CMD_WR;
                app_wdata <= (rq_src != 2'd0) ? rq_sdata : ({120'd0, w_dat} << {w_off[3:0], 3'b000});
                app_wmask <= (rq_src != 2'd0) ? 16'h0000 : ~(16'h0001 << w_off[3:0]);
                tx_rd     <= rq_word[29];
                pres      <= 1'b1;
                dstate    <= 3'd1;
            end

            3'd1: if (tx_acc) begin                 // command+data accepted
                pres   <= 1'b0;
                dstate <= tx_rd ? 3'd2 : 3'd3;
            end

            3'd2: if (app_rvalid) begin             // read data
                fill_data <= app_rdata;
                dstate    <= 3'd3;
            end

            3'd3: begin
                ack_tog <= ~ack_tog;
                dstate  <= 3'd0;
            end

            default: dstate <= 3'd0;
            endcase
        end
    end

    // --------------------------------------------------------- debug (auto11)
    // The wipe state lives in the clk_out domain, the telemetry sampler in the
    // video_clk domain, so every multi-bit value is 2FF-synchronised here.
    wire [7:0]  dbg_cold_dc = {cold_done, pres, calib, dstate,
                               app_cmd_rdy, app_wrdy};
    reg  [7:0]  dbg_cold_m  = 8'd0, dbg_cold_s = 8'd0;
    reg  [17:0] dbg_prog_m  = 18'd0, dbg_prog_s = 18'd0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dbg_cold_m <= 8'd0;  dbg_cold_s <= 8'd0;
            dbg_prog_m <= 18'd0; dbg_prog_s <= 18'd0;
        end else begin
            dbg_cold_m <= dbg_cold_dc;
            dbg_cold_s <= dbg_cold_m;
            dbg_prog_m <= {cold_a, 1'b0};
            dbg_prog_s <= dbg_prog_m;
        end
    end

    assign dbg_cold   = dbg_cold_s;
    assign dbg_prog   = dbg_prog_s;
    assign dbg_ddr_ok = ddr_ok;
    assign dbg_cal_v1 = cal_v[1];

endmodule

`default_nettype wire
