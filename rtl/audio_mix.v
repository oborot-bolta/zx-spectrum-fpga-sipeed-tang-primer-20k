// ============================================================================
//  audio_mix.v -- ZX Spectrum sound mixer (beeper + AY-3-8910)
// ----------------------------------------------------------------------------
//  Sources
//    beeper : ULA port $FE bit 4, one bit, +-8192
//    AY     : three channel pairs (0..510 each) from two AY log volume tables,
//             summed, scaled and DC-blocked without reducing single-AY gain
//    Covox  : 8-bit DAC, centred, +-4096
//    SAA    : SAA1099, unipolar 0..16320 (L/R averaged), DC removed below
//    GS     : General Sound stereo DAC, bipolar +-16128 per side, added after
//             the blocker (see the note at `gsl`/`gsr`)
//
//  The AY output is unipolar (a silent chip drives 0, not mid-scale), so the
//  raw sum carries a DC term: -8192 from the idle beeper plus -6120 from the
//  idle AY.  Feeding that straight into the DAC would shift the operating point
//  of the amplifier and produce a click whenever the AY starts or stops
//  playing.  Real hardware removes it with the output coupling capacitor, so
//  the same is done here with a one-pole DC blocker.
//
//  Outputs
//    pcm/pcm_r        continuous 16-bit signed stereo mix for the I2S DAC
//    aud_l/aud_r/wr   copy sampled at exactly 48 kHz for the HDMI data islands
//                     (25.2 MHz / 525 = 48 kHz, no resampling, no clock domain
//                     crossing: the HDMI side runs from the same pixel clock)
// ============================================================================
`default_nettype none

module audio_mix (
    input  wire               clk,        // video_clk 25.2 MHz
    input  wire               rst_n,
    input  wire               ear,        // beeper bit (ULA port $FE, bit 4)
    input  wire [8:0]         ay_a,       // two AYs summed per channel, 0..510
    input  wire [8:0]         ay_b,
    input  wire [8:0]         ay_c,
    output reg  signed [15:0] pcm,        // to the PT8211, left
    output reg  signed [15:0] pcm_r,      // to the PT8211, right
    output reg  [15:0]        aud_l,      // 48 kHz sample, signed
    output reg  [15:0]        aud_r,
    output reg                aud_wr,     // one-clk strobe, one per sample
    input  wire signed [15:0] covox,      // 8-bit Covox DAC, mono centre
    input  wire signed [15:0] saa,        // SAA1099, L/R averaged, centred
    input  wire signed [15:0] gs_l,       // General Sound left, centred
    input  wire signed [15:0] gs_r        // General Sound right, centred
);

    // 1-pole high pass: dc <= dc + (raw - dc) >> DC_SHIFT.  At 25.2 MHz a shift
    // of 20 puts the corner at 25.2e6 / (2*pi*2^20) ~ 3.8 Hz -- below the AY's
    // lowest note (~55 Hz), so the music is untouched and only the DC term and
    // the switching steps are removed.
    parameter DC_SHIFT = 20;

    // 48 kHz: 525 = 25 200 000 / 48 000 exactly.
    localparam [9:0] SMP_DIV = 10'd525;

    // Beeper: +-8192, i.e. a quarter of the 16-bit range.
    wire signed [15:0] bee = ear ? 16'sd8192 : -16'sd8192;

    // Both AYs: 0..1530 scaled to 0..24480. Preserve single-AY gain and bias.
    wire [10:0]        ay_sum = ay_a + ay_b + ay_c;
    wire signed [15:0] ay_u   = {1'b0, ay_sum, 4'b0000};
    wire signed [15:0] ayv    = ay_u - 16'sd6120;

    // 17 bits: the worst case (AY 18360 + beeper 8192 + Covox 4096 + SAA
    // 16320 = 46968) does not fit in a signed 16-bit sum any more.  The GS
    // pair is *not* in this sum: it is stereo, so it is added per side after
    // the blocker (see `hp_l`/`hp_r` below).
    wire signed [16:0] raw    = {bee[15], bee} + {ayv[15], ayv} +
                                {covox[15], covox} + {saa[15], saa};

    // The average is kept in Q(DC_SHIFT) fixed point: the accumulator is the
    // running sum of the *error*, so a 1-LSB-per-clock correction is not lost to
    // truncation.  A signed 36-bit Q20 accumulator can only hold an average up
    // to 32767, which a sustained +46936 input (all sources at maximum) would
    // exceed and wrap, so the accumulator is 38 bits: |avg| <= 131071.
    reg  signed [37:0] dc_acc;
    wire signed [37:0] raw36  = {{21{raw[16]}}, raw};
    wire signed [37:0] dc_q   = dc_acc >>> DC_SHIFT;
    wire signed [37:0] hp     = raw36 - dc_q;
    wire signed [37:0] dc_nx  = dc_acc + hp;

    // The GS is the only stereo source and its DAC is bipolar by construction:
    // the 8-bit sample is centred with XOR $80 and then multiplied by the
    // per-channel volume, so a silent module drives 0, not mid-scale.  It is
    // therefore added *after* the blocker.  Blocking each side separately would
    // need a second 38-bit accumulator (~76 flops at 25.2 MHz) for no audible
    // gain -- any residual GS offset is removed by the output capacitor on
    // hardware.  With GS_EN = 0 both inputs are constant and fold away.
    wire signed [38:0] gsl  = {{23{gs_l[15]}}, gs_l};
    wire signed [38:0] gsr  = {{23{gs_r[15]}}, gs_r};
    wire signed [38:0] hp_l = hp + gsl;
    wire signed [38:0] hp_r = hp + gsr;

    // A sudden change from one extreme to the other can exceed 16 bits.  The
    // comparison must use the full width: a truncated slice would alias a large
    // excursion (e.g. 131072) into a small in-range value.
    function signed [15:0] sat;
        input signed [38:0] v;
        begin
            sat = (v > 39'sd32767)  ? 16'sd32767  :
                  (v < -39'sd32768) ? -16'sd32768 : v[15:0];
        end
    endfunction

    wire signed [15:0] lfix = sat(hp_l);
    wire signed [15:0] rfix = sat(hp_r);

    reg [9:0] sdiv;

    always @(posedge clk) begin
        if (!rst_n) begin
            dc_acc <= 38'sd0;
            pcm    <= 16'sd0;
            pcm_r  <= 16'sd0;
            sdiv   <= 10'd0;
            aud_l  <= 16'sd0;
            aud_r  <= 16'sd0;
            aud_wr <= 1'b0;
        end else begin
            dc_acc <= dc_nx;
            pcm    <= lfix;
            pcm_r  <= rfix;
            aud_wr <= 1'b0;
            if (sdiv == SMP_DIV - 10'd1) begin
                sdiv   <= 10'd0;
                aud_l  <= lfix;
                aud_r  <= rfix;
                aud_wr <= 1'b1;
            end else begin
                sdiv <= sdiv + 10'd1;
            end
        end
    end

endmodule

`default_nettype wire
