// ============================================================================
//  tb_divmmc.v -- unit test for rtl/divmmc.v (M1)
// ----------------------------------------------------------------------------
//  Checks the parts the reference CPLD implements and esxDOS depends on:
//    1. automap entry: M1 fetch at $0000/$0066 sets mapcond, but romcs is
//       driven by automap <= OLD mapcond, so the *first* fetched byte still
//       comes from the Spectrum ROM and the overlay is active from the next
//       fetch on (that lag is deliberate: the Z80 executes the ROM's DI at
//       $0000, then continues in the DivMMC ROM);
//    2. $3D00-$3DFF maps immediately (map3DXX goes straight into automap);
//    3. leaving: fetch at $1FF8 clears mapcond, the $1FF8 byte is still read
//       from the overlay and only the next fetch sees the Spectrum ROM;
//    4. $E3: conmem (bit 7) drives romcs directly, mapram (bit 6) is sticky;
//    5. $E7: bit 0 is the SD chip select (0 = selected);
//    6. $EB: one OUT starts an 8-bit transfer; with MOSI looped back to MISO
//       the following IN returns the same byte and exactly 8 SCK pulses are
//       produced.
//
//  No SD model: the loopback proves the shift window, bit order and the
//  10-clock counter (14,15,0..7,8), which is what the driver relies on.
// ============================================================================
`timescale 1ns/1ps

module tb_divmmc;

    reg         clk = 1'b0;
    reg         bus_fast = 0;
    always #20 bus_fast = ~bus_fast;
    reg         rst_n = 1'b0;
    reg  [15:0] addr = 16'h0000;
    reg  [7:0]  din = 8'h00;
    reg         m1_n = 1'b1;
    reg         mreq_n = 1'b1;
    reg         iorq_n = 1'b1;
    reg         rd_n = 1'b1;
    reg         wr_n = 1'b1;

    wire        map;
    wire        mapcond_w;
    wire        sd_clk, sd_mosi, sd_cs;
    wire [7:0]  dout;

    integer     errs = 0;
    integer     sck_pulses = 0;

    reg editor_rom=0;
    reg trdos=0;
    divmmc #(.MULTI(1)) dut (
        .editor_rom(editor_rom),
        .bus_clk (bus_fast),
        .clk     (clk),
        .rst_n   (rst_n),
        .addr    (addr),
        .din     (din),
        .m1_n    (m1_n),
        .mreq_n  (mreq_n),
        .iorq_n  (iorq_n),
        .rd_n    (rd_n),
        .wr_n    (wr_n),
        .map     (map),
        .trdos   (trdos),
        .mapcond_o (mapcond_w),
        .sd_miso (sd_mosi),          // loopback: received byte == sent byte
        .sd_cs   (sd_cs),
        .sd_clk  (sd_clk),
        .sd_mosi (sd_mosi),
        .dout    (dout)
    );

    // 3.5025 MHz Z80 clock
    always #143 clk = ~clk;

    always @(posedge sd_clk) sck_pulses = sck_pulses + 1;

    task check(input cond, input [8*72-1:0] msg);
        begin
            if (!cond) begin
                errs = errs + 1;
                $display("FAIL: %0s (t=%0t)", msg, $time);
            end
        end
    endtask

    // opcode fetch: M1 low, one MREQ pulse with the address on the bus
    task m1_fetch(input [15:0] a);
        begin
            @(negedge clk); addr = a; m1_n = 1'b0; mreq_n = 1'b1;
            @(negedge clk); mreq_n = 1'b0;
            @(negedge clk); mreq_n = 1'b1;
            @(negedge clk); m1_n = 1'b1;
            @(negedge clk);
        end
    endtask

    task io_wr(input [15:0] a, input [7:0] d);
        begin
            @(negedge clk); addr = a; din = d; iorq_n = 1'b0; wr_n = 1'b0;
            repeat (3) @(negedge clk);
            iorq_n = 1'b1; wr_n = 1'b1;
            @(negedge clk);
        end
    endtask

    initial begin
        // ------------------------------------------------------------- reset
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        @(negedge clk);
        check(map == 1'b0,          "romcs high after reset");
        check(sd_cs == 1'b1,        "SD CS asserted after reset");
        check(sd_clk == 1'b0,       "SCK not idle low");
        check(dout == 8'hFF,        "dout not 0xFF after reset");

        // An entire E7 write between two rising SPI clock edges.
        @(negedge bus_fast);
        addr = 16'hf6e7; din = 8'hf6; iorq_n = 0; wr_n = 0;
        @(negedge bus_fast);
        iorq_n = 1; wr_n = 1;
        if (sd_cs !== 0) $fatal(1, "lost short E7 select");
        io_wr(16'hf5e7, 8'hf5);
        if (sd_cs !== 1) $fatal(1, "lost E7 deselect");

        // ------------------------------------------------ automap: entry lag
        m1_fetch(16'h0000);
        check(map == 1'b0,          "romcs high on the very first $0000 fetch");
        m1_fetch(16'h0001);
        check(map == 1'b1,          "automap did not latch after $0000");
        m1_fetch(16'hC000);
        check(map == 1'b1,          "overlay dropped on a non-$1FF8 fetch");

        // --------------------------------------- leaving: $1FF8, then a fetch
        // the $1FF8 fetch itself still executes from the overlay
        m1_fetch(16'h1FF8);
        check(map == 1'b1,          "romcs dropped during the $1FF8 fetch");
        m1_fetch(16'h0100);
        check(map == 1'b0,          "overlay not released after $1FF8 + fetch");

        editor_rom=1;
        m1_fetch(16'h3D9D);
        check(!map, "128 editor CALL $3D9D must not enter DivMMC");
        m1_fetch(16'h0038); m1_fetch(16'h0039);
        check(!map, "128 editor INT must not enter DivMMC");
        // ------------------------------------------- automap: $0066 (NMI)
        m1_fetch(16'h0066);
        check(map == 1'b0,          "$0066 fetch must still read Spectrum ROM");
        m1_fetch(16'h0067);
        check(map == 1'b1,          "automap did not latch after $0066");
        m1_fetch(16'h1FF8);
        m1_fetch(16'h0100);
        check(map == 1'b0,          "overlay not released from $0066");

        editor_rom=0;
        // ------------------------------------------ $3Dxx maps immediately
        m1_fetch(16'h3D00);
        check(map == 1'b1,          "automap did not fire on $3D00");
        m1_fetch(16'h1FF8);
        m1_fetch(16'h0100);
        check(map == 1'b0,          "overlay not released from $3D00");

        // ---------------------- TR-DOS owns the entry fetch (stage 2, trdos=eff)
        // trdos_eff is a LEVEL: in hardware it is already high DURING the very
        // first $3D00 fetch (the `arming` term of rtl/trdos_ovl.v), not from
        // the second one.  The fetch that could arm DivMMC is the same fetch
        // TR-DOS claims, so DivMMC must neither map nor accumulate mapcond.
        trdos = 1'b1;
        m1_fetch(16'h3D00);
        check(map == 1'b0,          "romcs raised on the TR-DOS entry fetch");
        check(!mapcond_w,           "mapcond latched by the TR-DOS entry fetch");
        m1_fetch(16'h0008);
        check(!mapcond_w,           "mapcond latched at $0008 while TR-DOS owns");
        check(map == 1'b0,          "romcs raised at $0008 while TR-DOS owns");
        // a condition left over from before the takeover must not survive
        trdos = 1'b0;
        m1_fetch(16'h3D00);
        check(map == 1'b1 && mapcond_w, "$3D00 did not arm mapcond after TR-DOS");
        trdos = 1'b1;
        @(negedge clk);
        check(map == 1'b0,          "TR-DOS did not drop romcs on takeover");
        check(!mapcond_w,           "stale mapcond survived the TR-DOS takeover");
        trdos = 1'b0;
        // regression: esxDOS' on-demand paging works again after TR-DOS
        m1_fetch(16'h3D00);
        check(map == 1'b1,          "automap did not fire on $3D00 after TR-DOS");
        m1_fetch(16'h1FF8);
        m1_fetch(16'h0100);
        check(map == 1'b0,          "overlay not released after the TR-DOS case");

        // bail out now if the automap is broken: the rest assumes romcs = 0
        if (map !== 1'b0) begin
            $display("DIVMMC FAILED (%0d)", errs);
            $finish;
        end

        // ------------------------------------------------------ $E3 control
        io_wr(16'h00E3, 8'h80);               // conmem = 1
        check(map == 1'b1,          "$E3 bit7 (conmem) did not drive romcs");
        io_wr(16'h00E3, 8'h40);               // mapram sticky, conmem = 0
        check(map == 1'b0,          "conmem did not release romcs");
        io_wr(16'h00E3, 8'h00);               // mapram stays set internally
        check(map == 1'b0,          "romcs high with conmem=0");

        // ------------------------------------------------------- $E7 CS
        io_wr(16'h00E7, 8'h00);
        check(sd_cs == 1'b0,        "$E7 bit0=0 did not select the card");
        io_wr(16'h00E7, 8'h01);
        check(sd_cs == 1'b1,        "$E7 bit0=1 did not deselect the card");

        // --------------------------------------------- $EB: 8-bit transfer
        sck_pulses = 0;
        io_wr(16'h00EB, 8'hA5);               // OUT $EB, $A5
        repeat (30) @(negedge clk);           // 10 clocks + slack
        check(sck_pulses == 8,      "transfer did not produce exactly 8 SCK");
        check(dout == 8'hA5,        "looped-back byte differs from $A5");

        sck_pulses = 0;
        io_wr(16'h00EB, 8'h00);
        repeat (30) @(negedge clk);
        check(sck_pulses == 8,      "second transfer SCK count wrong");
        check(dout == 8'h00,        "looped-back byte differs from $00");

        // --------------------------------------------- $EB read also clocks
        sck_pulses = 0;
        @(negedge clk); addr = 16'h00EB; iorq_n = 1'b0; rd_n = 1'b0; din = 8'h3C;
        repeat (3) @(negedge clk);
        iorq_n = 1'b1; rd_n = 1'b1;
        repeat (30) @(negedge clk);
        check(sck_pulses == 8,      "$EB read did not start a transfer");

        // ------------------------------------------------------ no aliasing
        // a write to $00E4/$00E6 must not touch the control registers
        io_wr(16'h00E3, 8'h80);
        io_wr(16'h00E4, 8'h00);
        io_wr(16'h00E6, 8'h00);
        check(map == 1'b1,          "$E3 conmem clobbered by a neighbouring port");

        if (errs == 0)
            $display("DIVMMC PASS");
        else
            $display("DIVMMC FAILED (%0d)", errs);
        $finish;
    end

endmodule
