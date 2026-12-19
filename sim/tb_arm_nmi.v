// ============================================================================
//  tb_arm_nmi.v -- integration check for the DivMMC arming fix, on the real CPU
//
//  Reproduces the board failure and the fix at instruction level: a plain 48K
//  program runs with the overlay disarmed (arm = 0), then the first NMI is
//  pressed and the trace of M1 fetches must show
//
//      $0066  F5  map=0   <- Spectrum ROM: push af
//      $0067  00  map=1   <- DivMMC ROM:  nop
//      $0068  22  map=1   <- ld ($3DF4),hl
//      $0069  F4  map=1
//      $006A  3D  map=1
//      $006B  C9  map=1   <- ret
//
//  The DivMMC image is filled with $C9 at $0066 on purpose: with the old
//  behaviour (automap latched at power-on by the $0000 reset fetch) $0066 came
//  from the overlay, the NMI was a RET and this test fails on the first byte.
//
//    iverilog -g2005 -o arm_nmi.vvp ..\rtl\divmmc.v ..\rtl\cpu\tv80n_sync.v \
//             ..\rtl\cpu\tv80\*.v tb_arm_nmi.v
//    vvp arm_nmi.vvp
// ============================================================================
`timescale 1ns/1ps
`default_nettype none

module tb_arm_nmi;

    reg clk7 = 1'b0, clk_sys = 1'b0, reset_n = 1'b0, arm = 1'b0, nmi_n = 1'b1;

    wire [15:0] A;
    wire [7:0]  di, dout, div_dout;
    wire        m1_n, mreq_n, iorq_n, rd_n, wr_n, tstate2;
    wire        rfsh_n, halt_n, busak_n, nmi_cycle;
    wire        map, sd_clk, sd_mosi, sd_cs;

    reg  [7:0]  mem [0:65535];          // Spectrum ROM/RAM image
    reg  [7:0]  div [0:65535];          // DivMMC overlay image

    // stand-in for the video_clk synchronizer in zx_top
    reg  [1:0]  map_ff = 2'b00;
    always @(posedge clk7) map_ff <= {map_ff[0], map};
    wire        map_s = map_ff[1];

    assign di = ~iorq_n ? div_dout : (map_s ? div[A] : mem[A]);

    always #143 clk7 = ~clk7;           // 3.50 MHz
    always #18  clk_sys = ~clk_sys;     // 27.8 MHz edge detector

    tv80n_sync u_cpu (
        .clk_sys (clk_sys),
        .clk     (clk7),
        .reset_n (reset_n),
        .wait_n  (1'b1),
        .int_n   (1'b1),
        .nmi_n   (nmi_n),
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
        .nmi_cycle(nmi_cycle),
        .A       (A),
        .dout    (dout),
        .tstate2 (tstate2)
    );

    divmmc u_div (
        .bus_clk (clk_sys),
        .clk     (clk7),
        .rst_n   (reset_n),
        .arm     (arm),
        .nmi_ack (nmi_cycle),
        .addr    (A),
        .din     (dout),
        .m1_n    (m1_n),
        .mreq_n  (mreq_n),
        .iorq_n  (iorq_n),
        .rd_n    (rd_n),
        .wr_n    (wr_n),
        .map     (map),
        .trdos   (1'b0),          // no TR-DOS ROM in this bench
        .sd_miso (sd_mosi),
        .sd_cs   (sd_cs),
        .sd_clk  (sd_clk),
        .sd_mosi (sd_mosi),
        .dout    (div_dout)
    );

    always @(posedge clk7)
        if (!wr_n && !mreq_n) begin
            if (map_s && A < 16'h4000) div[A] <= dout;
            else                        mem[A] <= dout;
        end

    // ------------------------------------------------ M1 trace (one per cycle)
    reg  [15:0] tr_a [0:255];
    reg  [7:0]  tr_d [0:255];
    reg         tr_m [0:255];
    integer     tn = 0;
    reg         sampled = 1'b0;
    integer     e;

    always @(posedge clk7) begin
        if (mreq_n)
            sampled <= 1'b0;              // MREQ high: next cycle may be new
        else if (!sampled && !m1_n) begin
            sampled <= 1'b1;
            if (tn < 256) begin
                tr_a[tn] = A; tr_d[tn] = di; tr_m[tn] = map_s;
                $display("%0t: M1=%04h data=%02h map=%b", $time, A, di, map_s);
                tn = tn + 1;
            end
        end
    end

    integer errs = 0;
    reg     bug = 1'b0;             // +bug: arm from power-on (the old behaviour)
    task check(input cond, input [8*72-1:0] msg);
        begin
            if (!cond) begin
                errs = errs + 1;
                $display("FAIL: %0s", msg);
            end
        end
    endtask

    // Find the $0066 fetch and the bytes that follow it.  The automap lag is
    // deliberate (automap takes the OLD mapcond), so the first two bytes still
    // come from the Spectrum ROM: $0066 F5 (push af) and $0067 E5 (push hl);
    // the overlay opens for $0068.
    task check_nmi_sequence;
        integer i;
        reg found;
        begin
            found = 1'b0;
            for (i = 0; i < tn; i = i + 1)
                if (!found && tr_a[i] == 16'h0066) begin
                    found = 1'b1;
                    check(tr_d[i] == 8'hF5, "NMI vector read from the overlay, not Spectrum ROM");
                    check(tr_m[i] == 1'b0,  "overlay was already open on the $0066 fetch");
                    if (i + 1 < tn) begin
                        check(tr_a[i+1] == 16'h0067 && tr_d[i+1] == 8'hE5,
                              "$0067 is not the Spectrum ROM push hl (overlay opened too early)");
                        check(tr_m[i+1] == 1'b0, "overlay open on the $0067 fetch");
                    end
                    if (i + 2 < tn) begin
                        check(tr_a[i+2] == 16'h0068 && tr_d[i+2] == 8'h22,
                              "$0068 is not the DivMMC ld ($3DF4),hl");
                        check(tr_m[i+2] == 1'b1, "overlay did not open by the $0068 fetch");
                    end
                end
            check(found, "$0066 was never fetched: the NMI was not taken");
        end
    endtask

    task check_bug_sequence;
        integer i;
        reg hit;
        begin
            hit = 1'b0;
            for (i = 0; i < tn; i = i + 1)
                if (!hit && tr_a[i] == 16'h0066) begin
                    hit = 1'b1;
                    check(tr_d[i] == 8'hC9, "+bug: $0066 was not the overlay RET");
                    check(tr_m[i] == 1'b1,  "+bug: overlay was not open on $0066");
                end
            check(hit, "+bug: $0066 was never fetched");
        end
    endtask

    initial begin
        if ($test$plusargs("bug")) bug = 1'b1;

        // ------------------------------------------------------------ images
        for (e = 0; e < 65536; e = e + 1) begin
            mem[e] = 8'h00;
            div[e] = 8'hFF;
        end
        // 48K program: di; jp $8000   and a tight loop at $8000
        mem[16'h0000] = 8'hF3;
        mem[16'h0001] = 8'hC3; mem[16'h0002] = 8'h00; mem[16'h0003] = 8'h80;
        mem[16'h8000] = 8'h18; mem[16'h8001] = 8'hFE;          // jr $8000
        // Spectrum ROM NMI entry
        mem[16'h0066] = 8'hF5;                                // push af
        mem[16'h0067] = 8'hE5;                                // push hl (ZX ROM)
        // DivMMC ROM: what the overlay would execute if it were open too early
        div[16'h0066] = 8'hC9;                                // ret  <- the old failure
        div[16'h0067] = 8'h00;                                // nop  <- esxDOS byte
        div[16'h0068] = 8'h22; div[16'h0069] = 8'hF4; div[16'h006A] = 8'h3D;
        div[16'h006B] = 8'hC9;                                // ret

        repeat (8) @(posedge clk7);
        reset_n = 1'b1;

        if (bug) arm = 1'b1;            // old behaviour: armed from power-on

        // the CPU must start in the Spectrum ROM with automap still closed
        repeat (40) @(posedge clk7);
        if (!bug) begin
            check(map_s == 1'b0,       "overlay open before the first NMI");
            check(u_div.automap == 1'b0, "automap latched by the power-on $0000 fetch");
        end

        // --------------------------------------------------------- first NMI
        arm = 1'b1;
        @(negedge clk7) nmi_n = 1'b0;
        repeat (3) @(negedge clk7);
        nmi_n = 1'b1;

        // run until the handler returns and the loop runs again
        repeat (120) @(posedge clk7);
        if (bug) check_bug_sequence;
        else     check_nmi_sequence;

        if (errs == 0) begin
            if (bug) $display("ARM-NMI PASS (bug reproduced)");
            else     $display("ARM-NMI PASS");
        end else begin
            $display("ARM-NMI FAILED (%0d)", errs);
        end
        $finish;
    end

    initial begin
        #2000000;                     // 2 ms watchdog
        $display("ARM-NMI FAILED: timeout");
        $finish;
    end

endmodule

`default_nettype wire
