// ============================================================================
//  vg93.v -- synthetic VG93 (WD1793) floppy disk controller, read-only
// ----------------------------------------------------------------------------
//  Runs in the video_clk domain (25.2 MHz): no own clock, no BSRAM (the last
//  free block is not spent here), no DDR3 logic.  The sector image lives behind
//  an abstract byte stream (sec_req/sec_lba -> sec_ok -> sec_data/sec_valid,
//  pulled with sec_ack), so the same RTL sits on the DDR3 reader or on a
//  testbench model.
//
//  Port map inside the TR-DOS window (Beta 128 partial decode on A[4:0]=11111):
//    $1F  A6:A5 = 00  read status,  write command
//    $3F  A6:A5 = 01  track register
//    $5F  A6:A5 = 10  sector register
//    $7F  A6:A5 = 11  data register
//    $FF  A7 = 1      read {INTRQ,DRQ,6'h3F}, write system register
//  `sel` is the outside decode (TR-DOS window && port mask); this module only
//  splits the register out of port[6:5] / port[7].
//
//  Everything below is keyed to TR-DOS 6.05E itself
//  (ref/tang9k-speccy/rom/src/trdos.rom, SHA-256 0C2491C3..DD43):
//
//  * io_rd/io_wr are LEVELS for a whole Z80 I/O cycle (~29 video_clk), so every
//    access is re-timed to its rising edge -- the same shape as mreq_d in
//    rtl/divmmc.v:117-119.  That is what makes one IN ($7F) exactly one byte:
//    $3FEC is INI inside the poll loop $3FE5, one byte per I/O cycle, and the
//    loop must not advance twice on one level.
//  * $FF reads {INTRQ, DRQ, 6'h3F}: the ROM polls it with `E6 C0`, leaves on
//    bit 7 (`F8` = RET M) and takes a byte on bit 6 ($3FE5-$3FF0).  DRQ is bit
//    6 in this byte; bit 1 carries DRQ only inside the $1F status byte.
//  * Type I (restore $08 at $3D9A, seek $18 at $2F55, step $2x-$7x) completes
//    at once: no head settle, Busy=0 and INTRQ=1 after BUSY_TICKS clocks.
//  * The seek target comes from the DATA register: $2F50 `D3 7F` puts the
//    cylinder there, $2F55 `3E 18 / D3 1F` starts the seek.  A $7F WRITE
//    therefore must store the byte; dropping it would make every seek a seek
//    to the previous target.
//  * Read Sector ($80 at $2093, $2F28): the side comes from the system
//    register only ($3C = side 0 written at $2F3A, $2C = side 1 at $2F4D);
//    command bit 3 is ignored.  256 bytes, one DRQ each; after the 256th byte
//    DRQ=0, Busy=0, INTRQ=1, which is exactly what makes the poll loop $3FE5
//    leave through RET M.
//  * Write Sector ($A0 at $2D80) / Write Track / unhandled codes: the image is
//    read-only, so answer Write Protect plus INTRQ after a few clocks.  The
//    INTRQ is not cosmetic: $2D82 calls $3FCA (`DB FF / E6 C0 / 28 FA / F8`),
//    a loop whose only exits are INTRQ and "read a byte", so a Write Protect
//    answer without INTRQ would spin there until the caller's DE runs out.
//  * Read Address ($C0 at $3EC9): 6 bytes {cylinder, side, sector, 1, FF, FF}.
//  * Force Interrupt ($D0 at $0A07 and $3F4D): drop Busy/DRQ, raise INTRQ.
//    `$3F4B: 3E D0 / D3 1F`, then `$3F4F: 78 / E6 01 / C2 E7 3E` -- a Busy bit
//    that survives sends the ROM to "No disk", so clearing it is mandatory.
//  * Status ($1F) after a successful transfer must be zero under mask $7F
//    ($2099, $2F2E, $3F33): no error bit, no Busy, and for Type II bit 1 is
//    DRQ, so it must be low too.
//  * Not Ready (bit 7) is a live expression, not a latch: $2A77 and $3792 read
//    it as a level before touching the disk, and the selected drive changes at
//    any moment through $FF ($3DCE writes $3C|drive).
//
//  Deliberate simplifications, all outside what TR-DOS 6.05E issues:
//    * $Ex (Read Track) is not implemented -- it answers like any unhandled
//      command (Write Protect + INTRQ), because a read-only image cannot
//      produce a raw track and the ROM never asks for one;
//    * step rate / settle / head-load bits (d[3:0] of Type I) are ignored, the
//      head is always "settled", as the work order requires;
//    * the step direction is fixed by the opcode for $4x-$7x and taken from
//      d[4] only for $2x/$3x, which is the FD1793 opcode table; $4x with
//      d[4]=0 is still Step In, as on a real chip.
//
//  Backend contract (for the DDR3 reader, sim/tb_vg93.v is the reference):
//    1. sec_req rises with sec_lba stable and stays up until the sector is
//       answered; a request that disappears before sec_ok was dropped by the
//       controller (Force Interrupt) and must be abandoned by the backend;
//    2. sec_ok pulses once the first byte exists; it does NOT carry a byte;
//    3. then sec_data/sec_valid is a standard valid/ready stream -- valid is
//       held until sec_ack, at most one byte is ever in flight, and no buffer
//       is needed on either side, which is why this module has no BSRAM and no
//       FIFO to overflow;
//    4. sec_err (answered or mid-stream) ends the command with RNF + INTRQ;
//       an LBA above 79*32+1*16+15 is out of the image and must be answered
//       with sec_err rather than wrapped data;
//    5. sec_act is the stream's lifetime: high from the request until the last
//       byte was taken, low for Read Address (internal bytes, no backend) and
//       while the chip is idle/reset. On a falling sec_act the backend must
//       discard any held byte and invalidate outstanding reads. It must drain
//       or tag late DDR ACKs and discard cancelled responses even if a new
//       sec_req is already active. Never forward stale sec_ok/sec_err/data:
//       this interface has no transaction IDs.
//  Address range: Read Sector validates cylinder < 80 and sector 1..16
//  before the request and answer RNF otherwise (cylinder 80/128, sector 0/17
//  are rejected, 79/16 is good).  Read Address has no request and no LBA, so
//  it keeps reporting the registers as they are: TR-DOS asks for the ID of the
//  track it already believes it is on.
//  Reset: writing $FF with d[2]=0 asserts the chip reset and it stays asserted
//  until a $FF write with d[2]=1 ($0A03/$3DCE always write $3C|drive before
//  the first command), so a command written during that time is ignored.
// ============================================================================
`default_nettype none

module vg93 #(
    parameter [1:0]  DISK_DRIVE = 2'd0,          // drive number this image answers
    parameter [21:0] INDEX_DIV  = 22'd2_520_000  // INDEX half period, clk cycles
)(
    input  wire        clk,          // video_clk, 25.2 MHz
    input  wire        rst_n,        // asynchronous assert, active low
    input  wire        io_rd,        // level for the whole I/O cycle
    input  wire        io_wr,        // level for the whole I/O cycle
    input  wire        sel,          // TR-DOS window && port mask (outside)
    input  wire [7:0]  port,         // low address byte
    input  wire [7:0]  din,
    output wire [7:0]  dout,

    input  wire        disk_valid,   // image present
    input  wire        ddr_ok,       // image readable right now

    // backend: one 256-byte sector as a pulled byte stream
    output wire        sec_req,
    output wire [11:0] sec_lba,      // cyl*32 + side*16 + (sector-1)
    input  wire        sec_ok,       // sector found, first byte available
    input  wire        sec_err,      // sector unavailable -> RNF
    output wire        sec_ack,      // byte taken from the stream
    input  wire [7:0]  sec_data,
    input  wire        sec_valid,
    output wire        sec_act,       // stream alive (see the contract above)

    output wire        drq,
    output wire        intrq,
    output wire        busy,
    output wire        xfer_active   // data phase running (NMI gate)
);

    // ------------------------------------------------------ port cycle strobes
    // register index: A7 = $FF, otherwise A6:A5 = 00/01/10/11
    wire [2:0] regad    = port[7] ? 3'd4 : {1'b0, port[6:5]};
    wire       port_hit = sel & (port[4:0] == 5'b11111);
    wire       acc_rd   = port_hit & io_rd;
    wire       acc_wr   = port_hit & io_wr;

    reg acc_rd_d = 1'b0;
    reg acc_wr_d = 1'b0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_rd_d <= 1'b0;
            acc_wr_d <= 1'b0;
        end else begin
            acc_rd_d <= acc_rd;
            acc_wr_d <= acc_wr;
        end
    end

    wire rd_strb = acc_rd & ~acc_rd_d;
    wire wr_strb = acc_wr & ~acc_wr_d;

    wire cmd_wr = wr_strb & (regad == 3'd0);      // $1F write: command
    wire force_irq = cmd_wr & (din[7:4] == 4'hD);
    wire sys_wr = wr_strb & (regad == 3'd4);      // $FF write: system register

    // ------------------------------------------------------------ INDEX pulse
    // 5 rev/s -> one pulse every 200 ms.  $3DB5 waits for a *change* of bit 1,
    // so a real (slow) meander is enough; the counter is a parameter so the
    // testbench can run it fast instead of simulating 200 ms.
    reg [21:0] idx_cnt  = 22'd0;
    reg        idx_half = 1'b0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idx_cnt  <= 22'd0;
            idx_half <= 1'b0;
        end else if (idx_cnt == INDEX_DIV) begin
            idx_cnt  <= 22'd0;
            idx_half <= ~idx_half;
        end else begin
            idx_cnt <= idx_cnt + 22'd1;
        end
    end

    // -------------------------------------------------------- system register
    // $3C | drive at $3DCE: drive = d[1:0], side = ~d[4], reset = ~d[2].
    // The side is latched here and *only* here: Read Sector takes the side from
    // this register, command bit 3 is dead (see the header).
    reg [1:0] sys_drive = 2'd0;
    reg       sys_side  = 1'b0;     // 1 = side 1

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sys_drive <= 2'd0;
            sys_side  <= 1'b0;
        end else if (sys_wr) begin
            sys_drive <= din[1:0];
            sys_side  <= ~din[4];
        end
    end

    // $00 / $38 style write (d[2]=0) holds the chip in reset: registers, status,
    // INTRQ and DRQ are cleared -- and stay cleared until a $FF write with
    // d[2]=1 releases it.  disk_valid is an outside fact and stays.
    wire sys_reset = sys_wr & ~din[2];

    reg fdc_rst = 1'b1;          // power-up: d[2]=0 state, as after $38AC

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)      fdc_rst <= 1'b1;
        else if (sys_wr) fdc_rst <= ~din[2];
    end

    // ------------------------------------------------------------------ state
    localparam [1:0] S_IDLE = 2'd0,   // nothing running
                     S_WAIT = 2'd1,   // Read Sector: sec_req up, waiting for sec_ok
                     S_DATA = 2'd2,   // one DRQ per byte, pulled by $7F reads
                     S_TICK = 2'd3;   // Busy only (Type I, Write Protect abort)

    localparam [1:0] T_ONE   = 2'd0,  // Type I   (restore / seek / step)
                     T_TWO   = 2'd1,  // Type II  (read / write sector)
                     T_THREE = 2'd2,  // Type III (read address)
                     T_FOUR  = 2'd3;  // Type IV  (force interrupt)

    // "Busy for a few clocks" per the work order.  Not a byte interval: the
    // ROM's poll loops ($3FCA, $3FE5) wait for INTRQ, not for a fixed Busy
    // length, so any non-zero time keeps the $1F check from racing ahead.
    localparam [3:0] BUSY_TICKS = 4'd8;

    reg [1:0] state    = S_IDLE;
    reg [1:0] cmd_type = T_ONE;
    reg [3:0] tick     = 4'd0;

    reg [7:0] track    = 8'd0;   // track register ($3F)
    reg [7:0] sector   = 8'd0;   // sector register ($5F)
    reg [7:0] data_reg = 8'd0;   // $7F: Seek target AND transfer byte (one
                                 // register, exactly as on a real WD1793)
    reg [7:0] cylinder = 8'd0;   // physical head position

    reg busy_r  = 1'b0;
    reg drq_r   = 1'b0;
    reg intrq_r = 1'b0;
    reg xfer_r  = 1'b0;
    reg st_wp   = 1'b0;          // status bit 6: write protect
    reg st_err  = 1'b0;          // status bit 4: seek error / RNF

    reg [8:0]  cnt     = 9'd0;   // bytes still to be loaded into data_reg
    reg [11:0] req_lba = 12'd0;  // LBA of the sector being read
    reg        src_int = 1'b0;   // 1: bytes come from the Read Address table

    // ------------------------------------------------------------ bus results
    wire disk_ok   = disk_valid & ddr_ok & (sys_drive == DISK_DRIVE);
    wire not_ready = ~disk_ok;

    // LBA = cyl*32 + side*16 + (sector-1), the .TRD layout (doc/VG93.md:126).
    // Only latch the low 12 bits after checking the full CHS fields.
    wire [12:0] lba_full = {cylinder, 5'b00000} + {8'd0, sys_side, 4'b0000} +
                           {5'd0, (sector - 8'd1)};

    // Read Address ID field, indexed by the byte still to be loaded: cnt runs
    // 6,5,4,3,2,1 -> cylinder, side, sector, N=1, FF, FF (256-byte sector).
    wire [7:0] id_byte = (cnt == 9'd6) ? cylinder :
                         (cnt == 9'd5) ? {7'd0, sys_side} :
                         (cnt == 9'd4) ? sector :
                         (cnt == 9'd3) ? 8'h01 : 8'hFF;

    // byte handshake: sec_ack is the "ready" half of valid/ready, so a byte can
    // only be taken while data_reg is empty -- no FIFO, nothing to overrun.
    wire data_rd  = acc_rd & (regad == 3'd3);
    wire pop      = data_rd & rd_strb & drq_r;

    // Both loads are blocked for the WHOLE level of an I/O read, not just for
    // its strobe cycle.  TV80 samples the bus near the end of the I/O cycle
    // (rtl/cpu/tv80n_sync.v:133), so a byte loaded one clock after the $7F
    // strobe would replace data_reg while the CPU is still reading it and the
    // first byte of the pair would be lost -- the $3FE5 loop would then see an
    // off-by-one sector. DRQ clears on pop, data_reg holds through release.
    wire load_int = src_int & (state == S_DATA) & ~drq_r & (cnt != 9'd0) & ~data_rd;
    wire load_be  = ~src_int & (state == S_DATA) & sec_valid & ~drq_r &
                    (cnt != 9'd0) & ~sec_err & ~data_rd & ~sys_reset &
                    ~force_irq;

    // TR-DOS disks are 80 cylinders x 2 sides x 16 sectors; anything else has
    // no sector to answer, so it is rejected before the backend is asked.
    wire addr_ok = (cylinder < 8'd80) & (sector >= 8'd1) & (sector <= 8'd16);

    // ------------------------------------------------------------ Type I math
    // 8-bit step target kept in 9 bits so >79 is visible for Seek Error.
    wire [3:0] opc     = din[7:4];
    wire       step_in = (opc[2:1] == 2'b10) ? 1'b1 :      // $4x/$5x
                         (opc[2:1] == 2'b11) ? 1'b0 :      // $6x/$7x
                                               din[4];     // $2x/$3x
    wire [8:0] inc_tgt = (cylinder == 8'hFF) ? 9'd255 : {1'b0, cylinder} + 9'd1;
    wire [8:0] dec_tgt = (cylinder == 8'h00) ? 9'd0   : {1'b0, cylinder} - 9'd1;
    wire [8:0] step_tgt = step_in ? inc_tgt : dec_tgt;

    // ------------------------------------------------------------ status byte
    wire st_t0_b   = (cmd_type == T_ONE) & (cylinder == 8'd0);
    wire st_bit1_b = ((cmd_type == T_ONE) | (cmd_type == T_FOUR)) ? idx_half : drq_r;

    wire [7:0] status_byte = {not_ready, st_wp, 1'b0, st_err, 1'b0,
                              st_t0_b, st_bit1_b, busy_r};

    // --------------------------------------------------------------- main FSM
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; cmd_type <= T_ONE; tick <= 4'd0;
            track <= 8'd0; sector <= 8'd0; data_reg <= 8'd0; cylinder <= 8'd0;
            busy_r <= 1'b0; drq_r <= 1'b0; intrq_r <= 1'b0; xfer_r <= 1'b0;
            st_wp <= 1'b0; st_err <= 1'b0;
            cnt <= 9'd0; req_lba <= 12'd0; src_int <= 1'b0;
        end else if (sys_reset | fdc_rst) begin
            // $FF with d[2]=0 ($38AC, $3D4D write 0 while the disk is idle):
            // stay here while the reset bit is 0, every command/register access
            // in between is ignored, exactly like the real chip in reset.
            state <= S_IDLE; cmd_type <= T_ONE; tick <= 4'd0;
            track <= 8'd0; sector <= 8'd0; data_reg <= 8'd0; cylinder <= 8'd0;
            busy_r <= 1'b0; drq_r <= 1'b0; intrq_r <= 1'b0; xfer_r <= 1'b0;
            st_wp <= 1'b0; st_err <= 1'b0;
            cnt <= 9'd0; src_int <= 1'b0;
        end else begin
            // ---- plain register writes ($3F/$5F/$7F)
            if (wr_strb) begin
                if (regad == 3'd1)      track    <= din;
                else if (regad == 3'd2) sector   <= din;
                else if (regad == 3'd3) data_reg <= din;   // Seek target, $2F50
            end

            // ---- a read of $1F resets INTRQ (datasheet: status read or a new
            // command clears it).  $FF reads do NOT: the ROM polls $FF in the
            // data loop and expects INTRQ to stay visible there.
            if (rd_strb & (regad == 3'd0)) intrq_r <= 1'b0;

            if (force_irq) begin
                // ---- Type IV: Force Interrupt.  Honoured even while Busy --
                // $3F4D is exactly the "abort whatever is running" path.
                state <= S_IDLE; busy_r <= 1'b0; drq_r <= 1'b0; xfer_r <= 1'b0;
                intrq_r <= 1'b1; st_wp <= 1'b0; st_err <= 1'b0;
                cnt <= 9'd0; cmd_type <= T_FOUR; src_int <= 1'b0;
            end else if (cmd_wr && !busy_r) begin
                // ---- new command.  A command write clears INTRQ, otherwise the
                // next `DB FF / E6 80` wait at $2F59 would pass on the old edge.
                intrq_r <= 1'b0;
                drq_r   <= 1'b0;
                st_wp   <= 1'b0;
                st_err  <= 1'b0;
                cnt     <= 9'd0;
                src_int <= 1'b0;
                case (opc)
                4'h0: begin                       // Restore ($08 at $3D9A)
                    track    <= 8'd0;
                    cylinder <= 8'd0;
                    cmd_type <= T_ONE;
                    busy_r   <= 1'b1;
                    state    <= S_TICK;
                    tick     <= BUSY_TICKS;
                end
                4'h1: begin                       // Seek, target = data register
                    track    <= data_reg;
                    cylinder <= data_reg;
                    st_err   <= (data_reg > 8'd79);
                    cmd_type <= T_ONE;
                    busy_r   <= 1'b1;
                    state    <= S_TICK;
                    tick     <= BUSY_TICKS;
                end
                4'h2, 4'h3, 4'h4, 4'h5, 4'h6, 4'h7: begin
                    // Step.  $4x/$5x in, $6x/$7x out (opcode), $2x/$3x by d[4].
                    track    <= step_tgt[7:0];
                    cylinder <= step_tgt[7:0];
                    st_err   <= (step_tgt > 9'd79);
                    cmd_type <= T_ONE;
                    busy_r   <= 1'b1;
                    state    <= S_TICK;
                    tick     <= BUSY_TICKS;
                end
                4'h8, 4'h9: begin                 // Read Sector ($80 at $2093)
                    cmd_type <= T_TWO;
                    if (!disk_ok || !addr_ok) begin
                        // Reject before issuing a potentially aliased LBA.
                        busy_r <= 1'b0;
                        intrq_r <= 1'b1;
                        st_err <= 1'b1;
                        state  <= S_IDLE;
                    end else begin
                        busy_r   <= 1'b1;
                        xfer_r   <= 1'b1;
                        req_lba  <= lba_full[11:0];
                        cnt      <= 9'd256;
                        state    <= S_WAIT;
                    end
                end
                4'hA, 4'hB, 4'hE, 4'hF: begin
                    // Write Sector / Write Track / unhandled: read-only image,
                    // answer Write Protect and INTRQ after a few clocks.
                    st_wp    <= 1'b1;
                    cmd_type <= T_TWO;
                    busy_r   <= 1'b1;
                    state    <= S_TICK;
                    tick     <= BUSY_TICKS;
                end
                4'hC: begin                       // Read Address ($C0 at $3EC9)
                    cmd_type <= T_THREE;
                    if (!disk_ok) begin
                        busy_r <= 1'b0;
                        intrq_r <= 1'b1;
                        st_err <= 1'b1;
                        state  <= S_IDLE;
                    end else begin
                        busy_r   <= 1'b1;
                        xfer_r   <= 1'b1;
                        src_int  <= 1'b1;
                        cnt      <= 9'd6;
                        state    <= S_DATA;
                    end
                end
                default: begin
                    st_wp    <= 1'b1;
                    cmd_type <= T_TWO;
                    busy_r   <= 1'b1;
                    state    <= S_TICK;
                    tick     <= BUSY_TICKS;
                end
                endcase
            end else begin
                // ---- byte engine
                if (state == S_WAIT) begin
                    if (sec_err) begin
                        // backend: sector unavailable -> RNF, never hang
                        state  <= S_IDLE;
                        busy_r <= 1'b0;
                        intrq_r <= 1'b1;
                        st_err <= 1'b1;
                        xfer_r <= 1'b0;
                    end else if (sec_ok) begin
                        // Backend guarantees this answer belongs to this request.
                        state <= S_DATA;
                    end
                end else if (state == S_DATA) begin
                    if (!src_int && sec_err) begin
                        state  <= S_IDLE;
                        busy_r <= 1'b0;
                        drq_r  <= 1'b0;
                        intrq_r <= 1'b1;
                        st_err <= 1'b1;
                        xfer_r <= 1'b0;
                    end else if (pop) begin
                        drq_r <= 1'b0;
                        if (cnt == 9'd0) begin
                            // last byte taken: DRQ down, Busy down, INTRQ up --
                            // the $3FE5 loop then leaves through RET M
                            state  <= S_IDLE;
                            busy_r <= 1'b0;
                            intrq_r <= 1'b1;
                            xfer_r <= 1'b0;
                        end
                    end else if (load_int) begin
                        data_reg <= id_byte;
                        drq_r <= 1'b1;
                        cnt   <= cnt - 9'd1;
                    end else if (load_be) begin
                        data_reg <= sec_data;
                        drq_r <= 1'b1;
                        cnt   <= cnt - 9'd1;
                    end
                end else if (state == S_TICK) begin
                    if (tick == 4'd0) begin
                        state  <= S_IDLE;
                        busy_r <= 1'b0;
                        intrq_r <= 1'b1;
                    end else begin
                        tick <= tick - 4'd1;
                    end
                end
            end
        end
    end

    // ----------------------------------------------------------------- outputs
    assign sec_req = (state == S_WAIT);
    assign sec_act = sec_req | ((state == S_DATA) & ~src_int);
    assign sec_lba = req_lba;
    assign sec_ack = load_be;

    assign dout    = port[7]        ? {intrq_r, drq_r, 6'h3F} :
                     (regad == 3'd0) ? status_byte :
                     (regad == 3'd1) ? track :
                     (regad == 3'd2) ? sector :
                                       data_reg;

    assign drq         = drq_r;
    assign intrq       = intrq_r;
    assign busy        = busy_r;
    assign xfer_active = xfer_r;

endmodule

`default_nettype wire
