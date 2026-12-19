// ============================================================================
// blackbox.v -- simulation-only behavioural stubs for the five non-simulatable
//               modules used by zx_top.v:
//                 rPLL, CLKDIV                  (Gowin primitives, in clkgen.v)
//                 Video_Frame_Buffer_Top        (encrypted .vo)
//                 DDR3MI                        (encrypted .vo)
//                 DVI_TX_Top                    (encrypted .vo)
// Do NOT add this file to the Gowin project -- the real IP netlists go there.
// ============================================================================
`timescale 1ns / 1ps

// ---------------------------------------------------------------------- rPLL
// Ratio is irrelevant for the bench: pass CLKIN through (the tb drives
// clk_27 at 100 ns, CLKDIV then /5 -> video_clk 500 ns).
// (Icarus: defparam can only override parameters in the header list, so all
//  of clkgen.v's defparam targets must live here.)
module rPLL #(
    parameter FCLKIN           = "27",
    parameter DYN_IDIV_SEL     = "false",
    parameter IDIV_SEL         = 3,
    parameter DYN_FBDIV_SEL    = "false",
    parameter FBDIV_SEL        = 56,
    parameter DYN_ODIV_SEL     = "false",
    parameter ODIV_SEL         = 4,
    parameter PSDA_SEL         = "0000",
    parameter DYN_DA_EN        = "true",
    parameter DUTYDA_SEL       = "1000",
    parameter CLKOUT_FT_DIR    = 1'b1,
    parameter CLKOUTP_FT_DIR   = 1'b1,
    parameter CLKOUT_DLY_STEP  = 0,
    parameter CLKOUTP_DLY_STEP = 0,
    parameter CLKFB_SEL        = "internal",
    parameter CLKOUT_BYPASS    = "false",
    parameter CLKOUTP_BYPASS   = "false",
    parameter CLKOUTD_BYPASS   = "false",
    parameter DYN_SDIV_SEL     = 2,
    parameter CLKOUTD_SRC      = "CLKOUT",
    parameter CLKOUTD3_SRC     = "CLKOUT",
    parameter DEVICE           = "GW2A-18C"
) (
    output wire        CLKOUT,
    output wire        LOCK,
    output wire        CLKOUTP,
    output wire        CLKOUTD,
    output wire        CLKOUTD3,
    input  wire        RESET,
    input  wire        RESET_P,
    input  wire        CLKIN,
    input  wire        CLKFB,
    input  wire [5:0]  FBDSEL,
    input  wire [5:0]  IDSEL,
    input  wire [5:0]  ODSEL,
    input  wire [3:0]  PSDA,
    input  wire [3:0]  DUTYDA,
    input  wire [3:0]  FDLY
);
    // (parameters now in the header -- see note above)

    reg [3:0] lock_cnt = 4'd0;
    always @(posedge CLKIN or posedge RESET) begin
        if (RESET) lock_cnt <= 4'd0;
        else if (!(&lock_cnt)) lock_cnt <= lock_cnt + 4'd1;
    end

    assign CLKOUT  = CLKIN;
    assign CLKOUTP = 1'b0;
    assign CLKOUTD = 1'b0;
    assign CLKOUTD3 = 1'b0;
    assign LOCK    = &lock_cnt;
endmodule

// -------------------------------------------------------------------- CLKDIV
// DIV_MODE = "5": 5:2? -> 3 high / 2 low (period 5).
module CLKDIV #(
    parameter DIV_MODE = "5",
    parameter GSREN    = "false"
) (
    input  wire RESETN,
    input  wire HCLKIN,
    output reg  CLKOUT,
    input  wire CALIB
);
    reg [2:0] cnt = 3'd0;
    always @(posedge HCLKIN) begin
        if (!RESETN) begin
            cnt    <= 3'd0;
            CLKOUT <= 1'b0;
        end else begin
            cnt    <= (cnt == 3'd4) ? 3'd0 : cnt + 3'd1;
            CLKOUT <= (cnt < 3'd3);
        end
    end
endmodule

// ------------------------------------------------- Video_Frame_Buffer_Top
// Pure pass-through: the bench exercises the ZX core, not the VFB/DDR3 path.
module Video_Frame_Buffer_Top (
    input  wire         I_rst_n,
    input  wire         I_dma_clk,
    input  wire [0:0]   I_wr_halt,
    input  wire [0:0]   I_rd_halt,

    input  wire         I_vin0_clk,
    input  wire         I_vin0_vs_n,
    input  wire         I_vin0_de,
    input  wire [15:0]  I_vin0_data,
    output wire         O_vin0_fifo_full,

    input  wire         I_vout0_clk,
    input  wire         I_vout0_vs_n,
    input  wire         I_vout0_de,
    output wire         O_vout0_den,
    output wire [15:0]  O_vout0_data,
    output wire         O_vout0_fifo_empty,

    input  wire         I_cmd_ready,
    output wire [2:0]   O_cmd,
    output wire         O_cmd_en,
    output wire [5:0]   O_app_burst_number,
    output wire [27:0]  O_addr,

    input  wire         I_wr_data_rdy,
    output wire         O_wr_data_en,
    output wire         O_wr_data_end,
    output wire [127:0] O_wr_data,
    output wire [15:0]  O_wr_data_mask,

    input  wire         I_rd_data_valid,
    input  wire         I_rd_data_end,
    input  wire [127:0] I_rd_data,

    input  wire         I_init_calib_complete
);
    assign O_vout0_den     = I_vout0_de;
    assign O_vout0_data    = I_vin0_data;
    assign O_vin0_fifo_full = 1'b0;
    assign O_vout0_fifo_empty = 1'b0;

    assign O_cmd             = 3'd0;
    assign O_cmd_en          = 1'b0;
    assign O_app_burst_number = 6'd0;
    assign O_addr            = 28'd0;
    assign O_wr_data_en      = 1'b0;
    assign O_wr_data_end     = 1'b0;
    assign O_wr_data         = 128'd0;
    assign O_wr_data_mask    = 16'd0;
endmodule

// ------------------------------------------------------------------- DDR3MI
module DDR3MI (
    input  wire         clk,
    input  wire         memory_clk,
    input  wire         pll_lock,
    input  wire         rst_n,

    input  wire [5:0]   app_burst_number,
    output wire         cmd_ready,
    input  wire [2:0]   cmd,
    input  wire         cmd_en,
    input  wire [27:0]  addr,

    output wire         wr_data_rdy,
    input  wire [127:0] wr_data,
    input  wire         wr_data_en,
    input  wire         wr_data_end,
    input  wire [15:0]  wr_data_mask,

    output wire [127:0] rd_data,
    output wire         rd_data_valid,
    output wire         rd_data_end,

    input  wire         sr_req,
    input  wire         ref_req,
    output wire         sr_ack,
    output wire         ref_ack,

    output wire         init_calib_complete,
    output wire         clk_out,
    input  wire         burst,
    output wire         ddr_rst,

    output wire [13:0]  O_ddr_addr,
    output wire [2:0]   O_ddr_ba,
    output wire         O_ddr_cs_n,
    output wire         O_ddr_ras_n,
    output wire         O_ddr_cas_n,
    output wire         O_ddr_we_n,
    output wire         O_ddr_clk,
    output wire         O_ddr_clk_n,
    output wire         O_ddr_cke,
    output wire         O_ddr_odt,
    output wire         O_ddr_reset_n,
    output wire [1:0]   O_ddr_dqm,
    inout  wire [15:0]  IO_ddr_dq,
    inout  wire [1:0]   IO_ddr_dqs,
    inout  wire [1:0]   IO_ddr_dqs_n
);
    reg [9:0]  cal_cnt = 10'd0;
    reg        calib   = 1'b0;
    reg        dma     = 1'b0;

    always @(posedge clk) begin
        if (!rst_n) begin
            cal_cnt <= 10'd0;
            calib   <= 1'b0;
        end else if (!calib) begin
            cal_cnt <= cal_cnt + 10'd1;
            if (&cal_cnt) calib <= 1'b1;
        end
    end

    always @(posedge clk) if (calib) dma <= ~dma;

    assign init_calib_complete = calib;
    assign cmd_ready           = calib;
    assign clk_out             = dma;
    assign wr_data_rdy         = calib;
    assign rd_data             = 128'd0;
    assign rd_data_valid       = 1'b0;
    assign rd_data_end         = 1'b0;
    assign sr_ack              = 1'b0;
    assign ref_ack             = 1'b0;
    assign ddr_rst             = ~rst_n;

    assign O_ddr_addr    = 14'd0;
    assign O_ddr_ba      = 3'd0;
    assign O_ddr_cs_n    = 1'b1;
    assign O_ddr_ras_n   = 1'b1;
    assign O_ddr_cas_n   = 1'b1;
    assign O_ddr_we_n    = 1'b1;
    assign O_ddr_clk     = 1'b0;
    assign O_ddr_clk_n   = 1'b1;
    assign O_ddr_cke     = 1'b0;
    assign O_ddr_odt     = 1'b0;
    assign O_ddr_reset_n = 1'b0;
    assign O_ddr_dqm     = 2'b11;

    assign IO_ddr_dq    = 16'hzzzz;
    assign IO_ddr_dqs   = 2'bzz;
    assign IO_ddr_dqs_n = 2'bzz;
endmodule

// ---------------------------------------------------------------- DVI_TX_Top
module DVI_TX_Top (
    input  wire        I_rst_n,
    input  wire        I_serial_clk,
    input  wire        I_rgb_clk,
    input  wire        I_rgb_vs,
    input  wire        I_rgb_hs,
    input  wire        I_rgb_de,
    input  wire [7:0]  I_rgb_r,
    input  wire [7:0]  I_rgb_g,
    input  wire [7:0]  I_rgb_b,
    output wire        O_tmds_clk_p,
    output wire        O_tmds_clk_n,
    output wire [2:0]  O_tmds_data_p,
    output wire [2:0]  O_tmds_data_n
);
    assign O_tmds_clk_p  = 1'b0;
    assign O_tmds_clk_n  = 1'b1;
    assign O_tmds_data_p = 3'b000;
    assign O_tmds_data_n = 3'b111;
endmodule

// ------------------------------------------------------------------- OSER10
// Behavioural stand-in for the Gowin 10:1 serializer: the parallel word is
// latched on PCLK and shifted out LSB first on FCLK.  Phase alignment with
// PCLK is not modelled -- testbenches compare the parallel words instead.
module OSER10 (Q, D0, D1, D2, D3, D4, D5, D6, D7, D8, D9, PCLK, FCLK, RESET);
    parameter GSREN = "false";
    parameter LSREN = "true";

    output reg  Q;
    input  wire D0, D1, D2, D3, D4, D5, D6, D7, D8, D9;
    input  wire PCLK, FCLK, RESET;

    reg [9:0] sh;
    reg [3:0] ph;

    always @(posedge PCLK) sh <= {D9, D8, D7, D6, D5, D4, D3, D2, D1, D0};

    always @(posedge FCLK) begin
        if (RESET) begin
            ph <= 4'd0;
            Q  <= 1'b0;
        end else begin
            Q  <= sh[ph];
            ph <= (ph == 4'd9) ? 4'd0 : ph + 4'd1;
        end
    end
endmodule

// ---------------------------------------------------------------- TLVDS_OBUF
module TLVDS_OBUF (O, OB, I);
    output wire O, OB;
    input  wire I;
    assign O  = I;
    assign OB = ~I;
endmodule
