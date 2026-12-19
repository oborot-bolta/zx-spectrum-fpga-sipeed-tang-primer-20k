// MiSTang ZX Spectrum 48K: the upstream ULA (Verilog, with contention, floating bus and the interrupt) and the Z80 (T80pa through GHDL)
// with the memories the MiSTer top level kept in SDRAM held in block RAM. clk is the 27 MHz board clock; the 7 MHz ULA enables come from a
// phase accumulator (the pixel clock of a real ULA is 7.0 MHz, the CPU gets every second one, as in the MiSTer clock tree).
module zx_sys #(parameter ROM_FILE = "rom/rom.hex") (
    input  logic        clk, rst,
    input  logic        key_space,
    input  logic        vclk,
    input  logic [16:0] vaddr,
    output logic [3:0]  vq,
    output logic [15:0] dbg_n
);
    logic [16:0] acc = 0; logic c; logic ce_7mn = 0, ce_7mp = 0;
    always_ff @(posedge clk) begin
        {c, acc} <= {1'b0, acc} + 18'd33961;           // 27 MHz * 33961 / 131072 = 6.996 MHz
        ce_7mn <= c;
    end
    // ce_7mp half a pixel after ce_7mn: fires once when the accumulator passes half scale
    logic half = 0; always_ff @(posedge clk) begin if (c) half <= 0; else if (acc[16] && !half) half <= 1; ce_7mp <= acc[16] && !half && !c; end

    logic nM1, nMREQ, nIORQ, nRD, nWR, nRFSH, nHALT, nBUSAK, nINT, ce_cpu_sp, ce_cpu_sn;
    logic [15:0] addr; logic [7:0] cpu_dout, cpu_din;
    logic [14:0] vram_addr; logic [7:0] vram_dout, port_ff;
    logic [2:0] border = 3'd7; logic HSync, VSync, HBlank, VBlank, pI, pR, pG, pB;
    wire reset = rst;

    T80pa cpu (.RESET_n(~reset), .CLK(clk), .CEN_p(ce_cpu_sp), .CEN_n(ce_cpu_sn), .WAIT_n(1'b1), .INT_n(nINT), .NMI_n(1'b1), .BUSRQ_n(1'b1),
        .M1_n(nM1), .MREQ_n(nMREQ), .IORQ_n(nIORQ), .RD_n(nRD), .WR_n(nWR), .RFSH_n(nRFSH), .HALT_n(nHALT), .BUSAK_n(nBUSAK),
        .OUT0(1'b0), .A(addr), .DI(cpu_din), .DO(cpu_dout), .R800_mode(1'b0), .REG(), .DIRSet(1'b0), .DIR(212'd0));

    ULA ula (.reset(reset), .clk_sys(clk), .ce_7mp(ce_7mp), .ce_7mn(ce_7mn), .ce_cpu_sp(ce_cpu_sp), .ce_cpu_sn(ce_cpu_sn),
        .addr(addr), .din(cpu_dout), .nMREQ(nMREQ), .nIORQ(nIORQ), .nRFSH(nRFSH), .nRD(nRD), .nWR(nWR), .nINT(nINT),
        .vram_addr(vram_addr), .vram_dout(vram_dout), .port_ff(port_ff),
        .ulap_avail(1'b0), .ulap_sel(), .ulap_dout(), .ulap_ena(), .ulap_mono(), .ulap_color(),
        .tmx_avail(1'b0), .mode512(), .snow_ena(1'b0), .mZX(1'b1), .m128(1'b0), .scorp_tim(1'b0), .page_scr(1'b0), .page_ram(3'd0),
        .border_color(border), .wide(2'd0), .overscan(2'd0), .HSync(HSync), .VSync(VSync), .HBlank(HBlank), .VBlank(VBlank),
        .I(pI), .R(pR), .G(pG), .B(pB));

    // memory: ROM 2 KB mirrored through 0000-3FFF; RAM 4000-5FFF (screen, second read port for the ULA) and 6000-FFFF
    logic [7:0] rom [0:2047]; initial $readmemh(ROM_FILE, rom);
    (* ram_style = "block" *) logic [7:0] ram_lo [0:8191];
    (* ram_style = "block" *) logic [7:0] ram_hi [0:40959];
    logic [7:0] rom_q, lo_q, hi_q, vq8; logic [1:0] sel;
    wire mem_wr = !nMREQ && !nWR;
    always_ff @(posedge clk) begin
        rom_q <= rom[addr[10:0]];
        if (mem_wr && addr[15:13] == 3'b010) ram_lo[addr[12:0]] <= cpu_dout;
        lo_q <= ram_lo[addr[12:0]];
        vq8 <= ram_lo[vram_addr[12:0]];
        if (mem_wr && addr[15:14] != 2'b00 && addr[15:13] != 3'b010) ram_hi[addr[15:0] - 16'h6000] <= cpu_dout;
        hi_q <= ram_hi[addr[15:0] - 16'h6000];
        sel <= addr[15:14] == 2'b00 ? 2'd0 : addr[15:13] == 3'b010 ? 2'd1 : 2'd2;
    end
    assign vram_dout = vq8;
    wire io_rd = !nIORQ && !nRD && nM1;
    logic [7:0] mem_q; always_comb mem_q = sel == 2'd0 ? rom_q : sel == 2'd1 ? lo_q : hi_q;
    always_comb cpu_din = io_rd ? (addr[0] ? port_ff : {3'b101, 4'b1111, ~key_space} ) : mem_q;   // FE: keys (bit 0 low = SPACE down), EAR = 0
    always_ff @(posedge clk) begin if (!nIORQ && !nWR && nM1 && !addr[0]) border <= cpu_dout[2:0]; if (reset) border <= 3'd7; end

    // frame buffer 288 x 216 x 4 bit, window found from the sync edges (offsets calibrated against the reference in simulation)
    localparam integer X0 = 107, Y0 = 60;
    (* ram_style = "block" *) logic [3:0] fb [0:62207];
    logic [8:0] px; logic [8:0] py; logic hs_q, vs_q; logic [8:0] xc; logic [15:0] npix; logic [3:0] colour; logic [8:0] lines;
    always_ff @(posedge clk) if (ce_7mn) begin
        hs_q <= HSync; vs_q <= VSync; xc <= xc + 9'd1; npix <= npix + 16'd1;
        if (HSync && !hs_q) begin xc <= 0; lines <= lines + 9'd1; end
        if (VSync && !vs_q) begin lines <= 0; dbg_n <= npix; npix <= 0; end
        if (xc >= X0 && xc < X0 + 288 && lines >= Y0 && lines < Y0 + 216) fb[(lines - Y0) * 288 + (xc - X0)] <= {pI, pG, pR, pB};
    end
    always_ff @(posedge vclk) vq <= fb[vaddr];
endmodule
