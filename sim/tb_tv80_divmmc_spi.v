// ============================================================================
//  tb_tv80_divmmc_spi.v -- does TV80 leave enough time for the DivMMC's
//  10-clock SPI transfer?  The CPLD/DIVMMC shift engine needs 10 clk7 after
//  the IORQ cycle ends; a real Z80 gives ~17 T-states before the next IORQ.
//  TV80 is NOT cycle accurate, so this is measured, not assumed.
//
//  Program (memory image, no overlay):
//      $0000  3E A5      LD   A,$A5
//      $0002  D3 EB      OUT  ($EB),A
//      $0004  DB EB      IN   A,($EB)
//      $0006  32 00 80   LD   ($8000),A
//      $0009  76         HALT
//  MOSI is looped back to MISO, so a correct 8-bit transfer returns $A5.
// ============================================================================
`timescale 1ps/1ps

module tb_tv80_divmmc_spi;

    reg clk7 = 1'b0, clk_sys = 1'b0, reset_n = 1'b0;
    wire [15:0] A;
    wire [7:0]  dout, di;
    wire        m1_n, mreq_n, iorq_n, rd_n, wr_n, tstate2;
    wire        rfsh_n, halt_n, busak_n;

    wire        map, sd_clk, sd_mosi, sd_cs;
    wire [7:0]  div_dout;

    reg  [7:0]  mem [0:65535];
    integer     sck = 0, gap_clk = 0, iorq_edges = 0, errs = 0;
    reg         counting = 1'b0;
    time        t_first = 0;

    // 3.5025 MHz Z80 clock, 28 MHz sys clock for the edge detector
    always #142860 clk7 = ~clk7;
    always #17857  clk_sys = ~clk_sys;

    assign di = ~iorq_n ? div_dout : mem[A];

    tv80n_sync u_cpu (
        .clk_sys (clk_sys),
        .clk     (clk7),
        .reset_n (reset_n),
        .wait_n  (1'b1),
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

    divmmc u_div (
        .bus_clk (clk_sys),
        .clk     (clk7),
        .rst_n   (reset_n),
        .addr    (A),
        .din     (dout),
        .m1_n    (m1_n),
        .mreq_n  (mreq_n),
        .iorq_n  (iorq_n),
        .rd_n    (rd_n),
        .wr_n    (wr_n),
        .map     (map),
        .trdos   (1'b0),
        .sd_miso (sd_mosi),
        .sd_cs   (sd_cs),
        .sd_clk  (sd_clk),
        .sd_mosi (sd_mosi),
        .dout    (div_dout)
    );

    // memory writes (plain 64K image; the overlay is not used here)
    always @(posedge clk7)
        if (!wr_n && !mreq_n) mem[A] <= dout;

    always @(posedge sd_clk) sck = sck + 1;

    // time between the two $EB accesses
    always @(negedge iorq_n)
        if (A[7:0] == 8'hEB) begin
            iorq_edges = iorq_edges + 1;
            if (iorq_edges == 1) begin
                counting = 1'b1;
                t_first  = $time;
            end else if (iorq_edges == 2) begin
                counting = 1'b0;
                $display("gap between OUT $EB and IN $EB = %0t ps", $time - t_first);
            end
        end

    always @(posedge clk7) if (counting) gap_clk = gap_clk + 1;

    initial begin
        // program image
        for (integer i = 0; i < 65536; i = i + 1) mem[i] = 8'h00;
        mem[16'h0000] = 8'h3E; mem[16'h0001] = 8'hA5;   // LD A,$A5
        mem[16'h0002] = 8'hD3; mem[16'h0003] = 8'hEB;   // OUT ($EB),A
        mem[16'h0004] = 8'h00;                          // NOP (driver style)
        mem[16'h0005] = 8'hDB; mem[16'h0006] = 8'hEB;   // IN A,($EB)
        mem[16'h0007] = 8'h32; mem[16'h0008] = 8'h00;   // LD ($8000),A
        mem[16'h0009] = 8'h80;
        mem[16'h000A] = 8'h76;                          // HALT

        repeat (8) @(posedge clk7);
        reset_n = 1'b1;

        // run until HALT
        fork
            begin
                wait (halt_n == 1'b0);
                repeat (20) @(posedge clk7);
                $display("clk7 ticks between the two $EB accesses: %0d", gap_clk);
                $display("SCK pulses total: %0d (expect 16)", sck);
                $display("mem[$8000] = %02h (expect A5)", mem[16'h8000]);
                if (sck !== 16)          errs = errs + 1;
                if (mem[16'h8000] !== 8'hA5) errs = errs + 1;
                if (errs == 0) $display("TV80-SPI PASS");
                else           $display("TV80-SPI FAILED (%0d)", errs);
                $finish;
            end
            begin
                #2000000000;   // 2 ms watchdog
                $display("TV80-SPI FAILED: HALT never reached");
                $finish;
            end
        join
    end

endmodule
