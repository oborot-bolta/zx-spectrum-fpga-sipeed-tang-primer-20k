// ============================================================================
// ddr3_mem.v -- Gowin DDR3 MIG wrapper (Tang Primer 20K core board, 128 MB)
// ----------------------------------------------------------------------------
// The rPLL lives in zx_top (net name memory_clk) so the SDC can put a
// create_clock on it: 27 MHz -> 398.25 MHz (IDIV /4, FBDIV x59, VCO 796.5,
// ODIV 2 -- the Sipeed DDR test PLL for this board).
// DDR3MI : MEMORY_CLK=400 (DDR3-800, x16 device), CLK_RATIO 1:4, so the user
//          clock clk_out is memory_clk/4 = 99.56 MHz and one user burst is
//          128 bits = 16 bytes.
//
// Ports on the DDR side keep the names used by constraints/ddr3_som.cst, which
// is the unmodified Sipeed DDR-test pin file: ddr_bank, ddr_cs/ras/cas/we,
// ddr_ck, ddr_dm, ddr_dq, ddr_dqs.  CS# is tied low and the MIG's O_ddr_cs_n
// is left open, exactly as in the working Sipeed reference: single rank, the
// MIG drives the command lines.
// ddr_ck_n and ddr_dqs_n are real top-level ports even though the .cst only
// locates the P halves (ddr_ck = J1,J3, ddr_dqs = G2,G3 / J5,K6 with
// IO_TYPE=SSTL15D): the MIG builds ELVDS_OBUF / ELVDS_IOBUF cells whose
// negative half must be bonded, otherwise PnR stops with PA2014
// "Pin(IOB/OB) does not connect to port".
// ============================================================================
`default_nettype none

module ddr3_mem (
    input  wire         clk_27,       // 27 MHz board oscillator (MIG .clk input)
    input  wire         memory_clk,   // 398.25 MHz rPLL output
    input  wire         pll_lock,
    input  wire         rst_n,        // asynchronous, active low

    output wire         clk_out,      // MIG user clock (99.56 MHz)
    output wire         calib,        // init_calib_complete

    // ---- user (app) interface ----
    input  wire [27:0]  app_addr,
    input  wire [2:0]   app_cmd,
    input  wire         app_cmd_en,
    output wire         app_cmd_rdy,
    input  wire [127:0] app_wdata,
    input  wire [15:0]  app_wmask,
    input  wire         app_wen,
    input  wire         app_wend,
    output wire         app_wrdy,
    output wire [127:0] app_rdata,
    output wire         app_rvalid,
    output wire         app_rend,

    // ---- DDR3 pins (names as in constraints/ddr3_som.cst, Sipeed's naming) ----
    output wire [13:0]  ddr_addr,
    output wire [2:0]   ddr_bank,
    output wire         ddr_cs,
    output wire         ddr_ras,
    output wire         ddr_cas,
    output wire         ddr_we,
    output wire         ddr_ck,
    output wire         ddr_ck_n,
    output wire         ddr_cke,
    output wire         ddr_odt,
    output wire         ddr_reset_n,
    output wire [1:0]   ddr_dm,
    inout  wire [15:0]  ddr_dq,
    inout  wire [1:0]   ddr_dqs,
    inout  wire [1:0]   ddr_dqs_n
);

    wire ddr_rst_n = rst_n & pll_lock;

    // Single rank: CS# tied low (the Sipeed reference does the same).
    assign ddr_cs = 1'b0;

    DDR3MI u_ddr3 (
        .memory_clk           (memory_clk),
        .clk                  (clk_27),
        .pll_lock             (pll_lock),
        .rst_n                (ddr_rst_n),
        .app_burst_number     (6'd0),          // one 128-bit burst
        .cmd_ready            (app_cmd_rdy),
        .cmd                  (app_cmd),
        .cmd_en               (app_cmd_en),
        .addr                 (app_addr),
        .wr_data_rdy          (app_wrdy),
        .wr_data              (app_wdata),
        .wr_data_en           (app_wen),
        .wr_data_end          (app_wend),
        .wr_data_mask         (app_wmask),
        .rd_data              (app_rdata),
        .rd_data_valid        (app_rvalid),
        .rd_data_end          (app_rend),
        .sr_req               (1'b0),
        .ref_req              (1'b0),
        .sr_ack               (),
        .ref_ack              (),
        .init_calib_complete  (calib),
        .clk_out              (clk_out),
        .ddr_rst              (),
        .burst                (1'b1),
        .O_ddr_addr           (ddr_addr),
        .O_ddr_ba             (ddr_bank),
        .O_ddr_cs_n           (),
        .O_ddr_ras_n          (ddr_ras),
        .O_ddr_cas_n          (ddr_cas),
        .O_ddr_we_n           (ddr_we),
        .O_ddr_clk            (ddr_ck),
        .O_ddr_clk_n          (ddr_ck_n),
        .O_ddr_cke            (ddr_cke),
        .O_ddr_odt            (ddr_odt),
        .O_ddr_reset_n        (ddr_reset_n),
        .O_ddr_dqm            (ddr_dm),
        .IO_ddr_dq            (ddr_dq),
        .IO_ddr_dqs           (ddr_dqs),
        .IO_ddr_dqs_n         (ddr_dqs_n)
    );

endmodule

`default_nettype wire
