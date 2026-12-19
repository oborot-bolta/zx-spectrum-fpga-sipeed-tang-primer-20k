// ============================================================================
//  tb_iowait.v -- can a peripheral stretch an I/O cycle through /WAIT?
// ----------------------------------------------------------------------------
//  rtl/cpu/tv80n_sync.v accepts wait_n only on CLK's falling edge and only via
//  a two-flop synchroniser that is one edge behind (tv80n_sync.v:54-61, 123-129),
//  so a device has a limited window to be seen.  zx_top runs the adapter with
//  IOWait=1 (tv80n_sync.v:75, std I/O cycle) and nothing in the current design
//  stretches an I/O cycle, so this path was never exercised.
//
//  Device models:
//    strobe : reacts to the falling edge of iorq_n after `dly7` clk7 and holds
//             /WAIT for `hold7` clk7 (a slow peripheral).
//    address: asserts /WAIT from the address alone, one clk7 worth of margin in
//             front of the strobe (the documented workaround).
//
//  Program (no overlay):
//      $0000  3E 5A      LD   A,$5A
//      $0002  D3 FE      OUT  ($FE),A
//      $0004  DB FE      IN   A,($FE)
//      $0006  32 00 80   LD   ($8000),A
//      $0009  76         HALT
//
//  Measured facts this bench pins down (ACC is read hierarchically, test bench
//  only; the store is not needed and this bench has no memory write model):
//    * IN react 0..1 clk7 after the strobe  -> cycle stretched, ACC = $A5
//    * IN react >= 2 clk7                    -> cycle NOT stretched, ACC = $FF
//      (a real Z80 also needs /WAIT before the end of T2, so this is the same
//       one-clock budget; it is not a defect of the adapter)
//    * OUT (write strobe)                   -> never stretched, because /IORQ
//      and /WR appear together at the T2 fall (tv80n_sync.v:108-112) and the
//      synchroniser needs the level ~2 clk_sys earlier
//    * address-based /WAIT                  -> OUT and IN both stretched
// ============================================================================
`timescale 1ps/1ps

module tb_iowait;
    reg clk7    = 1'b0;
    reg clk_sys = 1'b0;
    reg reset_n = 1'b0;

    wire [15:0] A;
    wire [7:0]  dout, di;
    wire        m1_n, mreq_n, iorq_n, rd_n, wr_n, tstate2;
    wire        rfsh_n, halt_n, busak_n;

    reg  [7:0]  mem [0:65535];
    reg  [7:0]  io_d  = 8'hFF;          // byte the device drives on a read
    reg         wt_dev = 1'b1;          // strobe-driven /WAIT source
    reg         wt_addr = 1'b1;          // address-driven /WAIT source
    wire        wait_n = wt_dev & wt_addr;
    assign di = iorq_n ? mem[A] : io_d;

    integer dly7      = 0;              // clk7 from the strobe to /WAIT
    integer hold7     = 0;              // clk7 that /WAIT stays low
    reg     stretch_r = 1'b0;           // stretch the IN
    reg     stretch_w = 1'b0;           // stretch the OUT
    reg     pre_wait  = 1'b0;           // address-driven /WAIT instead
    reg [7:0] rd_byte = 8'hA5;

    // 3.5025 MHz Z80 clock, 28 MHz sys clock for the edge detector
    always #142860 clk7    = ~clk7;
    always #17857  clk_sys = ~clk_sys;

    tv80n_sync u_cpu (
        .clk_sys (clk_sys),
        .clk     (clk7),
        .reset_n (reset_n),
        .wait_n  (wait_n),
        .int_n   (1'b1),
        .nmi_n   (1'b1),
        .busrq_n (1'b1),
        .di      (di),
        .m1_n    (m1_n),
        .mreq_n  (mreq_n),
        .iorq_n  (iorq_n),
        .rd_n    (rd_n),
        .wr_n    (wr_n),
        .rfsh_n  (rfsh_n),
        .halt_n  (halt_n),
        .busak_n (busak_n),
        .A       (A),
        .dout    (dout),
        .tstate2 (tstate2)
    );

    // ------------------------------------------------------------ spans
    // Count clk7 falling edges while the strobe combination is low: that is
    // the number of Z80 clocks the cycle occupied.
    integer wr_span = 0, rd_span = 0;
    always @(negedge clk7) if (reset_n) begin
        if (!iorq_n && !wr_n) wr_span = wr_span + 1;
        if (!iorq_n && !rd_n) rd_span = rd_span + 1;
    end

    // -------------------------------------------------------- device model
    // Strobe-driven source: one reaction per strobe, delay then hold.
    integer  dcount = 0;
    reg [1:0] dev_st = 2'd0;            // 0 idle, 1 delay, 2 hold
    // Positive evidence that the device really drove its stall request: without
    // it the "OUT does not stretch" cases would pass even if the model never
    // asked for a wait at all.
    reg       wr_stretch_asked = 0;
    reg       rd_stretch_asked = 0;
    reg       dev_is_write = 0;         // remember direction until delayed drive
    always @(negedge iorq_n) begin
        io_d = 8'hFF;                   // the device has not answered yet
        // A write is strobed by /WR alone (/RD stays high), a read by /RD.
        // The write branch used to require both /RD and /WR low, which never
        // happens on a real OUT, so the write-stretch test was a no-op.
        if ((!wr_n && stretch_w) || (!rd_n && stretch_r)) begin
            dev_st = 2'd1;
            dcount = 0;
            dev_is_write = !wr_n && stretch_w;
        end else begin
            dev_st = 2'd0;
            io_d   = rd_byte;           // no wait: data is there at once
        end
    end
    // Evidence comes from the actual low transition, after the NBA drive.
    // The strobe can already be gone by then; live /RD or /WR is insufficient.
    always @(negedge wt_dev) if (reset_n) begin
        if (dev_is_write) wr_stretch_asked = 1;
        else              rd_stretch_asked = 1;
    end
    always @(negedge clk7) begin
        if (dev_st == 2'd1) begin
            if (dcount >= dly7) begin
                wt_dev <= 1'b0;
                io_d   <= rd_byte;      // data appears together with /WAIT
                dev_st <= 2'd2;
                dcount <= 0;
            end else begin
                dcount <= dcount + 1;
            end
        end else if (dev_st == 2'd2) begin
            if (dcount + 1 >= hold7) begin
                wt_dev <= 1'b1;
                dev_st <= 2'd0;
            end else begin
                dcount <= dcount + 1;
            end
        end
    end

    // Address-driven source: /WAIT is low from the moment the port address is
    // on the bus for `pw_max` clk_sys (a busy peripheral that decodes the
    // address, not the strobe).
    integer pw    = 0;
    integer pw_max = 56;                // ~7 clk7
    reg     pw_on = 1'b0;
    always @(posedge clk_sys) if (reset_n && pre_wait) begin
        if (m1_n === 1'b1 && A[7:0] == 8'hFE) begin
            wt_addr <= 1'b0;
            if (pw < pw_max) pw <= pw + 1;
            else             wt_addr <= 1'b1;
        end else begin
            wt_addr <= 1'b1;
            pw <= 0;
        end
    end else if (!pre_wait) begin
        wt_addr <= 1'b1;
        pw <= 0;
    end

    integer errors = 0;
    reg [7:0] acc;
    integer rd_base = 0, wr_base = 0;

    task run_case(input integer din, input integer hin,
                  input [8*10-1:0] name);
        begin
            reset_n = 1'b0;
            wt_dev  = 1'b1;
            wt_addr = 1'b1;
            io_d    = 8'hFF;
            dev_st  = 2'd0;
            dev_is_write = 0;
            pw      = 0;
            wr_span = 0; rd_span = 0;
            wr_stretch_asked = 0; rd_stretch_asked = 0;
            mem[16'h8000] = 8'h00;
            repeat (6) @(posedge clk7);
            dly7  = din; hold7 = hin;
            reset_n = 1'b1;
            wait (halt_n === 1'b0);
            repeat (4) @(posedge clk7);
            acc = u_cpu.i_tv80_core.ACC;
            $display("case %0s dly=%0d hold=%0d: ACC=%02x  rd_span=%0d wr_span=%0d",
                     name, din, hin, acc, rd_span, wr_span);
            if (wr_span == 0 || rd_span == 0) begin
                $display("FAIL %0s: no I/O cycle seen (wr=%0d rd=%0d)",
                         name, wr_span, rd_span);
                errors = errors + 1;
            end
            reset_n = 1'b0;
            repeat (4) @(posedge clk7);
        end
    endtask

    task expect(input cond, input [8*24-1:0] what);
        begin
            if (!cond) begin
                $display("FAIL %0s", what);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        mem[16'h0000] = 8'h3E; mem[16'h0001] = 8'h5A;   // LD A,$5A
        mem[16'h0002] = 8'hD3; mem[16'h0003] = 8'hFE;   // OUT ($FE),A
        mem[16'h0004] = 8'hDB; mem[16'h0005] = 8'hFE;   // IN A,($FE)
        mem[16'h0006] = 8'h32; mem[16'h0007] = 8'h00;   // LD ($8000),A
        mem[16'h0008] = 8'h80;
        mem[16'h0009] = 8'h76;                          // HALT

        stretch_r = 0; stretch_w = 0;
        run_case(0, 0, "plain   ");
        rd_base = rd_span; wr_base = wr_span;
        expect(acc === 8'hA5, "plain: IN did not read the device byte");
        expect(rd_base == 3,  "plain: unexpected IN span (expected 3 clk7)");
        expect(wr_base == 1,  "plain: unexpected OUT span (expected 1 clk7)");

        // A device that answers within one clock is honoured on a read.
        stretch_r = 1;
        run_case(0, 4, "in dly0 ");
        expect(rd_stretch_asked, "in dly0: device never asked for /WAIT");
        expect(!wr_stretch_asked, "IN incorrectly set OUT WAIT flag");
        expect(acc === 8'hA5, "in dly0: data lost");
        expect(rd_span >= rd_base + 3, "in dly0: /WAIT not honoured");
        run_case(1, 4, "in dly1 ");
        expect(acc === 8'hA5, "in dly1: data lost");
        expect(rd_span >= rd_base + 3, "in dly1: /WAIT not honoured");

        // Two clocks late is already too late -- same budget as a real Z80.
        run_case(2, 4, "in dly2 ");
        expect(acc === 8'hFF, "in dly2: unexpectedly stretched");
        expect(rd_span == rd_base, "in dly2: span changed");
        run_case(5, 4, "in dly5 ");
        expect(acc === 8'hFF, "in dly5: unexpectedly stretched");
        stretch_r = 0;

        // A write strobe cannot stretch the cycle at any reaction time.
        stretch_w = 1;
        run_case(0, 4, "out dly0");
        expect(wr_stretch_asked, "out dly0: device never asked for /WAIT");
        expect(!rd_stretch_asked, "OUT incorrectly set IN WAIT flag");
        expect(wr_span == wr_base, "out dly0: write strobe stretched the cycle");
        run_case(2, 4, "out dly2");
        expect(wr_stretch_asked, "out dly2: device never asked for /WAIT");
        expect(!rd_stretch_asked, "OUT incorrectly set IN WAIT flag");
        expect(wr_span == wr_base, "out dly2: write strobe stretched the cycle");
        stretch_w = 0;

        // Address-driven /WAIT: the workaround that does work for both.
        pre_wait = 1;
        run_case(0, 0, "addr    ");
        expect(acc === 8'hA5, "addr: data lost");
        expect(rd_span > rd_base, "addr: IN not stretched");
        expect(wr_span > wr_base, "addr: OUT not stretched");
        pre_wait = 0;

        if (errors == 0) $display("PASS tb_iowait");
        else             $fatal(1, "FAILED %0d checks", errors);
        $finish;
    end

    initial begin
        #500000000;                         // 500 us
        $fatal(1, "TIMEOUT");
    end
endmodule
