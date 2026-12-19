// ============================================================================
// clkgen.v -- clock generation, ZX Spectrum 48K / Sipeed Tang Primer 20K
//
//   27 MHz --> rPLL   VCO 504 MHz (IDIV=2, FBDIV=13), CLKOUT /4
//                     -> serial_clk 126 MHz (DVI_TX SerDes)
//                     -> CLKDIV /5 -> video_clk 25.2 MHz (system clock)
//
//   ce_7mn : 17-bit phase accumulator, N = 36435  ->  7.005 MHz hc tick
//            (the ULA hc counter advances on ce_7mn;  hc = Z80 T-cycle / 2)
//   clk7   : the Z80 CLK (3.5025 MHz) is generated in ula.v as the registered
//            hc_next[0], i.e. phase-locked to hc by construction.
// ============================================================================

module clkgen (
    input  wire clk_27,       // board 27 MHz oscillator
    input  wire rst_n,        // board reset (synchronised in zx_top)
    output wire serial_clk,   // 126 MHz
    output wire tmds_lock,
    output wire video_clk,    // 25.2 MHz
    output wire ce_7mn        // one video_clk-wide pulse every ~3.597 clks
);

    wire gw_gnd = 1'b0;

    // --------------------------------------------------------------- rPLL #1
    wire clkoutp1, clkoutd1, clkoutd31;

    rPLL tmds_pll (
        .CLKOUT   (serial_clk),
        .LOCK     (tmds_lock),
        .CLKOUTP  (clkoutp1),
        .CLKOUTD  (clkoutd1),
        .CLKOUTD3 (clkoutd31),
        .RESET    (gw_gnd),
        .RESET_P  (gw_gnd),
        .CLKIN    (clk_27),
        .CLKFB    (gw_gnd),
        .FBDSEL   ({6{gw_gnd}}),
        .IDSEL    ({6{gw_gnd}}),
        .ODSEL    ({6{gw_gnd}}),
        .PSDA     ({4{gw_gnd}}),
        .DUTYDA   ({4{gw_gnd}}),
        .FDLY   ({gw_gnd, gw_gnd, gw_gnd, gw_gnd})
    );

    defparam tmds_pll.FCLKIN          = "27";
    defparam tmds_pll.DYN_IDIV_SEL    = "false";
    defparam tmds_pll.IDIV_SEL        = 2;       // /3 -> PFD 9 MHz
    defparam tmds_pll.DYN_FBDIV_SEL   = "false";
    defparam tmds_pll.FBDIV_SEL       = 13;      // 9*14 = 126 MHz CLKOUT
    defparam tmds_pll.DYN_ODIV_SEL    = "false";
    defparam tmds_pll.ODIV_SEL        = 4;       // VCO = 126*4 = 504 MHz
    defparam tmds_pll.PSDA_SEL        = "0000";
    defparam tmds_pll.DYN_DA_EN       = "true";
    defparam tmds_pll.DUTYDA_SEL      = "1000";
    defparam tmds_pll.CLKOUT_FT_DIR   = 1'b1;
    defparam tmds_pll.CLKOUTP_FT_DIR  = 1'b1;
    defparam tmds_pll.CLKOUT_DLY_STEP = 0;
    defparam tmds_pll.CLKOUTP_DLY_STEP = 0;
    defparam tmds_pll.CLKFB_SEL       = "internal";
    defparam tmds_pll.CLKOUT_BYPASS   = "false";
    defparam tmds_pll.CLKOUTP_BYPASS  = "false";
    defparam tmds_pll.CLKOUTD_BYPASS  = "false";
    defparam tmds_pll.DYN_SDIV_SEL    = 2;
    defparam tmds_pll.CLKOUTD_SRC     = "CLKOUT";
    defparam tmds_pll.CLKOUTD3_SRC    = "CLKOUT";
    defparam tmds_pll.DEVICE          = "GW2A-18C";

    // ------------------------------------------------------------- CLKDIV /5
    wire hdmi_rst_n = rst_n & tmds_lock;

    CLKDIV u_clkdiv (
        .RESETN (hdmi_rst_n),
        .HCLKIN (serial_clk),
        .CLKOUT (video_clk),
        .CALIB  (1'b1)
    );
    defparam u_clkdiv.DIV_MODE = "5";
    defparam u_clkdiv.GSREN    = "false";

    // ------------------------------------------- ce_7mn: 7.005 MHz ULA tick
    // 25.2e6 * 36435 / 2^17 = 7.0050 MHz.  One-clk carry pulse per wrap.
    localparam [16:0] CE_N = 17'd36435;

    reg [16:0] acc = 17'd0;      // GSR init (no clock while rst_n==0)
    wire [17:0] acc_sum = {1'b0, acc} + {1'b0, CE_N};

    always @(posedge video_clk) begin
        if (!rst_n) acc <= 17'd0;
        else        acc <= acc_sum[16:0];
    end

    assign ce_7mn = acc_sum[17];

endmodule
