// ============================================================================
//  trdos_ovl.v -- TR-DOS ROM window latch for $0000-$3FFF (Beta 128)
// ----------------------------------------------------------------------------
//  Semantics taken from ref/mistang/ZX-Spectrum.sv:1313-1320:
//
//    if (m1 && ~old_m1)
//        if (|addr[15:14])                     trdos_en <= 0;   // M1 outside
//        else if (addr[13:8] == 'h3D && ...)   trdos_en <= 1;   // M1 fetch at $3Dxx
//
//  i.e. one M1 fetch at $3D00-$3DFF maps the TR-DOS ROM into $0000-$3FFF, and
//  one M1 fetch outside that window unmaps it.  Ordinary RAM accesses to
//  $4000-$FFFF do NOT unmap it: only an opcode fetch does (the 48K/128 ROM
//  never executes code there).
//
//  Exit test is the FULL pair addr[15:14]: `|addr[15:14]` in the reference is
//  a reduction-OR of both bits, but `trdos_en <= 0` on `addr[14]` alone (the
//  zero-extended form of that expression) would leave the window mapped for
//  every fetch in $8000-$BFFF.  Do not "simplify" this to `addr[14]`.
//
//  DivMMC priority.  DivMMC also automaps on an M1 fetch at $3Dxx (esxDOS'
//  entry point, rtl/divmmc.v).  Rule for this build:
//    * while DivMMC is "armed" (its sticky mapcond is set), its overlay is
//      actually up (mmc_map), or it already owns the window by a register
//      (mmc_own = conmem | automap), the overlay wins $3Dxx and this latch is
//      FROZEN -- the same effect as `if divmmc_on = '0 then ... dos_act <= '1`
//      in ref/tang20k-speccy/src/speccy_top.vhd:733-736, where the whole
//      dos_act block is skipped while DivMMC is on;
//    * with DivMMC idle, a $3Dxx M1 fetch belongs to TR-DOS.
//  arming is gated by the DivMMC REGISTERS (mapcond, conmem, automap), never by
//  the combinational `map`: `map` is itself gated by `eff`
//  (rtl/divmmc.v: "assign map = ~trdos & ..."), so feeding it back here would
//  close a combinational loop.  The registers change only on a clock edge and
//  do not depend on `trdos`.
//  divmmc.v gets `eff` and suppresses its own $3Dxx automap while it is set,
//  so the entry fetch and the DivMMC entry point never fight over one fetch.
//
//  `eff` is a LEVEL (on | arming), not just the register.  The window mux in
//  zx_models.v is selected by it, so the byte returned by the entry fetch
//  itself already comes from trdos.rom.  That matters wherever the two images
//  disagree on a byte that can be the first fetch of an entry: $3D0E holds
//  $18 (JR) in TR-DOS and $10 (DJNZ) in the 48K/128 ROMs, so a register-only
//  select would start by executing the ZX byte.  On $3D00 (the documented
//  RANDOMIZE USR 15616 entry) both images hold $00, so the level costs
//  nothing there -- and one must not "optimise" it back to `on`.
//
//  `arming` also depends on rom48 = page_rb[4] (a 48K ROM is selected in the
//  window): TR-DOS does not replace the 128 editor ROM.  In model 0 page_rb[4]
//  is hard-wired to 1 (rtl/zx_models.v:23), so 48K always allows entry.
// ============================================================================
`default_nettype none

module trdos_ovl (
    input  wire        clk,        // video_clk (same domain as divmmc's bus_clk)
    input  wire        rst_n,      // rst_n_sync: async assert, 2-clk release
    input  wire [15:0] addr,       // Z80 address bus
    input  wire        m1_n,       // active low
    input  wire        mreq_n,     // active low
    input  wire        rom48,      // page_rb[4]: 48K ROM selected ($7FFD bit 4)
    input  wire        mmc_armed,  // DivMMC sticky mapcond set
    input  wire        mmc_map,    // DivMMC overlay currently drives $0000-$3FFF
    input  wire        mmc_own,    // DivMMC owns the window by register:
                                   // conmem | automap (LATCHED terms, no loop)
    input  wire        enable,     // parameter TRDOS
    output wire        eff,        // on | arming: window select AND port mask
    output reg         on          // registered "TR-DOS ROM is mapped"
);

    // One pulse per memory read started while M1 is low (opcode fetch), the
    // same edge detector as rtl/divmmc.v:113,115.  MREQ falls once per fetch;
    // mreq_d breaks the level into a single cycle.
    reg  mreq_d = 1'b1;
    wire fetch_start = mreq_d & ~mreq_n & ~m1_n;

    // Level: this cycle is a $3Dxx opcode fetch that may still enter.  Only the
    // DivMMC registers gate it (mmc_armed, mmc_own); mmc_map is left out on
    // purpose, it is combinational from `eff` and would close a loop.
    wire arming = enable & ~m1_n & ~mreq_n & ~mmc_armed & ~mmc_own &
                  (addr[15:8] == 8'h3D) & rom48;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            on     <= 1'b0;
            mreq_d <= 1'b1;
        end else begin
            mreq_d <= mreq_n;
            // Frozen while DivMMC owns (or may claim) the window: an M1 fetch
            // at $3Dxx then changes nothing here, and a fetch elsewhere must
            // not drop TR-DOS behind DivMMC's back either.
            if (!mmc_map && !mmc_armed) begin
                if (fetch_start && (addr[15:14] != 2'b00))     on <= 1'b0;
                // `arming` is the single "may enter now" condition (it carries
                // rom48, enable and the DivMMC register gates), so the entry
                // and the level cannot drift apart.
                else if (fetch_start && arming)                on <= 1'b1;
            end
        end
    end

    assign eff = enable & (on | arming);

endmodule

`default_nettype wire
