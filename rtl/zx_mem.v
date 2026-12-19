// ============================================================================
// zx_mem.v -- 48K BSRAM (6x8K SDP) + 16K ROM + 7FFD page register
//              ZX Spectrum 48K, see doc/ARCHITECTURE.md "Финальная карта"
//
// Map (addr_a = CPU address bus):
//   0x0000-0x1FFF  rom_cs ? ROM0 : R0       0x8000-0x9FFF  R2
//   0x2000-0x3FFF  rom_cs ? ROM1 : R1       0xA000-0xBFFF  R3
//   0x4000-0x5FFF  R0 (screen page A, fixed) 0xC000-0xDFFF R4 (48K; R[pgx] if shadow)
//   0x6000-0x7FFF  R1 (fixed)               0xE000-0xFFFF  R5 (fixed)
//
//   Writes: 0x0000-0x3FFF blocked (ROM slot / shadow regions); WA=addr_a,
//   D=cpu_dout.  mistang/tang9k consensus (no shadow-ROM write).
//
// Single shared synchronous read port (priority):
//   tstate2 (CPU T2)  ->  addr_a
//   ula_window        ->  off_b          (ULA port-B fetch)
//   render_fetch      ->  render_addr    (renderer line fetch)
//   idle              ->  addr_a         (warm: same address as the next T2)
//   All 6 regions register q every clk; the final mux is combinational.
//   Side effect (accepted): a CPU T2 during the ULA window grabs the port --
//   vq8 then carries the CPU read byte instead of the screen byte, the
//   classic contention floating-bus artefact (mistang has the same shape).
//
// Port B:  region_b = shadow ? R[pgx] : R0;   addr = {region_b, off[12:0]}.
//   pgx = (pg[2]|pg[1]) ? pg-2 : pg   --  pg 0,1 -> R0,R1;  2..7 -> R0..R5.
//   Key banks: pg=6 -> R4 (our flip protocol), pg=7 -> R5 (+2A/+3 protocol).
//
// 7FFD (decode done in zx_top: io_wr & (addr == 16'h7FFD), exact; the 48K
// machine must ignore every other port, and the readback uses the same
// compare.  128K/Pentagon hardware also answers the A14=1 aliases -- the
// wider decode belongs to the 128K stage, not here):
//   [2:0]=pg  [3]=shadow  [4]=rom_cs  [5]=lock
//   Reset 6'b010000 (rom_cs=1).  Readback {3'b000, page_reg[4:0]}.
//
// BSRAM budget: 6x8K SDP = 24 blocks + 8 ROM blocks = 32 of 48 (GW2A-18).
// ============================================================================

module zx_mem #(
    parameter ROMFILE  = "zx48.hex",
    parameter DIVROM   = "esxdos090.hex"
) (
    input  wire        clk,          // video_clk, 25.2 MHz
    input  wire        rst_n,

    // ---- CPU port ----
    input  wire [15:0] addr,         // addr_a -- CPU address bus
    input  wire        tstate2,      // CPU data phase (T2/T2w): read strobe
    input  wire        nMREQ,
    input  wire        nWR,          // write strobe (tv80n_sync wr_n)
    input  wire [7:0]  din,          // cpu_dout (RAM write data)

    // ---- DivMMC overlay (M1): $0000-$1FFF = its ROM, $2000-$3FFF = its RAM
    input  wire        divmmc_map,   // romcs from divmmc.v (video_clk domain)
    input  wire        div_ramwin,   // mapram: its RAM bank 3 at $0000-$1FFF
    input  wire [7:0]  div_ram_q,    // byte from the DDR3-backed RAM (div_ram.v)

    // ---- port B: ULA + renderer (region-relative offsets) ----
    input  wire        ula_window,   // ULA fetching screen data (~Border)
    input  wire [12:0] off_b,        // ULA port-B offset (ula.v)
    input  wire        render_fetch, // renderer fetch step
    input  wire [12:0] render_addr,  // renderer fetch offset (off_bits/off_attr)
    output wire [2:0]  region_b,     // shadow ? R[pgx] : R0

    // ---- 7FFD ----
    input  wire        page_wr,      // io_wr & (addr == 16'h7FFD)
    input  wire [7:0]  page_din,     // OUT data
    output wire [7:0]  page_rb,      // {3'b000, page_reg[4:0]}

    // ---- read data (final mux -> vq8, cpu_din, renderer d1 capture) ----
    output wire [7:0]  mem_q,

    // ---- renderer capture tap ----
    // region_q[region_b], valid the clk AFTER a render_fetch step: the region
    // q's only change on clock edges, so even when tstate2 rises right after
    // the step (tstate2 is a level, ~7 clks, flipping only on `rise` edges)
    // and rd_region switches to cpu_region, the tap still carries the render
    // byte.  Without it the d1 write would sample the wrong bank on the ~1-2
    // fetches per line that straddle a T1->T2 boundary.
    output wire [7:0]  render_q
);

    // -------------------------------------------------------------------- 7FFD
    reg [5:0] page_reg = 6'b010000;        // reset: rom_cs=1, pg=0, shadow=0

    wire       page_we = page_wr & ~page_reg[5];
    wire [2:0] pg      = page_reg[2:0];
    wire [2:0] pgx     = (page_reg[2] | page_reg[1]) ? (pg - 3'd2) : pg;

    always @(posedge clk) begin
        if (!rst_n)       page_reg <= 6'b010000;
        else if (page_we) page_reg <= page_din[5:0];
    end

    assign page_rb  = {3'b000, page_reg[4:0]};
    assign region_b = page_reg[3] ? pgx : 3'd0;

    // --------------------------------------------------------- region decode
    // Region index for addr[15:13] (0xC000-DFFF -> R[pgx], 0xE000-FFFF -> R5)
    wire [2:0] cpu_region =
        (addr[15:13] == 3'b000) ? 3'd0   :   // 0x0000-0x1FFF  R0 / ROM0
        (addr[15:13] == 3'b001) ? 3'd1   :   // 0x2000-0x3FFF  R1 / ROM1
        (addr[15:13] == 3'b010) ? 3'd0   :   // 0x4000-0x5FFF  R0
        (addr[15:13] == 3'b011) ? 3'd1   :   // 0x6000-0x7FFF  R1
        (addr[15:13] == 3'b100) ? 3'd2   :   // 0x8000-0x9FFF  R2
        (addr[15:13] == 3'b101) ? 3'd3   :   // 0xA000-0xBFFF  R3
        // 0xC000-0xDFFF: fixed R4 in 48K mode; R[pgx] only when shadow paging
        // is enabled (page_reg[3]).  Mapping it to R0 by default aliases the
        // screen bank and truncates the ROM RAM test at 0xBFFF (32K machine).
        (addr[15:13] == 3'b110) ? (page_reg[3] ? pgx : 3'd4) :
                                  3'd5;      // 0xE000-0xFFFF  R5

    wire rom_hit = page_reg[4] & (addr[15:14] == 2'b00);   // 0x0000-0x3FFF

    // -------------------------------------------------- shared read-port mux
    // Priority: CPU T2 > ULA window > renderer fetch > idle warm (addr_a).
    wire [12:0] rd_off = tstate2      ? addr[12:0]  :
                         ula_window   ? off_b       :
                         render_fetch ? render_addr :
                                        addr[12:0];

    wire pb_active = ula_window | render_fetch;
    wire [2:0]  rd_region = (~tstate2 & pb_active) ? region_b : cpu_region;

    // ------------------------------------------------------------------ write
    // 0x0000-0x3FFF blocked (ROM slot / shadow regions).  With the overlay
    // mapped, $2000-$3FFF is the DivMMC RAM (div_ram.v), not the 48K bank.
    wire ram_wr = ~nMREQ & ~nWR & (addr[15:14] != 2'b00);

    // --------------------------------------------------------- 6 x 8K RAM SDP
    wire [7:0] region_q [0:5];

    genvar g;
    generate
        for (g = 0; g < 6; g = g + 1) begin : g_ram
            reg [7:0] mem [0:8191];
            reg [7:0] q;

            // Gowin SDP inference: separate write / read always blocks
            always @(posedge clk) begin
                if (ram_wr && (cpu_region == g[2:0]))
                    mem[addr[12:0]] <= din;
            end

            always @(posedge clk)
                q <= mem[rd_off];        // shared port, every region every clk

            assign region_q[g] = q;
        end
    endgenerate

    // ------------------------------------------------------------------ 16K ROM
    wire [7:0] rom_q;

    zx_rom #(.ROMFILE(ROMFILE)) u_rom (
        .clk  (clk),
        .addr (addr[13:0]),              // always warm on the CPU address
        .q    (rom_q)
    );

    // ------------------------------------------------------ DivMMC 8K ROM (M1)
    // Same read timing as the 48K banks: q is registered on every clk from the
    // CPU address, so an overlay byte reaches vq8 exactly like a normal read.
    // The ROM image is the esxDOS 0.9.0 DivMMC build (board/esxdos090.hex).
    // The RAM half ($2000-$3FFF) is in div_ram.v (external DDR3), 512K, and
    // arrives here as the registered byte div_ram_q.
    //
    // tstate2 gates every overlay term: with the overlay on, $0000-$3FFF
    // belongs to the DivMMC for the CPU, but the ULA/renderer port-B read must
    // never be diverted there (its addr comes from the CPU bus, which routinely
    // sits in $0000-$3FFF while esxDOS runs).
    wire divmmc_hit = divmmc_map & (addr[15:14] == 2'b00);
    // $0000-$1FFF: DivMMC ROM, or its RAM bank 3 while mapram is set (the CPLD
    // does exactly this: ramoe includes "(not conmem and mapram)",
    // divmmc.vhd:159-167); $2000-$3FFF: the DivMMC RAM.
    wire divmmc_div = addr[13] | div_ramwin;

    reg [7:0] div_rom [0:8191];
    reg [7:0] div_rom_q;

    initial $readmemh(DIVROM, div_rom);

    always @(posedge clk) begin
        div_rom_q <= div_rom[addr[12:0]];
    end

    // ---------------------------------------------------------- final read mux
    // Every source is a register clocked on this same clk, so ONE mux level is
    // enough.  Do not chain a second "divmmc ? ... : ..." mux after the region
    // mux: that put an extra LUT in front of vq8 and the TV80 sampled stale
    // bytes on real hardware (black screen with a white border, M1 build 5:28).
    //   0..5 = R0..R5, 6 = 48K ROM, 7 = DivMMC ROM, 8 = DivMMC RAM
    wire ovl_rom  = tstate2 & divmmc_hit & ~divmmc_div;
    wire ovl_ram  = tstate2 & divmmc_hit &  divmmc_div;
    wire rom_win  = tstate2 & rom_hit & ~divmmc_map;

    wire [3:0] src_sel = ovl_ram ? 4'd8 :
                         ovl_rom ? 4'd7 :
                         rom_win ? 4'd6 : {1'b0, rd_region};

    wire [7:0] src [0:8];
    assign src[0] = region_q[0];
    assign src[1] = region_q[1];
    assign src[2] = region_q[2];
    assign src[3] = region_q[3];
    assign src[4] = region_q[4];
    assign src[5] = region_q[5];
    assign src[6] = rom_q;
    assign src[7] = div_rom_q;
    assign src[8] = div_ram_q;

    assign mem_q = src[src_sel];

    // ----------------------------------------------------- renderer capture tap
    assign render_q = region_q[region_b];

endmodule
