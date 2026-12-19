// ============================================================================
//  i2s_pt8211.v -- I2S transmitter for the PT8211-S 16-bit stereo DAC
// ----------------------------------------------------------------------------
//  BCK  = clk/16  = 1.575 MHz  (25.2 MHz video_clk)
//  fs   = BCK/32  = 49.2 kHz   (PT8211 is a plain R-2R DAC, no PLL -- any
//                               near-48k rate is fine)
//  PT8211 timing: MSB-first, NO 1-bit left delay (unlike WM8731); DIN is
//  updated on the BCK falling edge here and latched by the DAC on the rising
//  edge.  WS low = left channel.  PA_EN is tied high on the Tang Primer 20K
//  board (R16), no control line needed.
//
//  Half-frame schedule (cnt = BCK rising-edge counter, 0..31):
//    falling cnt==15 : ws<-1, sh<-right   (right half: rising 16..31)
//    falling cnt==31 : ws<-0, sh<-left    ( left half: rising 0..15)
//    otherwise       : shift left by 1
// ============================================================================

module i2s_pt8211 (
    input  wire        clk,        // video_clk (25.2 MHz)
    input  wire        rst_n,

    input  wire [15:0] left,
    input  wire [15:0] right,

    output wire        io_bck,
    output wire        io_ws,
    output wire        io_din
);

    // ---------------------------------------------------------- BCK generator
    reg [3:0] div = 4'd0;                       // /16
    always @(posedge clk) div <= div + 4'd1;

    wire bck       = div[3];                    // 50% duty
    wire tick_rise = (div == 4'd7);             // bck 0->1 on this clk edge
    wire tick_fall = (div == 4'd15);            // bck 1->0

    // ------------------------------------------------------ BCK-edge counter
    reg [4:0] cnt = 5'd0;                       // 0..31
    always @(posedge clk) begin
        if (!rst_n)           cnt <= 5'd0;
        else if (tick_rise)   cnt <= (cnt == 5'd31) ? 5'd0 : (cnt + 5'd1);
    end

    // --------------------------------------------- WS + shift register (fall)
    reg        ws_r = 1'b0;
    reg [15:0] sh   = 16'd0;

    always @(posedge clk) begin
        if (!rst_n) begin
            ws_r <= 1'b0;
            sh   <= 16'd0;
        end else if (tick_fall) begin
            if (cnt == 5'd15)      begin ws_r <= 1'b1; sh <= right; end
            else if (cnt == 5'd31) begin ws_r <= 1'b0; sh <= left;  end
            else                   sh <= {sh[14:0], 1'b0};
        end
    end

    assign io_bck = bck;
    assign io_ws  = ws_r;
    assign io_din = sh[15];

endmodule