`default_nettype none
// Two local screen halves. Every other RAM byte uses the shared DDR port.
module zx_models #(parameter ROMFILE="zx48.hex",
                   // 1 = derive the 48K BASIC ROM from ROM1 instead of a
                   // second 16K BSRAM copy (frees 8 BSRAM blocks for TR-DOS).
                   parameter COMPACT48=1'b0,
                   // 1 = instantiate the TR-DOS ROM (trdos.hex) in the freed
                   // BSRAM blocks and let `trdos` own $0000-$3FFF.
                   parameter TRDOS=1'b0,
                   // 1 = this module is part of the multi-model build.  zx_top
                   // only instantiates it under `if (MULTI)`, and passes
                   // TRDOS && MULTI, so a MULTI=0/TRDOS=1 configuration has no
                   // ROM to mux and must not claim the window in the first
                   // place.  Kept as a parameter so the combination cannot be
                   // built by accident.
                   parameter MULTI=1'b1,
                   parameter TRD_NMI=1'b0,
                   parameter PACK_INSTALL=1'b0) (
    input wire clk, rst_n,
    input wire opcode_accept,
    input wire [1:0] model,
    input wire [2:0] dpage,             // $DFFD bits 2..0 (Pentagon 1024)
    input wire [15:0] addr,
    input wire tstate2,nMREQ,nWR,nmi_fetch,
    input wire [7:0] din,
    input wire ula_window, render_fetch,
    input wire [12:0] off_b,render_addr,
    input wire page_wr, div_map, div_ramwin,
    input wire [7:0] ddr_q,
    input wire trdos,                   // TR-DOS ROM in the window: the LEVEL
                                        // `eff` of rtl/trdos_ovl.v (on | arming),
                                        // so the entry fetch itself already
                                        // reads trdos.hex
    output wire [7:0] page_rb, mem_q, render_q,
    output wire sys_sel,
    output wire [6:0] sys_bank
);
    reg [5:0] page;
    // esxDOS 0.9.0 selects BASIC 48 during init. Restore the editor only
    // on its boot JP $1FFB / JP (HL), before the first ROM fetch at $0001.
    reg boot_jump;
    always @(posedge clk)
        if (!rst_n) boot_jump <= 0;
        else if (opcode_accept) boot_jump <= div_map && !div_ramwin && addr==16'h0270;
    wire editor_start = opcode_accept && boot_jump && div_map && !div_ramwin && addr==16'h1ffb;
    always @(posedge clk)
        if (!rst_n) page <= model==0 ? 6'h10 : 6'd0;
        else if (model!=0 && editor_start && !page[5]) page[4] <= 0;
        else if (model!=0 && page_wr && !page[5]) page <= din[5:0];
    assign page_rb = {2'b0,page};
    wire rom = addr[15:14]==0;
    // Window page (16K units, low bits): $4000-$7FFF is always page 5,
    // $8000-$BFFF always page 2, $C000-$FFFF comes from $7FFD[2:0].
    wire [2:0] bank = addr[15:14]==1 ? 3'd5 :
                      addr[15:14]==2 ? 3'd2 : page[2:0];
    // Physical 6-bit page = {dpage[2:0], page[2:0]}: 64 x 16K = 1 MB.  Only
    // the $C000-$FFFF window is paged from it; $4000-$7FFF stays page 5 and
    // $8000-$BFFF page 2, so dpage is forced to 0 outside the top window.
    wire [5:0] ppage = {addr[15:14]==2'b11 ? dpage : 1'b0, bank};
    // The screen is the two fixed PHYSICAL pages 5 and 7 of the first 128K
    // ($DFFD does not move it -- a Pentagon 1024 keeps the picture there
    // too); page[3] picks the half.  Compare ppage, not page[2:0]: with
    // dpage!=0 a page like 13 or 15 has low bits 5/7 but is ordinary RAM at
    // $C000-$DFFF, and must not answer with a BSRAM screen half.
    wire screen = !rom && !addr[13] &&
                  (ppage == 6'd5 || ppage == 6'd7);
    assign sys_sel = !rom && !screen;
    assign sys_bank = {ppage,addr[13]};   // 8K page: 0..127 -> DDR3 64..191

    wire display = !tstate2 && (ula_window || render_fetch);
    wire [12:0] rd = display ? (ula_window ? off_b : render_addr) : addr[12:0];
    wire [7:0] screen_q [0:1];
    genvar i;
    generate for(i=0;i<2;i=i+1) begin : screens
        reg [7:0] mem [0:8191];
        reg [7:0] q;
        always @(posedge clk)
            if (rst_n && !nMREQ && !nWR && screen && bank[1]==i)
                mem[addr[12:0]] <= din;
        always @(posedge clk) q <= mem[rd];
        assign screen_q[i]=q;
    end endgenerate
    assign render_q = screen_q[page[3]];

    wire [7:0] r0,r1,rp;
    wire [7:0] install_q;
    generate if (PACK_INSTALL && TRD_NMI) begin : g_packed
        // The 16 spare bits at each 2K row hold both halves of install.hex.
        packed_rom images(clk, addr[13:0], r0, r1, install_q);
    end else begin : g_plain
        zx_rom #(.ROMFILE("s128_0.hex")) editor(clk,addr[13:0],r0);
        zx_rom #(.ROMFILE("s128_1.hex")) basic128(clk,addr[13:0],r1);
        if (TRD_NMI) begin : g_extra
            reg [7:0] install [0:4095];
            reg [7:0] q;
            initial $readmemh("install.hex",install);
            always @(posedge clk) q <= install[addr[11:0]];
            assign install_q = q;
        end else assign install_q = 8'hff;
    end endgenerate
    reg [13:0] rom_addr;
    always @(posedge clk) rom_addr<=addr[13:0];
    pentagon_rom_patch patch0(rom_addr,r0,rp);
    // Both patches compare the REGISTERED rom_addr against the data the ROMs
    // return for it, so neither adds latency on top of the one-cycle zx_rom.
    // model 0 ROM byte: the full BSRAM image, or ROM1 plus 20 constants.  Each
    // net is declared inside its own branch: a wire declared outside would be
    // left undriven in the branch that does not instantiate it (harmless in
    // simulation, but Gowin warns about undriven nets).
    wire [7:0] rom0;
    generate if (COMPACT48) begin : g_compact48
        wire [7:0] r48p;
        zx48_rom_patch patch48(rom_addr,r1,r48p);
        assign rom0 = r48p;
    end else begin : g_basic48
        wire [7:0] r48;
        zx_rom #(.ROMFILE(ROMFILE)) basic48(clk,addr[13:0],r48);
        assign rom0 = r48;
    end endgenerate
    // TR-DOS ROM (Beta 128, board/trdos.hex from ref/.../rom/src/trdos.rom).
    // Same one-cycle zx_rom as every other ROM image.  TRDOS=0 must not even
    // reference the file, so zx_rom is instantiated in one branch only; as
    // with rom0 above, each branch drives trdos_q itself so no net is left
    // undriven in the other branch (Gowin warns about undriven nets).
    wire [7:0] trdos_q;
    generate if (TRDOS && MULTI) begin : g_trdos
        wire [7:0] rt;
        zx_rom #(.ROMFILE("trdos.hex")) trdos_rom(clk, addr[13:0], rt);
        assign trdos_q = rt;
    end else begin : g_no_trdos
        assign trdos_q = 8'hFF;
    end endgenerate
    reg [7:0] div_rom [0:8191];
    reg [7:0] div_q;
    always @(posedge clk) div_q<=div_rom[addr[12:0]];
    wire [7:0] rom_byte;
    generate if (TRD_NMI) begin : g_install
        // The replacement JP at $02DB takes effect only in the private ROM.
        // Restore the normal upper ROM on the first fetch of the close path.
        reg installing;
        initial $readmemh("esxdos_trd.hex",div_rom);
        always @(posedge clk) begin
            if (!rst_n) installing <= 0;
            else if (opcode_accept && div_map && !div_ramwin && !trdos) begin
                if (addr==16'h02db) installing <= 1;
                if (addr==16'h02f8) installing <= 0;
            end
        end
        assign rom_byte = installing && addr[12] ? install_q : div_q;
    end else begin : g_stock
        initial $readmemh("esxdos090.hex",div_rom);
        assign rom_byte = div_q;
    end endgenerate

    assign mem_q = display ? render_q :
                   !rom ? (screen ? screen_q[bank[1]] : ddr_q) :
                   // TR-DOS first: while it owns $0000-$3FFF no other image
                   // answers there (div_map is already gated by trdos in
                   // rtl/divmmc.v, this keeps the mux itself unambiguous).
                   trdos ? trdos_q :
                   div_map ? ((addr[13] || div_ramwin) ? ddr_q : rom_byte) :
                   // DivMMC expects PUSH AF at $0066. ROM0 contains an
                   // operand here; leave non-M1 reads of that byte intact.
                   model==0 ? rom0 : (page[4] || nmi_fetch) ? r1 :
                   model==2 ? rp : r0;
endmodule
`default_nettype wire
