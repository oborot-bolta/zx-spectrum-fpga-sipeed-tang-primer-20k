// tb_aytest.v -- ay_test (AY hardware smoke test) against the real AY core.
// Reproduces ce_7mn (fractional 7.005 MHz enable) and ce_ay (/4) exactly as
// clkgen/zx_top do, runs ay_test with a shortened note period, and checks:
//   * the 440 Hz note period is 3984 AY clocks (439.57 Hz),
//   * the 880 Hz note period is 1992 AY clocks (882.9 Hz),
//   * all three channels are in phase, so the mixer swing is ~12240 LSB.
`timescale 1ns / 1ps
`default_nettype none

module tb_aytest;

    reg clk = 1'b0;
    always #19.841270 clk = ~clk;              // 25.2 MHz

    reg rst_n = 1'b0;

    // ------------------------------------------------ ce_7mn / ce_ay (as RTL)
    reg  [16:0] acc = 17'd0;
    wire [17:0] acc_sum = {1'b0, acc} + {1'b0, 17'd36435};
    wire        ce_7mn  = acc_sum[17];
    always @(posedge clk) acc <= acc_sum[16:0];

    reg [1:0] ay_div = 2'd0;
    reg       ce_ay  = 1'b0;
    always @(posedge clk) begin
        ce_ay <= 1'b0;
        if (!rst_n)          ay_div <= 2'd0;
        else if (ce_7mn) begin
            ay_div <= ay_div + 2'd1;
            if (ay_div == 2'd3) ce_ay <= 1'b1;
        end
    end

    // --------------------------------------------------------------- DUT chain
    wire       tst_adr, tst_dat;
    wire [7:0] tst_din;

    ay_test #(.TST_HALF(25'd1_500_000)) u_test (   // 59.5 ms per note
        .clk   (clk),
        .rst_n (rst_n),
        .adr   (tst_adr),
        .dat   (tst_dat),
        .din   (tst_din)
    );

    wire [7:0] ay_a, ay_b, ay_c, ay_dout;
    ay38910 u_ay (
        .clk     (clk),
        .rst_n   (rst_n),
        .ena     (ce_ay),
        .addr_wr (tst_adr),
        .data_wr (tst_dat),
        .din     (tst_din),
        .dout    (ay_dout),
        .out_a   (ay_a),
        .out_b   (ay_b),
        .out_c   (ay_c)
    );

    wire signed [15:0] pcm;
    wire [15:0]        aud_l, aud_r;
    wire               aud_wr;
    audio_mix u_mix (
        .clk   (clk),
        .rst_n (rst_n),
        .ear   (1'b0),
        .ay_a  ({1'b0,ay_a}),
        .ay_b  ({1'b0,ay_b}),
        .ay_c  ({1'b0,ay_c}),
        .pcm   (pcm),
        .aud_l (aud_l),
        .aud_r (aud_r),
        .aud_wr(aud_wr),
        .covox (16'sd0),
        .saa   (16'sd0),
        .gs_l  (16'sd0),
        .gs_r  (16'sd0)
    );

    // ------------------------------------------------------------ measurement
    integer ena_cnt  = 0;
    integer per_cnt  = 0;
    integer per_last = 0;
    integer per_440  = 0, per_880 = 0;
    integer edges    = 0;
    reg     a_q      = 1'b0;
    integer pmax     = 0, pmin = 0;
    reg     win      = 1'b0;
    integer clkcnt   = 0;
    integer k;

    always @(posedge clk) begin
        if (!rst_n) begin
            a_q <= 1'b0;
            win <= 1'b0;
        end else begin
            clkcnt <= clkcnt + 1;
            if (clkcnt == 3000000) win <= 1'b1;
            if (ce_ay) ena_cnt <= ena_cnt + 1;
            a_q <= ay_a != 8'd0;
            if (ay_a != 8'd0 && !a_q) begin        // rising edge of the tone
                per_cnt = ena_cnt - per_last;
                per_last = ena_cnt;
                edges = edges + 1;
                if (edges > 1) begin
                    if (u_test.hi == 1'b0) per_440 = per_cnt;
                    else                   per_880 = per_cnt;
                end
            end
            if (win) begin
                if (pcm > pmax) pmax = pcm;
                if (pcm < pmin) pmin = pcm;
            end
        end
    end

    initial begin
        for (k = 0; k < 20; k = k + 1) @(posedge clk);
        rst_n = 1'b1;
        repeat (8000000) @(posedge clk);          // ~317 ms
        $display("AYTEST: per_440=%0d (f=%f Hz) per_880=%0d (f=%f Hz) edges=%0d",
                 per_440, 1751250.0 / per_440, per_880, 1751250.0 / per_880, edges);
        $display("AYTEST: pcm min=%0d max=%0d pp=%0d", pmin, pmax, pmax - pmin);
        if (per_440 > 3980 && per_440 < 3988 &&
            per_880 > 1980 && per_880 < 1990 &&
            (pmax - pmin) > 11000)
            $display("AYTEST PASS");
        else
            $display("AYTEST FAIL");
        $finish;
    end

endmodule

`default_nettype wire
