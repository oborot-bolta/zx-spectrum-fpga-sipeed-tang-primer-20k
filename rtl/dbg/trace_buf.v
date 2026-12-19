`default_nettype none
// ============================================================================
//  trace_buf.v -- M3 bus-trace ring in DDR3, plus a one-shot UART dump
// ----------------------------------------------------------------------------
//  The Z80 core is vendored unmodified (rtl/cpu/tv80/PROVENANCE.md): AF/BC/DE/
//  HL/SP live in tv80_reg.v and never reach the bus, so a record is a snapshot
//  of a fetch, not a register dump.  One record = one accepted M1:
//
//      byte 0..1  PC of the fetch (addr at opcode_accept)
//      byte 2     opcode byte the CPU sampled (di at the same edge)
//      byte 3     context, see below
//      byte 4     page_rb, the $7FFD latch readback
//      byte 5     {sys_sel, div_mapram, div_bank[5:0]}
//      byte 6..7  free-running count of accepted M1, low 16 bits
//
//  Context bits
//      [0] DivMMC overlay mapped at the fetch (div_map_v)
//      [1] TR-DOS window effective (trdos_eff)
//      [2] DivMMC automap reason latched (div_automap)
//      [3] DivMMC conmem, $E3 bit 7 (div_conmem)
//      [4] this fetch follows a sampled NMI
//      [5] /INT was low at the fetch
//      [6] the fetch was stretched (/WAIT was seen low since the last M1)
//      [7] a record was dropped since the previous stored one
//
//  Two records fill one 16-byte DDR3 line, so one line is one burst.  The ring
//  uses banks 192..255 (512 KB = 32768 lines), the only range no other client
//  of div_ram touches (DivMMC 0..63, ZX RAM 64..191, .TRD 256..415, GS
//  416..511).  With TRACE_EN, div_ram's cold start wipes these banks too.
//  START resets the metadata; dumps include only lines committed in the
//  current session, in oldest-to-newest order.
//
//  Capture policy: by default only control-flow discontinuities -- the next PC
//  is outside prev+1..prev+4 -- plus the first fetch after START and the fetch
//  that follows an NMI.  Every-M1 capture (full=1) keeps 65536 records (~75 ms
//  at 4 T per M1; one M1 per instruction, so usually ~200 ms); the filter
//  keeps the edges, which is what a crash is made of, and decimation would
//  destroy them.
//
//  This module never *asks* the CPU to wait.  A record that cannot be stored is
//  dropped and counted, and the writer yields the mailbox to the CPU queue and
//  to the service port in div_ram's arbitration.  What priority cannot remove:
//  a trace line that is already in the mailbox delays the next CPU fill by that
//  one transaction; DDR backpressure can extend this delay.
//
//  Dump framing while tx_hold is high (this module owns the UART):
//      AA 5A 54 01 n_lo n_hi first_lo first_hi lost_lo lost_hi
//      n x 16 bytes, oldest line first
//      AA 5A 54 02
//  `n` counts 16-byte lines, `first` is the line index of the oldest one.
// ============================================================================

module trace_buf #(
    parameter [15:0] RING_LINES = 16'd32768,   // 64 banks x 512 lines
    parameter [15:0] DUMP_LINES = 16'd2048,    // 32 KB per request
    parameter integer UART_DIV  = 219          // 25.2 MHz / 115200
) (
    input  wire         clk,
    input  wire         rst_n,

    // ---- capture side (video_clk) ----
    input  wire         m1,          // one clk pulse per accepted M1
    input  wire [15:0]  pc,
    input  wire [7:0]   op,
    input  wire [7:0]   page,
    input  wire [7:0]   bank,
    input  wire [3:0]   ctx,         // {conmem, automap, trdos_eff, div_map}
    input  wire         wait_now,    // /WAIT was low since the previous M1
    input  wire         int_req,     // /INT low
    input  wire         nmi,         // 1-clk pulse: NMI sampled
    input  wire         start,       // 1-clk pulse: begin a fresh session
    input  wire         stop,        // 1-clk pulse: stop capturing
    input  wire         dump_req,    // 1-clk pulse: stop and dump
    input  wire         full,        // level latched at START

    output wire         active,
    output wire         dumping,
    output wire         lost,
    output wire         full_mode,   // the capture mode latched at START
    output wire         tx_hold,     // this module drives the UART
    output wire         txd,
    input  wire         stat_busy,   // stat_log is inside a frame (clk_27)
    input  wire         ddr_fault,

    // ---- DDR line port, shared with div_ram ----
    output wire         tr_valid,    // hold until tr_valid && tr_ready
    input  wire         tr_ready,
    output wire         tr_write,    // 1 = store tr_wdata, 0 = fetch a line
    output wire [14:0]  tr_line,
    output wire [127:0] tr_wdata,
    input  wire         tr_done,     // 1-clk pulse; tr_rdata is valid on a read
    input  wire [127:0] tr_rdata
);

    localparam integer RING = RING_LINES;
    localparam integer RDMX = DUMP_LINES;

    localparam [2:0] D_IDLE = 3'd0, D_WAIT = 3'd1, D_BYT = 3'd2,
                     D_BUSY = 3'd3, D_FALL = 3'd4, D_RD  = 3'd5,
                     D_RDD  = 3'd6;
    localparam [1:0] S_HDR = 2'd0, S_LIN = 2'd1, S_TRL = 2'd2;
    localparam [1:0] W_IDLE = 2'd0, W_PRES = 2'd1, W_DONE = 2'd2;

    // ------------------------------------------------------------- status
    reg         active_r, dumping_r, full_r, tx_hold_r, start_wait;
    reg [15:0]  lost_cnt;
    reg [15:0]  m1_cnt;
    reg [15:0]  prev_pc;
    reg         have_prev, nmi_pend, lost_tail;

    assign active  = active_r;
    assign dumping = dumping_r;
    assign lost    = (lost_cnt != 16'd0);
    assign full_mode = full_r;
    assign tx_hold = tx_hold_r;

    // ------------------------------------------------------------ capture
    reg [63:0]  s_lo;                 // first record of the current line
    reg         s_half;               // 0 = s_lo empty, 1 = s_lo holds record 0
    // Two-line store queue as a small FIFO with independent pointers.  A shift
    // register needs the capture and the writer to agree on which slot the
    // incoming line takes in the very cycle the front slot is drained; a line
    // pushed in that cycle used to be overwritten and lost uncounted.
    reg [127:0] qmem [0:1];
    reg [1:0]   qwp, qrp;             // 2-bit write/read pointers (wrap mod 2)
    wire [1:0]  qcnt    = qwp - qrp;  // 0..2 whole lines queued
    wire        f_empty = (qcnt == 2'd0);
    wire        f_full  = (qcnt == 2'd2);

    wire [16:0] pcn  = {1'b0, pc};
    wire [16:0] pvn  = {1'b0, prev_pc};
    wire        seq  = (pcn > pvn) && (pcn <= pvn + 17'd4);
    // `m1` qualifies the whole predicate: it is a one-clock pulse in the design
    // (opcode_accept), while `~seq` would otherwise stay true for the whole
    // fetch and store the same record on every clock.
    wire        take = m1 && active_r && ~dumping_r &&
                       (full_r ? 1'b1 : (~have_prev || ~seq || nmi_pend));
    wire [7:0]  rctx = {lost_tail, wait_now, int_req, nmi_pend, ctx};
    wire [63:0] rec  = {m1_cnt, bank, page, rctx, op, pc};

    // ------------------------------------------------------------- writer
    reg [1:0]   wst;
    reg [14:0]  wr_line;
    reg [15:0]  written;              // complete lines stored since START
    reg [127:0] wdata_r;
    reg         wr_valid;

    // --------------------------------------------------------------- dump
    reg [2:0]   dst;
    reg [1:0]   sect;
    reg [4:0]   bcnt;
    reg [15:0]  left;
    reg [14:0]  rd_line;
    reg [79:0]  hdr;
    reg [31:0]  trl;
    reg [127:0] cur_sh;
    reg         rd_valid;
    reg         tx_send;
    reg  [7:0]  tx_data;
    wire        tx_busy;

    wire [15:0] dcount  = (written > DUMP_LINES) ? DUMP_LINES : written;
    // RING is a power of two, but the subtraction itself is mod 2^15, so mask
    // it: with the real RING_LINES = 32768 the mask is a no-op, and a small
    // ring in a testbench gets a real modulo instead of a huge index.
    localparam [14:0] RMASK = RING_LINES - 16'd1;
    wire [14:0] dfirst  = (wr_line - dcount[14:0]) & RMASK;  // mod RING
    wire [14:0] rd_next = (rd_line == RING - 1) ? 15'd0 : rd_line + 15'd1;
    wire        rd_phase = (dst == D_RD) || (dst == D_RDD);

    // stat_log runs on the always-on 27 MHz clock; its frame marker is only
    // sampled here, the 64-idle-clock rule below covers the synchroniser.
    reg  [1:0]  sb_ff;
    reg  [7:0]  sb_idle;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sb_ff   <= 2'b00;
            sb_idle <= 8'd0;
        end else begin
            sb_ff <= {sb_ff[0], stat_busy};
            // Pre-DUMP idle history does not cover hold's CDC latency.
            if (dump_req || sb_ff[1]) sb_idle <= 8'd0;
            else if (sb_idle != 8'hFF) sb_idle <= sb_idle + 8'd1;
        end
    end

    uart_tx #(.DIV(UART_DIV)) u_tx (
        .clk  (clk),
        .rst  (~rst_n),
        .data (tx_data),
        .send (tx_send),
        .txd  (txd),
        .busy (tx_busy)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active_r   <= 1'b0;
            dumping_r  <= 1'b0;
            full_r     <= 1'b0;
            tx_hold_r  <= 1'b0;
            start_wait <= 1'b0;
            lost_cnt   <= 16'd0;
            m1_cnt     <= 16'd0;
            prev_pc    <= 16'd0;
            have_prev  <= 1'b0;
            nmi_pend   <= 1'b0;
            lost_tail  <= 1'b0;
            s_lo       <= 64'd0;
            s_half     <= 1'b0;
            qwp        <= 2'd0;
            qrp        <= 2'd0;
            wst        <= W_IDLE;
            wr_line    <= 15'd0;
            written    <= 16'd0;
            wdata_r    <= 128'd0;
            wr_valid   <= 1'b0;
            dst        <= D_IDLE;
            sect       <= S_HDR;
            bcnt       <= 5'd0;
            left       <= 16'd0;
            rd_line    <= 15'd0;
            hdr        <= 80'd0;
            trl        <= 32'd0;
            cur_sh     <= 128'd0;
            rd_valid   <= 1'b0;
            tx_send    <= 1'b0;
            tx_data    <= 8'hFF;
        end else begin
            tx_send <= 1'b0;
            // An aborted dump still owns the wire until its current UART byte
            // finishes.  uart_tx samples the previous cycle's tx_send.
            if (!dumping_r && !tx_busy && !tx_send) tx_hold_r <= 1'b0;

            if (m1) begin
                // m1_cnt is free-running so a gap between records is visible.
                // The filter state, however, only tracks accepted M1 while
                // capture is armed: a fetch during the START drain must not
                // pre-seed have_prev and hide the real first fetch of the
                // session (it would then be filtered as sequential).
                m1_cnt <= m1_cnt + 16'd1;
                if (active_r) begin
                    prev_pc   <= pc;
                    have_prev <= 1'b1;
                end
            end
            if (nmi) nmi_pend <= 1'b1;

            // ------------------------------------------------ record store
            if (take) begin
                if (nmi_pend) nmi_pend <= 1'b0;
                if (!s_half) begin
                    s_lo      <= rec;
                    s_half    <= 1'b1;
                    lost_tail <= 1'b0;
                end else if (!f_full) begin
                    qmem[qwp[0]] <= {rec, s_lo};
                    qwp          <= qwp + 2'd1;
                    s_half       <= 1'b0;
                    lost_tail    <= 1'b0;
                end else begin
                    // The line cannot be stored: drop both of its records,
                    // count them, and keep the line boundary so the next
                    // record starts a new line.
                    s_half    <= 1'b0;
                    lost_tail <= 1'b1;
                    if (lost_cnt <= 16'hFFFD) lost_cnt <= lost_cnt + 16'd2;
                    else                      lost_cnt <= 16'hFFFF;
                end
            end

            // ------------------------------------------------------- writer
            case (wst)
            W_IDLE: begin
                wr_valid <= 1'b0;
                // Draining is allowed while dumping_r is set: capture has
                // already stopped (active_r dropped at dump_req), so the queue
                // only holds lines recorded before the stop, and D_WAIT waits
                // for f_empty anyway -- blocking here would deadlock the dump.
                if (!f_empty && !ddr_fault) begin
                    wdata_r  <= qmem[qrp[0]];
                    qrp      <= qrp + 2'd1;
                    wr_valid <= 1'b1;
                    wst      <= W_PRES;
                end
            end
            W_PRES: begin
                if (tr_ready) begin
                    wr_valid <= 1'b0;
                    wst      <= W_DONE;
                end
            end
            W_DONE: begin
                if (tr_done || ddr_fault) begin
                    if (tr_done) begin
                        wr_line <= (wr_line == RING - 1) ? 15'd0 : wr_line + 15'd1;
                        if (written < RING) written <= written + 16'd1;
                    end
                    wst <= W_IDLE;
                end
            end
            default: wst <= W_IDLE;
            endcase

            // --------------------------------------------------------- dump
            case (dst)
            D_IDLE: begin
                rd_valid <= 1'b0;
                if (dump_req && !dumping_r) begin
                    dumping_r  <= 1'b1;
                    tx_hold_r  <= 1'b1;
                    active_r   <= 1'b0;
                    start_wait <= 1'b0;
                    // A half line cannot be completed any more: account for its
                    // single record before the header is built.
                    if (s_half) begin
                        s_half    <= 1'b0;
                        lost_tail <= 1'b1;
                        if (lost_cnt != 16'hFFFF) lost_cnt <= lost_cnt + 16'd1;
                    end
                    dst        <= D_WAIT;
                end
            end
            D_WAIT: begin
                if (sb_idle >= 8'h40 && f_empty && wst == W_IDLE) begin
                    // The ring is frozen here: the writer is idle, so wr_line
                    // and written are final.
                    hdr <= {lost_cnt[15:8], lost_cnt[7:0],
                            1'b0, dfirst[14:8], dfirst[7:0],
                            dcount[15:8], dcount[7:0],
                            8'h01, 8'h54, 8'h5A, 8'hAA};
                    trl  <= {8'h02, 8'h54, 8'h5A, 8'hAA};
                    left <= dcount;
                    bcnt <= 5'd0;
                    // Always send the header, even for an empty ring: the
                    // decoder keys on the magic, and `n`=0 with the real `lost`
                    // count is a valid, parseable answer (the trailer alone is
                    // not).
                    sect    <= S_HDR;
                    rd_line <= dfirst;
                    dst     <= D_BYT;
                end
            end
            D_BYT: begin
                if (!tx_busy) begin
                    tx_data <= (sect == S_HDR) ? hdr[7:0] :
                               (sect == S_LIN) ? cur_sh[7:0] : trl[7:0];
                    tx_send <= 1'b1;
                    dst     <= D_BUSY;
                end
            end
            D_BUSY: begin
                if (tx_busy) dst <= D_FALL;
            end
            D_FALL: begin
                if (!tx_busy) begin
                    if (sect == S_HDR) begin
                        hdr <= {8'h00, hdr[79:8]};
                        if (bcnt == 5'd9) begin
                            bcnt <= 5'd0;
                            dst  <= (left == 16'd0) ? D_BYT : D_RD;
                            if (left == 16'd0) sect <= S_TRL;
                            else               sect <= S_LIN;
                        end else begin
                            bcnt <= bcnt + 5'd1;
                            dst  <= D_BYT;
                        end
                    end else if (sect == S_LIN) begin
                        cur_sh <= {8'h00, cur_sh[127:8]};
                        if (bcnt == 5'd15) begin
                            bcnt <= 5'd0;
                            if (left == 16'd1) begin
                                left <= 16'd0;
                                sect <= S_TRL;
                                dst  <= D_BYT;
                            end else begin
                                left    <= left - 16'd1;
                                rd_line <= rd_next;
                                dst     <= D_RD;
                            end
                        end else begin
                            bcnt <= bcnt + 5'd1;
                            dst  <= D_BYT;
                        end
                    end else begin
                        trl <= {8'h00, trl[31:8]};
                        if (bcnt == 5'd3) begin
                            dumping_r <= 1'b0;
                            tx_hold_r <= 1'b0;
                            dst       <= D_IDLE;
                        end else begin
                            bcnt <= bcnt + 5'd1;
                            dst  <= D_BYT;
                        end
                    end
                end
            end
            D_RD: begin
                // Present the read only after rd_valid is registered: tr_valid
                // is combinational from rd_valid, so checking tr_ready in the
                // same cycle it is raised would accept nothing and still move
                // on -- the request must be visible for at least one edge.
                if (!rd_valid) rd_valid <= 1'b1;
                else if (tr_ready) begin
                    rd_valid <= 1'b0;
                    dst      <= D_RDD;
                end
            end
            D_RDD: begin
                if (tr_done) begin
                    cur_sh <= tr_rdata;
                    bcnt   <= 5'd0;
                    dst    <= D_BYT;
                end
            end
            default: dst <= D_IDLE;
            endcase

            // ------------------------------------------------------- control
            // START does not touch DDR: it only rewrites the metadata, and it
            // does so when the writer is idle, so the previous session's lines
            // can never appear inside the new range.
            if (start && !dumping_r && !dump_req && !ddr_fault) begin
                start_wait <= 1'b1;
                active_r   <= 1'b0;
                have_prev  <= 1'b0;
                nmi_pend   <= 1'b0;
                lost_tail  <= 1'b0;
                full_r     <= full;
            end
            // !dump_req: a deferred START and a DUMP can be evaluated in the
            // same clk (dumping_r is registered, so the D_IDLE branch above has
            // not moved it yet).  This if is later in the block and would win
            // the active_r assignment, leaving the ring armed at line 0 with
            // written=0 while the dump is in flight: the dump then reports n=0
            // and the saved history is silently discarded.  DUMP owns the ring.
            if (start_wait && f_empty && wst == W_IDLE && !dumping_r && !dump_req && !stop && !ddr_fault) begin
                start_wait <= 1'b0;
                active_r   <= 1'b1;
                wr_line    <= 15'd0;
                written    <= 16'd0;
                lost_cnt   <= 16'd0;
                s_half     <= 1'b0;
            end
            if (stop && !dumping_r && !dump_req) begin
                start_wait <= 1'b0;
                active_r   <= 1'b0;
                if (s_half) begin
                    // STOP also discards a half line while START is pending.
                    s_half    <= 1'b0;
                    lost_tail <= 1'b1;
                    if (lost_cnt != 16'hFFFF) lost_cnt <= lost_cnt + 16'd1;
                end
            end

            // A DDR fault cannot be recovered from: drop the transaction, stop
            // the dump, disarm capture and leave the ring as it is.  Clearing
            // active_r matters: otherwise $EF.ACTIVE keeps claiming a live ring
            // while the writer can never complete again.
            if (ddr_fault) begin
                dumping_r  <= 1'b0;
                tx_hold_r  <= tx_hold_r && (tx_busy || tx_send);
                tx_send    <= 1'b0;
                rd_valid   <= 1'b0;
                wr_valid   <= 1'b0;
                active_r   <= 1'b0;
                start_wait <= 1'b0;
                dst        <= D_IDLE;
                wst        <= W_IDLE;
            end
        end
    end

    assign tr_valid = rd_phase ? rd_valid : wr_valid;
    assign tr_write = ~rd_phase;
    assign tr_line  = rd_phase ? rd_line  : wr_line;
    assign tr_wdata = rd_phase ? 128'd0   : wdata_r;

endmodule

`default_nettype wire
