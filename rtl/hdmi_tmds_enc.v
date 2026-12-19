// ============================================================================
//  hdmi_tmds_enc.v -- TMDS symbol encoder for one HDMI lane
// ----------------------------------------------------------------------------
//  Straight Verilog-2005 port of `tmds_channel.sv` from hdl-util/hdmi
//  (Sameer Puri, MIT licence), which implements HDMI 1.4a sections 5.2.2.1
//  (video guard band), 5.2.3.3 (data island guard band) and 5.4 (8b/10b
//  coding).  The variable names match Figure 5-7 so the code can be compared
//  with the specification.
//
//  Modes: 0 = control period, 1 = video data, 2 = video guard band,
//         3 = data island (TERC4), 4 = data island guard band.
//  The 10-bit result is LSB first on the wire (bit 0 is transmitted first),
//  which is how the Gowin OSER10 primitive shifts it out as well.
// ============================================================================
`default_nettype none

module hdmi_tmds_enc #(
    parameter CN = 0            // 0 = blue, 1 = green, 2 = red
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] video,    // pixel byte of this lane
    input  wire [3:0] island,   // TERC4 nibble (data island) / control bits
    input  wire [1:0] ctrl,     // {vsync, hsync}
    input  wire [2:0] mode,
    output reg  [9:0] tmds
);

    reg  signed [4:0] acc;
    reg  signed [4:0] acc_add;
    reg         [8:0] q_m;
    reg         [9:0] q_out;
    reg         [3:0] n1d;
    reg         [3:0] n1q_raw;
    reg  signed [4:0] n1q, n0q;
    integer i;

    // Sequential chain whatever is a prefix of 1s.
    always @(*) begin
        n1d = 4'd0;
        for (i = 0; i < 8; i = i + 1)
            n1d = n1d + {3'd0, video[i]};

        if (n1d > 4'd4 || (n1d == 4'd4 && video[0] == 1'b0)) begin
            q_m[0] = video[0];
            for (i = 0; i < 7; i = i + 1)
                q_m[i + 1] = q_m[i] ~^ video[i + 1];
            q_m[8] = 1'b0;
        end else begin
            q_m[0] = video[0];
            for (i = 0; i < 7; i = i + 1)
                q_m[i + 1] = q_m[i] ^ video[i + 1];
            q_m[8] = 1'b1;
        end

        n1q_raw = 4'd0;
        for (i = 0; i < 8; i = i + 1)
            n1q_raw = n1q_raw + {3'd0, q_m[i]};
        n1q = {1'b0, n1q_raw};
        n0q = 5'sd8 - n1q;

        if (acc == 5'sd0 || n1q == n0q) begin
            if (q_m[8]) begin
                acc_add = n1q - n0q;
                q_out   = {~q_m[8], q_m[8], q_m[7:0]};
            end else begin
                acc_add = n0q - n1q;
                q_out   = {~q_m[8], q_m[8], ~q_m[7:0]};
            end
        end else if ((acc > 5'sd0 && n1q > n0q) || (acc < 5'sd0 && n1q < n0q)) begin
            q_out   = {1'b1, q_m[8], ~q_m[7:0]};
            acc_add = (n0q - n1q) + (q_m[8] ? 5'sd2 : 5'sd0);
        end else begin
            q_out   = {1'b0, q_m[8], q_m[7:0]};
            acc_add = (n1q - n0q) - (~q_m[8] ? 5'sd2 : 5'sd0);
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) acc <= 5'sd0;
        else        acc <= (mode != 3'd1) ? 5'sd0 : acc + acc_add;
    end

    // ------------------------------------------------------ control coding
    reg [9:0] control_coding;
    always @(*) begin
        case (ctrl)
            2'b00:   control_coding = 10'b1101010100;
            2'b01:   control_coding = 10'b0010101011;
            2'b10:   control_coding = 10'b0101010100;
            default: control_coding = 10'b1010101011;
        endcase
    end

    // ---------------------------------------------------------- TERC4 coding
    reg [9:0] terc4_coding;
    always @(*) begin
        case (island)
            4'b0000: terc4_coding = 10'b1010011100;
            4'b0001: terc4_coding = 10'b1001100011;
            4'b0010: terc4_coding = 10'b1011100100;
            4'b0011: terc4_coding = 10'b1011100010;
            4'b0100: terc4_coding = 10'b0101110001;
            4'b0101: terc4_coding = 10'b0100011110;
            4'b0110: terc4_coding = 10'b0110001110;
            4'b0111: terc4_coding = 10'b0100111100;
            4'b1000: terc4_coding = 10'b1011001100;
            4'b1001: terc4_coding = 10'b0100111001;
            4'b1010: terc4_coding = 10'b0110011100;
            4'b1011: terc4_coding = 10'b1011000110;
            4'b1100: terc4_coding = 10'b1010001110;
            4'b1101: terc4_coding = 10'b1001110001;
            4'b1110: terc4_coding = 10'b0101100011;
            default: terc4_coding = 10'b1011000011;
        endcase
    end

    // -------------------------------------------------------- guard bands
    wire [9:0] video_guard_band =
        (CN == 0 || CN == 2) ? 10'b1011001100 : 10'b0100110011;

    wire [9:0] data_guard_band =
        (CN == 1 || CN == 2) ? 10'b0100110011 :
        (ctrl == 2'b00)      ? 10'b1010001110 :
        (ctrl == 2'b01)      ? 10'b1001110001 :
        (ctrl == 2'b10)      ? 10'b0101100011 : 10'b1011000011;

    // ------------------------------------------------------------- output
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tmds <= 10'b1101010100;
        end else begin
            case (mode)
                3'd0:    tmds <= control_coding;
                3'd1:    tmds <= q_out;
                3'd2:    tmds <= video_guard_band;
                3'd3:    tmds <= terc4_coding;
                default: tmds <= data_guard_band;
            endcase
        end
    end

endmodule

`default_nettype wire
