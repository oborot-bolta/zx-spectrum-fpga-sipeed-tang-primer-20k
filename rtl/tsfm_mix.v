`default_nettype none
// Pan #FF left and #FE right, with 1/4 crossfeed and centered beeper.
module tsfm_mix (
    input wire clk, rst_n, ear,
    input wire signed [15:0] fm0, fm1,
    input wire [9:0] psg0, psg1,
    output wire signed [15:0] left, right,
    output reg [15:0] aud_l, aud_r,
    output reg aud_wr,
    input wire signed [15:0] covox, // 8-bit Covox DAC, mono centre
    input wire signed [15:0] saa_l, saa_r, // SAA1099, already centred
    input wire signed [15:0] gs_l, gs_r // General Sound, bipolar, per side
);
    // Let JT03 flush the operator pipeline before feeding the DC filters.
    reg [12:0] warm = 0;
    wire ready = rst_n && (&warm);
    reg signed [16:0] a, b;
    reg [9:0] div;
    always @(posedge clk) begin
        if (!rst_n) warm <= 0;
        else if (!ready) warm <= warm + 1'b1;
        a <= (fm0 >>> 1) + $signed({1'b0,psg0,4'b0});
        b <= (fm1 >>> 1) + $signed({1'b0,psg1,4'b0});
        if (!rst_n) begin
            div <= 0;
            aud_wr <= 0;
            aud_l <= 0;
            aud_r <= 0;
        end else begin
            aud_wr <= div == 524;
            div <= div == 524 ? 10'd0 : div + 1'b1;
            if (div == 524) begin
                aud_l <= left;
                aud_r <= right;
            end
        end
    end
    tsfm_side l(clk, ready, ear, covox, saa_l, a, b, gs_l, left);
    tsfm_side r(clk, ready, ear, covox, saa_r, b, a, gs_r, right);
endmodule

module tsfm_side (
    input wire clk, ready, ear,
    input wire signed [15:0] covox,
    input wire signed [15:0] saa,
    input wire signed [16:0] main_ch, cross_ch,
    input wire signed [15:0] gs, // General Sound side, added after the blocker
    output reg signed [15:0] pcm
);
    // Q20 average.  18 bits: FM (32752) + cross/4 (8191) + Covox (4096) +
    // SAA (16320) + beeper (6144) = 67503 no longer fits signed 17 bits.
    // The GS sample is added after the blocker (bipolar DAC, centred by
    // construction), so it does not enter this sum.
    reg signed [17:0] raw;
    reg signed [37:0] dc;
    wire signed [18:0] hp = $signed(raw) - $signed(dc[37:20]);
    wire signed [17:0] m17 = $signed(main_ch);
    wire signed [17:0] x17 = $signed(cross_ch) >>> 2;
    wire signed [17:0] c17 = $signed(covox);
    wire signed [17:0] s17 = $signed(saa);
    wire signed [17:0] e17 = ear ? 18'sd6144 : -18'sd6144;
    // 19-bit hp plus a 16-bit signed GS sample: 20 bits.
    wire signed [19:0] mix = $signed(hp) + $signed({{4{gs[15]}}, gs});
    always @(posedge clk) begin
        if (!ready) begin
            raw <= 0;
            dc <= 0;
            pcm <= 0;
        end else begin
            raw <= m17 + x17 + c17 + s17 + e17;
            dc <= dc + hp;
            // Saturate the blocker output plus the GS term to a 16-bit sample.
            pcm <= (mix > 20'sd32767) ? 16'sd32767 :
                   (mix < -20'sd32768) ? -16'sd32768 : mix[15:0];
        end
    end
endmodule
`default_nettype wire
