// ============================================================================
// ddr3_mem.v (SIMULATION MODEL) -- behavioural stand-in for the Gowin DDR3 MIG
// ----------------------------------------------------------------------------
// Same module name and ports as rtl/ddr3_mem.v, but no DDR3 pins and no
// vendor netlist: an array of 8 KiB banks with a fixed
// read latency, driven by the Gowin app-interface handshake (cmd / wr_data /
// rd_data).  Used by the iverilog testbenches; the real build compiles
// rtl/ddr3_mem.v instead.
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module ddr3_mem #(
    parameter integer LAT = 10,         // read latency, clk_out cycles
    parameter GS_EN = 0,
    parameter STALL = 0
) (
    input  wire         clk_27,
    input  wire         memory_clk,     // unused here (the model clocks itself)
    input  wire         pll_lock,       // unused
    input  wire         rst_n,

    output wire         clk_out,
    output wire         calib,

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

    // 99.56 MHz user clock
    reg clk_r = 1'b0;
    always #5.022 clk_r = ~clk_r;
    assign clk_out = clk_r;

    // calibration completes after ~2 us
    reg [7:0] cal_cnt = 8'd0;
    reg       cal_r   = 1'b0;
    always @(posedge clk_r or negedge rst_n) begin
        if (!rst_n) begin
            cal_cnt <= 8'd0;
            cal_r   <= 1'b0;
        end else if (!cal_r) begin
            cal_cnt <= cal_cnt + 8'd1;
            if (cal_cnt == 8'd200) cal_r <= 1'b1;
        end
    end
    assign calib = cal_r;

    reg die = 0;                       // test-only: DDR stops accepting commands
    reg [3:0] phase = 0;
    always @(posedge clk_r) if (STALL) phase <= phase + 1'b1;
    assign app_cmd_rdy = !die && (!STALL || phase[1]);
    assign app_wrdy    = !die && (!STALL || phase[2]);

    // ---------------------------------------------------------- memory array
    localparam integer LINES = (GS_EN ? 512 : 416) * 512;
    reg [127:0] mem [0:LINES-1];
    integer i;
    initial for (i = 0; i < LINES; i = i + 1) mem[i] = 128'd0;

    wire [17:0] widx = app_addr[20:3];   // word address: 8 words (16 B) per line
    always @(posedge clk_r)
        if (app_cmd_en && app_cmd_rdy && (app_addr[27:3] < LINES) !== 1'b1)
            $fatal(1, "DDR model address outside configured memory: %h", app_addr);

    // --------------------------------------------------------------- write
    // The real Gowin MIG takes the write data in the SAME clock as the
    // command: auto11 on hardware accepted three commands whose data arrived
    // one cycle later and then wedged forever (cmd_ready stuck low).  The
    // model enforces that rule so a regression fails in simulation instead
    // of only on the board.
    reg [127:0] cur;
    integer b;
    integer wr_nodata = 0;
    always @(posedge clk_r) begin
        if (app_wen && app_wrdy && (app_cmd_en && app_cmd_rdy && app_cmd == 3'd0) !== 1'b1)
            $fatal(1,"DDR3 accepted data without write command");
        if (app_cmd_en && app_cmd_rdy && (app_cmd == 3'd0)) begin
            if (!(app_wen && app_wend && app_wrdy)) begin
                wr_nodata = wr_nodata + 1;
                $fatal(1,"DDR3 write command without accepted data");
            end
            // merge into the array: mask bit 1 = byte is NOT written
            cur = mem[widx];
            for (b = 0; b < 16; b = b + 1)
                if (!app_wmask[b])
                    cur[8*b +: 8] = app_wdata[8*b +: 8];
            mem[widx] <= cur;
        end
    end

    // ---------------------------------------------------------------- read
    reg [127:0] rd_q  = 128'd0;
    reg         rd_v  = 1'b0;
    reg [7:0]   lat_cnt = 8'd0;
    reg         busy = 1'b0;
    reg [17:0]  r_idx = 18'd0;
    localparam integer LATC = LAT;

    always @(posedge clk_r) begin
        rd_v <= 1'b0;
        if (app_cmd_en && app_cmd_rdy && (app_cmd == 3'd1)) begin
            busy    <= 1'b1;
            lat_cnt <= 8'd0;
            r_idx   <= widx;
        end else if (busy) begin
            if (lat_cnt == LATC[7:0]) begin
                busy  <= 1'b0;
                rd_q  <= mem[r_idx];
                rd_v  <= 1'b1;
            end else begin
                lat_cnt <= lat_cnt + 8'd1;
            end
        end
    end

    assign app_rdata  = rd_q;
    assign app_rvalid = rd_v;
    assign app_rend   = rd_v;

    // ------------------------------------------------------- unused DDR pins
    assign ddr_addr    = 14'd0;
    assign ddr_bank    = 3'd0;
    assign ddr_cs      = 1'b0;
    assign ddr_ras     = 1'b1;
    assign ddr_cas     = 1'b1;
    assign ddr_we      = 1'b1;
    assign ddr_ck      = 1'b0;
    assign ddr_ck_n    = 1'b1;
    assign ddr_cke     = 1'b0;
    assign ddr_odt     = 1'b0;
    assign ddr_reset_n = 1'b0;
    assign ddr_dm      = 2'b00;

endmodule

`default_nettype wire
