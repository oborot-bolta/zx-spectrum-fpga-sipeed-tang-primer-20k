// ============================================================================
//  tb_trdos_mux.v -- which ROM byte reaches the CPU on the TR-DOS entry fetch
// ----------------------------------------------------------------------------
//  Integration (not a unit test): the real rtl/trdos_ovl.v latch and TWO real
//  rtl/zx_models.v instances, loaded with the real zx48.hex / trdos.hex /
//  s128_*.hex from the prepared tree.  No part of the mux is reproduced here:
//  one instance gets the production selector (`.trdos(eff)`, as rtl/zx_top.v
//  wires it) and the other the old register-only one (`.trdos(on)`), so the
//  difference the level buys is measured on the module that actually ships.
//
//  Why this exists.  ref/tang20k-speccy/src/speccy_top.vhd:733-736 latches
//  dos_act on the $3Dxx M1 fetch and :793-794 muxes the ROM address
//  combinationally from it -- on the real machine the entry fetch itself
//  already returns the TR-DOS byte.  rtl/zx_top.v therefore selects the window
//  with the LEVEL trdos_eff (on | arming), not with the register `on`.
//  Measured bytes (guarded below):
//
//      $3D00 -> $00 in zx48.hex and in trdos.hex   (RANDOMIZE USR 15616)
//      $3D03 -> $00 in zx48.hex and in trdos.hex   (RANDOMIZE USR 15619)
//      $3D0E -> $10 (DJNZ) in zx48.hex, $18 (JR) in trdos.hex
//
//  The test samples BOTH instances on every cycle of /MREQ and prints them, so
//  the report shows what the level buys: `eff` is already high in the first
//  /MREQ-low cycle, `on` only from the second.  The exit case ($4000 with
//  on=1, arming=0) checks there is no false ROM read on the leaving fetch.
// ============================================================================
`timescale 1ns/1ps

module tb_trdos_mux;

    reg         clk = 1'b0;
    reg         rst_n = 1'b0;
    reg  [15:0] addr = 16'h0000;
    reg         m1_n = 1'b1;
    reg         mreq_n = 1'b1;
    reg         mmc_armed = 1'b0;
    reg         mmc_own = 1'b0;

    wire        eff, on;
    wire [7:0]  page_rb;
    wire [7:0]  mem_eff, mem_on;
    wire        sys_sel;
    wire [6:0]  sys_bank;
    integer     errs = 0;

    always #20 clk = ~clk;         // 25 MHz video_clk-like

    trdos_ovl dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .addr      (addr),
        .m1_n      (m1_n),
        .mreq_n    (mreq_n),
        .rom48     (page_rb[4]),
        .mmc_armed (mmc_armed),
        .mmc_map   (1'b0),          // no DivMMC overlay: TR-DOS gets $3Dxx
        .mmc_own   (mmc_own),
        .enable    (1'b1),
        .eff       (eff),
        .on        (on)
    );

    // The real memory mux.  COMPACT48=0 keeps the 48K image path a plain
    // zx48.hex BSRAM, exactly the configuration the bench compares against
    // trdos.hex; MULTI=1+TRDOS=1 is the production ROM set.
    // $4000-$7FFF is the screen page in zx_models; the stand-in DDR3 model in
    // zx_top would answer with ddr_q, here the arrays are preloaded to $A5 so
    // a ROM leak into the leaving fetch is visible instead of plausible.
    zx_models #(.ROMFILE("zx48.hex"), .COMPACT48(1'b0),
                .MULTI(1'b1), .TRDOS(1'b1)) u_eff (
        .clk          (clk),
        .rst_n        (rst_n),
        .model        (2'd0),
        .dpage        (3'd0),
        .addr         (addr),
        .tstate2      (1'b1),       // CPU fetch, no video window
        .nMREQ        (mreq_n),
        .nWR          (1'b1),
        .nmi_fetch    (1'b0),
        .din          (8'h00),
        .ula_window   (1'b0),
        .render_fetch (1'b0),
        .off_b        (13'd0),
        .render_addr  (13'd0),
        .page_wr      (1'b0),
        .div_map      (1'b0),
        .div_ramwin   (1'b0),
        .ddr_q        (8'hA5),
        .trdos        (eff),        // production selector
        .page_rb      (page_rb),
        .mem_q        (mem_eff),
        .render_q     (),
        .sys_sel      (sys_sel),
        .sys_bank     (sys_bank)
    );

    // Same module, old selector: what `.trdos(trdos_on)` used to do.
    zx_models #(.ROMFILE("zx48.hex"), .COMPACT48(1'b0),
                .MULTI(1'b1), .TRDOS(1'b1)) u_on (
        .clk          (clk),
        .rst_n        (rst_n),
        .model        (2'd0),
        .dpage        (3'd0),
        .addr         (addr),
        .tstate2      (1'b1),
        .nMREQ        (mreq_n),
        .nWR          (1'b1),
        .nmi_fetch    (1'b0),
        .din          (8'h00),
        .ula_window   (1'b0),
        .render_fetch (1'b0),
        .off_b        (13'd0),
        .render_addr  (13'd0),
        .page_wr      (1'b0),
        .div_map      (1'b0),
        .div_ramwin   (1'b0),
        .ddr_q        (8'hA5),
        .trdos        (on),         // old register-only selector
        .page_rb      (),
        .mem_q        (mem_on),
        .render_q     (),
        .sys_sel      (),
        .sys_bank     ()
    );

    // The screen arrays are BSRAM content: on the board they hold whatever the
    // last frame wrote.  Preload both halves so $4000-$7FFF reads a known byte
    // (this is memory content, not a control signal).
    integer i;
    initial
        for (i = 0; i < 8192; i = i + 1) begin
            u_eff.screens[0].mem[i] = 8'hA5;
            u_eff.screens[1].mem[i] = 8'hA5;
            u_on.screens[0].mem[i]  = 8'hA5;
            u_on.screens[1].mem[i]  = 8'hA5;
        end

    // First /MREQ-low cycle of the last fetch, captured for assertions.
    reg [7:0] f_eff, f_on;

    task check(input cond, input [8*96-1:0] msg);
        begin
            if (!cond) begin
                errs = errs + 1;
                $display("FAIL: %0s (t=%0t)", msg, $time);
            end
        end
    endtask

    // One M1 fetch with `ncyc` cycles of /MREQ low.  A Z80 keeps /MREQ low
    // from T1 and takes the opcode at T3; ncyc=2 is the conservative case (the
    // earliest point data can be used), ncyc=1 is the "immediately" bound.
    task m1_fetch(input [15:0] a, input integer ncyc);
        integer n;
        begin
            @(negedge clk); addr = a; m1_n = 1'b0; mreq_n = 1'b1;
            @(negedge clk); mreq_n = 1'b0; #1;
            f_eff = mem_eff; f_on = mem_on;
            $display("  $%04h cycle 1/%0d: eff=%b on=%b  mem_eff=%02h mem_on=%02h  page_rb=%02h",
                     a, ncyc, eff, on, mem_eff, mem_on, page_rb);
            for (n = 1; n < ncyc; n = n + 1) begin
                @(negedge clk); #1;
                $display("  $%04h cycle %0d/%0d: eff=%b on=%b  mem_eff=%02h mem_on=%02h",
                         a, n + 1, ncyc, eff, on, mem_eff, mem_on);
            end
            @(negedge clk); mreq_n = 1'b1;
            @(negedge clk); m1_n = 1'b1;
            @(negedge clk);
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
        @(negedge clk); #1;
        check(on === 1'b0 && eff === 1'b0, "not reset");
        check(page_rb[4] === 1'b1, "rom48 (page_rb[4]) is not set: entry cannot be armed");

        // ---------------------------------------------------------- $3D00
        // Documented entry (RANDOMIZE USR 15616): $00 in both images, so this
        // address alone cannot tell the selectors apart -- it pins the entry
        // still works, the discrimination is $3D0E below.
        m1_fetch(16'h3D00, 2);
        check(f_eff === 8'h00, "$3D00: mem_eff is not $00");
        check(f_on  === 8'h00, "$3D00: mem_on is not $00");
        check(on === 1'b1 && eff === 1'b1, "entry at $3D00 did not map the window");

        // ---------------------------------------------------------- $3D03
        // Second documented entry (15619), also $00 in both images.
        m1_fetch(16'h3D03, 2);
        check(f_eff === 8'h00, "$3D03: mem_eff is not $00");
        check(on === 1'b1, "on dropped at $3D03");

        // ------------------------------------------- exit: M1 at $4000
        // on=1, arming=0, so eff stays 1 on this fetch, but $4000-$7FFF is
        // RAM: the mux must not read either ROM here, and `on` must fall on
        // the edge so the next fetch is plain RAM again.
        m1_fetch(16'h4000, 2);
        check(f_eff === 8'hA5, "false ROM read on the $4000 exit fetch (mem_eff)");
        check(on === 1'b0 && eff === 1'b0, "on/eff not cleared by the $4000 fetch");
        m1_fetch(16'h4000, 2);
        check(f_eff === 8'hA5 && f_on === 8'hA5, "fetch after the exit is not RAM");

        // ---------------------------------------------------------- $3D0E
        // The discriminating address: $10 (DJNZ) in zx48.hex, $18 (JR) in
        // trdos.hex.  The entry fetch must already return the TR-DOS byte.
        m1_fetch(16'h3D0E, 2);
        check(f_eff === 8'h18, "$3D0E: mem_eff is not the TR-DOS $18");
        check(f_on  === 8'h10, "$3D0E: mem_on was expected to lag on the first cycle");
        check(eff === 1'b1, "$3D0E: eff not high in the first fetch cycle");
        check(on === 1'b1, "on not set after the $3D0E fetch");

        // one-cycle /MREQ: the level still has the right byte, the register
        // would not (kept as documentation of what `eff` guarantees).
        m1_fetch(16'h4000, 2);
        m1_fetch(16'h3D0E, 1);
        check(f_eff === 8'h18, "$3D0E with 1-cycle /MREQ: mem_eff is not $18");
        check(f_on === 8'h10, "$3D0E with 1-cycle /MREQ: mem_on unexpectedly kept up");

        if (errs == 0) $display("TRDOS-MUX PASS");
        else           $display("TRDOS-MUX FAILED (%0d)", errs);
        $finish;
    end

endmodule
