// ============================================================================
//  tb_trdos_ovl.v -- unit test for rtl/trdos_ovl.v (TR-DOS window latch, M1)
// ----------------------------------------------------------------------------
//  The latch is the whole Beta 128 entry/exit rule (ref/mistang/ZX-Spectrum.sv
//  :1313-1320), so every branch is checked here with rom48 / mmc_armed /
//  mmc_map / enable driven directly:
//    1. reset: on = 0, eff = 0;
//    2. entry: M1+MREQ at $3D00, rom48=1, DivMMC idle -> eff is 1 *during*
//       the fetch (the window mux reads the TR-DOS byte on that very fetch),
//       on = 1 after it;
//    3. M1 at $3D01 / $0000 / $3FFF / $0066 keeps the window mapped;
//    4. exit: M1 at $4000, $8000 and $BFFF clears it.  $8000/$BFFF have
//       addr[14]=0, so an exit test written as `addr[14]` (the reduction-OR
//       slip) fails here and nowhere else;
//    5. rom48=0 (128 editor ROM in the window): no entry;
//    6. DivMMC priority (A): armed (sticky mapcond), overlay up (mmc_map) or
//       owning the window by register (mmc_own = conmem | automap) -- no
//       entry on $3Dxx, eff stays low, and the state is frozen;
//    7. a plain memory read at $3D00 (m1_n high) never enters;
//    8. enable=0: neither on nor eff despite the entry fetch;
//    9. re-entry after an exit works, twice.
//
//  Nothing here checks *which* ROM byte reaches the CPU: that needs the ROM
//  pair and is done in sim/tb_trdos_mux.v.
// ============================================================================
`timescale 1ns/1ps

module tb_trdos_ovl;

    reg         clk = 1'b0;
    reg         rst_n = 1'b0;
    reg  [15:0] addr = 16'h0000;
    reg         m1_n = 1'b1;
    reg         mreq_n = 1'b1;
    reg         rom48 = 1'b1;
    reg         mmc_armed = 1'b0;
    reg         mmc_map = 1'b0;
    reg         mmc_own = 1'b0;
    reg         enable = 1'b1;

    wire        eff, on;

    integer     errs = 0;

    trdos_ovl dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .addr      (addr),
        .m1_n      (m1_n),
        .mreq_n    (mreq_n),
        .rom48     (rom48),
        .mmc_armed (mmc_armed),
        .mmc_map   (mmc_map),
        .mmc_own   (mmc_own),
        .enable    (enable),
        .eff       (eff),
        .on        (on)
    );

    // video_clk-like domain (25 MHz), not the Z80 clock: the module only
    // needs the bus levels, exactly like divmmc's bus_clk side.
    always #20 clk = ~clk;

    task check(input cond, input [8*80-1:0] msg);
        begin
            if (!cond) begin
                errs = errs + 1;
                $display("FAIL: %0s (t=%0t)", msg, $time);
            end
        end
    endtask

    // One opcode fetch.  `want_eff` is sampled AFTER mreq falls and BEFORE the
    // rising edge that latches `on`, i.e. it proves the level (on | arming),
    // not the register; pass -1 to skip.
    task m1_fetch(input [15:0] a, input integer want_eff);
        begin
            @(negedge clk); addr = a; m1_n = 1'b0; mreq_n = 1'b1;
            @(negedge clk); mreq_n = 1'b0; #1;
            if (want_eff >= 0 && eff !== want_eff) begin
                errs = errs + 1;
                $display("FAIL: eff=%b during M1 fetch $%04h, want %0d (t=%0t)",
                         eff, a, want_eff, $time);
            end
            @(negedge clk); mreq_n = 1'b1;
            @(negedge clk); m1_n = 1'b1;
            @(negedge clk);
        end
    endtask

    // Ordinary memory read: MREQ pulse without M1.
    task mem_rd(input [15:0] a);
        begin
            @(negedge clk); addr = a; m1_n = 1'b1; mreq_n = 1'b1;
            @(negedge clk); mreq_n = 1'b0;
            @(negedge clk); mreq_n = 1'b1;
            @(negedge clk);
        end
    endtask

    initial begin
        // ------------------------------------------------------------- reset
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
        @(negedge clk); #1;
        check(on === 1'b0,  "on not 0 after reset");
        check(eff === 1'b0, "eff not 0 after reset");

        // ------------------------------------------------ 2. entry at $3D00
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "on not set after the $3D00 fetch");
        check(eff === 1'b1, "eff not held by the register after entry");

        // ------------------------------ 3. stays inside $0000-$3FFF
        m1_fetch(16'h3D01, 1);
        check(on === 1'b1,  "on cleared by an M1 fetch at $3D01");
        m1_fetch(16'h0000, 1);
        check(on === 1'b1,  "on cleared by an M1 fetch at $0000");
        m1_fetch(16'h3FFF, 1);
        check(on === 1'b1,  "on cleared by an M1 fetch at $3FFF");
        m1_fetch(16'h0066, 1);
        check(on === 1'b1,  "on cleared by an M1 fetch at $0066 (TR-DOS JP)");

        // ------------------------- 4. exit: M1 outside $0000-$3FFF, both bits
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "on not cleared by an M1 fetch at $4000");
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "re-entry at $3D00 failed");
        m1_fetch(16'h8000, 1);
        check(on === 1'b0,  "on not cleared at $8000 (addr[14]-only bug)");
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "re-entry after $8000 failed");
        m1_fetch(16'hBFFF, 1);
        check(on === 1'b0,  "on not cleared at $BFFF (addr[14]-only bug)");
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "re-entry after $BFFF failed");
        m1_fetch(16'hC000, 1);
        check(on === 1'b0,  "on not cleared by an M1 fetch at $C000");

        // ------------------------------------- 5. rom48=0: editor ROM in place
        rom48 = 1'b0;
        m1_fetch(16'h3D00, 0);
        check(on === 1'b0,  "entered TR-DOS with rom48=0");
        rom48 = 1'b1;
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "entry with rom48=1 after the rom48=0 case failed");
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "on not cleared after the rom48 cases");

        // --------------------------- 6. DivMMC priority: armed / mapped
        mmc_armed = 1'b1;
        m1_fetch(16'h3D00, 0);
        check(on === 1'b0,  "entered TR-DOS while DivMMC was armed");
        check(eff === 1'b0, "eff high for an armed DivMMC");
        mmc_armed = 1'b0; mmc_map = 1'b1;
        m1_fetch(16'h3D00, 1);
        check(on === 1'b0,  "entered TR-DOS while the DivMMC overlay was up");
        mmc_map = 1'b0;
        // ... and the state is frozen while DivMMC owns the window
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "entry after DivMMC released failed");
        mmc_armed = 1'b1;
        m1_fetch(16'h4000, 1);
        check(on === 1'b1,  "exit fetch changed the state while armed");
        mmc_map = 1'b1; mmc_armed = 1'b0;
        m1_fetch(16'h4000, 1);
        check(on === 1'b1,  "exit fetch changed the state while mapped");
        mmc_map = 1'b0;
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "exit after DivMMC released failed");

        // ------------------- 6b. DivMMC owns the window by REGISTER (A)
        // conmem=1 (or automap=1) with mapcond=0: DivMMC is already mapped
        // without a pending condition.  speccy_top.vhd:733-736 skips dos_act
        // in exactly this state, so the entry must not latch -- and eff must
        // stay low, or the level would cut DivMMC's own window on the very
        // fetch it owns.
        mmc_own = 1'b1;
        m1_fetch(16'h3D0E, 0);
        check(on === 1'b0,  "entered TR-DOS while DivMMC owned the window");
        check(eff === 1'b0, "eff masked the window of an owning DivMMC");
        // mirror: the same fetch with DivMMC idle does enter
        mmc_own = 1'b0;
        m1_fetch(16'h3D0E, 1);
        check(on === 1'b1,  "no entry at $3D0E with DivMMC idle");
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "on not cleared after the mmc_own mirror");

        // ------------------------------- 7. plain read at $3D00 does nothing
        mem_rd(16'h3D00);
        check(on === 1'b0,  "a read without M1 entered TR-DOS");
        check(eff === 1'b0, "eff high on a read without M1");

        // ------------------------------------------------- 8. enable = 0
        enable = 1'b0;
        m1_fetch(16'h3D00, 0);
        check(on === 1'b0,  "enable=0 still latched on");
        check(eff === 1'b0, "eff high with enable=0");
        enable = 1'b1;

        // ------------------------------------------- 9. re-entry, twice
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "entry after enable=1 failed");
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "exit after enable=1 failed");
        m1_fetch(16'h3D00, 1);
        check(on === 1'b1,  "second entry after exit failed");
        m1_fetch(16'h4000, 1);
        check(on === 1'b0,  "second exit failed");

        if (errs == 0)
            $display("TRDOS-OVL PASS");
        else
            $display("TRDOS-OVL FAILED (%0d)", errs);
        $finish;
    end

endmodule
