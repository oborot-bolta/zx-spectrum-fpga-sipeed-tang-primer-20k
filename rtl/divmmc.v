// ============================================================================
//  divmmc.v -- DivMMC: overlay control ($0000-$3FFF), automap, SD over SPI
// ----------------------------------------------------------------------------
//  Verilog port of ref/tang20k-speccy/src/divmmc/divmmc.vhd (Mario Prato,
//  DivMMC 1.0), the same module the working tang9k-speccy project runs with
//  esxDOS 0.8.9/0.9.0.  Clocked by the Z80 clock (clk7 = 3.5025 MHz), exactly
//  as the original CPLD: the SPI bit clock is the gated Z80 clock, so the
//  esxDOS driver's two-access byte transfer (write $EB, then read $EB) keeps
//  working unchanged.
//
//  Ports (partial decode on A[7:0], as the CPLD does):
//    $E3 wr : [5:0] bank, [6] mapram (sticky), [7] conmem
//    $E7 wr : [0] SD card select (active low), [1] second card (unused)
//    $EB rd : byte received by the previous 8-clock transfer (shift register)
//    $EB wr : start a transfer, MOSI byte = DIN
//
//  Automap (M1 fetch, mreq falling edge while m1 is low):
//    set  at $0000 $0008 $0038 $0066 $04C6 $0562 or any $3D00-$3DFF
//    keep while automap is set, cleared by an M1 fetch at $1FF8-$1FFF
//  romcs (overlay $0000-$3FFF) = conmem | automap   (eprom = 0 in this design)
//
//  TR-DOS arbitration (`trdos` = trdos_ovl.eff, parameter TRDOS in zx_top):
//  while the TR-DOS ROM owns the window, DivMMC neither maps nor accumulates
//  automap state.  The $3Dxx entry point is gated (map3dxx_eff), romcs is
//  gated (assign map), and mapcond/automap are forced to 0 -- otherwise a
//  "charged" automap would open the overlay the moment TR-DOS unmaps, which
//  is exactly the surprise esxDOS automation must not spring.
//  mapcond_o / conmem_o / automap_o are exported so trdos_ovl can gate its
//  entry on LATCHED DivMMC state (speccy_top.vhd:733-736 skips dos_act while
//  divmmc_on = '1); it must not look at `map`, which depends on trdos.
//
//  The 8K ROM + 8K RAM live in zx_mem.v (same read latency as the 48K RAM):
//  this module only drives `map`; the memory side muxes and writes.
// ============================================================================
`default_nettype none

module divmmc #(parameter MULTI=0) (
    input  wire        bus_clk,    // tv80n_sync.clk_sys, also clocks zx_mem
    input  wire        clk,        // Z80 clock (clk7), 3.5025 MHz
    input  wire        rst_n,      // asynchronous, active low

    // CPU bus (active-low strobes from tv80n_sync)
    input  wire [15:0] addr,
    input  wire [7:0]  din,
    input  wire        m1_n,
    input  wire        mreq_n,
    input  wire        iorq_n,
    input  wire        rd_n,
    input  wire        wr_n,

    // overlay control for zx_mem.v
    output wire        map,        // romcs: $0000-$3FFF comes from DivMMC
    input  wire        trdos,      // TR-DOS owns the window (trdos_ovl.eff)
    output wire        mapcond_o,  // sticky automap condition, for trdos_ovl
    output wire        automap_o,  // romcs reason latched by the last entry, for trdos_ovl
    output wire [5:0]  bank_o,     // $E3 bank (0..63), RAM is in DDR3
    output wire        mapram_o,   // $E3 bit 6 (sticky): RAM bank 3 at $0000-$1FFF
    output wire        conmem_o,   // $E3 bit 7: DivMMC ROM at $0000-$1FFF

    // SD card, SPI mode 0
    input  wire        sd_miso,
    output reg         sd_cs,      // active low
    output wire        sd_clk,
    output wire        sd_mosi,

    // $EB read data (valid while the CPU reads $EB)
    output wire [7:0]  dout,
    input wire         editor_rom
);

    // ------------------------------------------------------------ port decode
    wire p_e3  = ~iorq_n & ~wr_n & (addr[7:0] == 8'hE3);
    wire p_e7  = ~iorq_n & ~wr_n & (addr[7:0] == 8'hE7);
    wire p_spi = ~iorq_n & (addr[7:0] == 8'hEB) & (~rd_n | ~wr_n);

    // ------------------------------------------------------- $E3 control regs
    reg [5:0] bank   = 6'd0;
    reg       mapram = 1'b0;                 // sticky, as in the CPLD
    reg       conmem = 1'b0;

    always @(posedge bus_clk or negedge rst_n) begin
        if (!rst_n) begin
            bank   <= 6'd0;
            mapram <= 1'b0;
            conmem <= 1'b0;
        end else if (p_e3) begin
            bank   <= din[5:0];
            mapram <= din[6] | mapram;
            conmem <= din[7];
        end
    end

    // ----------------------------------------------------------- automapping
    // mapterm: M1 fetch at one of the DivMMC entry points.  $3D00-$3DFF is the
    // second entry point (used by esxDOS to page itself in on demand).
    //
    // Two registers, exactly as the CPLD (divmmc.vhd:184-193): mapcond is the
    // "sticky" condition and automap is romcs.  automap takes the OLD mapcond,
    // which gives a one-fetch lag on the way out -- that is what makes the
    // $1FF8 fetch itself still read the overlay and only the next fetch fall
    // back to the Spectrum ROM.
    // The 128 editor has live code at $3D9D and different RST/INT handlers.
    // Only the reset and DivMMC NMI entries are shared with ROM1.
    wire basic_rom = !(MULTI && editor_rom);
    wire mapterm = (addr == 16'h0000) | (addr == 16'h0066) |
                   (basic_rom && (addr == 16'h0008 || addr == 16'h0038 ||
                                  addr == 16'h04C6 || addr == 16'h0562));
    wire map3dxx = basic_rom && (addr[15:8] == 8'h3D);
    // TR-DOS takes over the $3Dxx entry point while it owns the window (see
    // the header): esxDOS' on-demand paging and TR-DOS' entry address share
    // the same fetch, and only one of them may react to it.
    wire map3dxx_eff = map3dxx & ~trdos;
    wire in_1ff8 = (addr[15:3] == 13'h03FF);   // $1FF8-$1FFF: exit window

    reg       mapcond = 1'b0;
    reg       automap = 1'b0;
    reg       mreq_d  = 1'b1;

    wire fetch_start = mreq_d & ~mreq_n & ~m1_n;
    wire fetch_map = mapcond | map3dxx_eff;
    always @(posedge bus_clk or negedge rst_n) begin
        if (!rst_n) begin
            mapcond <= 1'b0;
            automap <= 1'b0;
            mreq_d  <= 1'b1;
        end else begin
            mreq_d <= mreq_n;
            if (trdos) begin
                // TR-DOS owns $0000-$3FFF: forget every automap reason (a
                // stale mapcond would reopen the overlay after the TR-DOS
                // exit) and still track MREQ, so the first fetch after the
                // exit is not mistaken for a second falling edge.
                mapcond <= 1'b0;
                automap <= 1'b0;
            end else
            // start of a memory read while m1 is low: opcode fetch
            if (fetch_start) begin
                mapcond <= mapterm | map3dxx_eff | (mapcond & ~in_1ff8);
                automap <= fetch_map;
            end
        end
    end

    // DDR checks sel on the first bus_clk of /MREQ, before the NBA update.
    // Use the same value then and for the rest of the cycle (including WAIT).
    assign map    = ~trdos & (conmem | (fetch_start ? fetch_map : automap));
    assign bank_o = bank;
    assign mapcond_o = mapcond;
    assign automap_o = automap;
    // Reference (divmmc.vhd:159-165): with conmem=0 and mapram=1 the ROM window
    // $0000-$1FFF is replaced by the RAM bank (always bank 3, divmmc.vhd:222).
    // esxDOS copies its NMI handler / resident code there.  Exposed so the top
    // can latch "esxDOS ever asked for it" in the bring-up frame.
    assign mapram_o = mapram;
    assign conmem_o = conmem;

    // ------------------------------------------------------------- SD chip CS
    // Written with DI[0] directly: esxDOS writes 0 to assert CS.
    always @(posedge bus_clk or negedge rst_n) begin
        if (!rst_n)       sd_cs <= 1'b1;
        else if (p_e7)    sd_cs <= din[0];
    end

    // ------------------------------------------------------- SPI shift engine
    // Ported from divmmc.vhd:255-294 with one timing change forced by the CPU:
    // the CPLD starts the burst on cnt=14 and shifts on 14,15,0..7 (10 Z80
    // clocks), which fits a real Z80 but not TV80: between the last shift and
    // the next $EB access only one clock is left.  Loading cnt=15 keeps SCK low
    // for the rest of the access and starts the 8-clock burst on the first
    // clock after it, so the byte is finished 9 clocks after the access instead
    // of 10.  Measured on TV80 (sim/tb_tv80_divmmc_spi.v): 13 clk7 from the
    // OUT to the following IN, 4 clocks of margin; the esxDOS driver never
    // pairs OUT/IN within one byte (it sends 6 OUTs, then reads), so the
    // reload on a read cannot cut a burst short.  The wire protocol is
    // unchanged: 8 SCK pulses, MSB first, sampled on the same edges as the
    // reference.
    reg [3:0] spi_cnt = 4'h8;
    reg [7:0] sh_out  = 8'hFF;
    reg [7:0] sh_in   = 8'hFF;

    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            spi_cnt <= 4'h8;
            sh_out  <= 8'hFF;
            sh_in   <= 8'hFF;
        end else if (p_spi) begin
            spi_cnt <= 4'hF;
            if (~wr_n) sh_out <= din;          // latch MOSI on OUT
        end else if (spi_cnt != 4'h8) begin
            spi_cnt <= spi_cnt + 4'd1;
            if (~spi_cnt[3]) begin
                sh_out <= {sh_out[6:0], 1'b1};
                sh_in  <= {sh_in[6:0], sd_miso};
            end
        end
    end

    assign sd_clk  = clk & ~spi_cnt[3];        // gated Z80 clock, glitch-free
    assign sd_mosi = sh_out[7];
    assign dout    = sh_in;

endmodule

`default_nettype wire
