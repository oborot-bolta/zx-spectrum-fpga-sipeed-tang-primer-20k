// ============================================================================
//  tb_audio.v -- unit test for rtl/audio_mix.v
// ----------------------------------------------------------------------------
//  The DC blocker is the part that is easy to get wrong: an accumulator in the
//  same scale as the signal truncates every correction to zero and the average
//  never moves (pcm then keeps a permanent offset, and a step from the negative
//  peak to mid-scale leaves a +16384 constant on the DAC).
//
//  DC_SHIFT is overridden to 12 so the 10-time-constant settling fits in a short
//  simulation; the hardware value is 20 and only scales the time constant.
//
//  A. constant input: pcm must settle to ~0, not to the raw value
//  B. step from the negative peak to mid-scale: pcm starts at ~+16k and decays
//     back to ~0 (the old integer accumulator stayed at +16k forever)
//  C. aud_wr cadence is exactly one strobe per SMP_DIV clocks, and aud_l/aud_r
//     carry the filtered sample
// ============================================================================
`timescale 1ns / 1ps

module tb_audio;

    localparam integer SH = 12;            // overridden DC shift
    localparam integer SETTLE = 40_000;    // ~9.8 time constants at SH=12

    reg clk = 1'b0;
    always #9.92 clk = ~clk;               // ~50.4 MHz, period does not matter

    reg  rst_n = 1'b0;
    reg  ear = 1'b0;
    reg  [8:0] ay_a = 9'd0, ay_b = 9'd0, ay_c = 9'd0;
    reg  signed [15:0] covox = 16'sd0;
    reg  signed [15:0] saa   = 16'sd0;
    reg  signed [15:0] gs_l  = 16'sd0, gs_r = 16'sd0;

    wire signed [15:0] pcm, pcm_r;
    wire [15:0] aud_l, aud_r;
    wire aud_wr;

    audio_mix #(.DC_SHIFT(SH)) u (
        .clk   (clk),
        .rst_n (rst_n),
        .ear   (ear),
        .ay_a  (ay_a),
        .ay_b  (ay_b),
        .ay_c  (ay_c),
        .pcm   (pcm),
        .pcm_r (pcm_r),
        .aud_l (aud_l),
        .aud_r (aud_r),
        .aud_wr(aud_wr),
        .covox (covox),
        .saa   (saa),
        .gs_l  (gs_l),
        .gs_r  (gs_r)
    );

    integer fail = 0;

    task chk;
        input cond;
        input [8*96-1:0] msg;
        begin
            if (!cond) begin
                $display("AUDIO FAIL: %0s", msg);
                fail = fail + 1;
            end
        end
    endtask

    // Absolute value of a signed 16-bit sample as an integer.
    function integer mag;
        input signed [15:0] v;
        begin
            mag = (v < 0) ? -v : v;
        end
    endfunction

    // aud_wr period in clocks, measured between two consecutive strobes.
    integer wr_period;
    task meas_wr;
        integer guard;
        begin
            guard = 0;
            while (aud_wr !== 1'b1 && guard < 10000) begin
                @(posedge clk); guard = guard + 1;
            end
            @(posedge clk);                // leave the first strobe
            wr_period = 1;
            while (aud_wr !== 1'b1 && wr_period < 10000) begin
                @(posedge clk); wr_period = wr_period + 1;
            end
        end
    endtask

    integer i;
    reg signed [15:0] peak;

    initial begin
        $dumpfile("tb_audio.vcd");
        $dumpvars(0, tb_audio);

        repeat (8) @(posedge clk);
        rst_n = 1'b1;
        repeat (4) @(posedge clk);

        // ------------------------------------------ A: constant +2072 input
        // beeper high (+8192) with a silent AY (-6120) gives raw = +2072.
        ear = 1'b1;
        repeat (SETTLE) @(posedge clk);
        $display("A: pcm after settle = %0d (raw was +2072)", pcm);
        chk(mag(pcm) < 64, "A constant input is removed, not passed through");

        // ------------------- A2: AY channel A adds 255*16 = +4080 to the raw sum
        // With beeper high and AY silent the raw sum is +2072; selecting a full
        // AY level must move pcm by the full 4080 (the DC term has not moved
        // yet).  This is what catches a broken AY sum path: with ay_a..c tied
        // to zero the rest of the test cannot tell.
        ay_a = 8'd255;
        @(posedge clk); @(posedge clk);
        $display("A2: pcm after AY step = %0d (want ~+4080)", pcm);
        chk(pcm > 16'sd4000 && pcm < 16'sd4160,
            "A2 an AY channel reaches the mixer");
        ay_a = 8'd0;
        repeat (SETTLE) @(posedge clk);

        // ---------------------------------- B: step from -14312 to +2072
        ear = 1'b0;                        // raw = -8192 - 6120 = -14312
        repeat (SETTLE) @(posedge clk);
        $display("B: pcm at negative plateau = %0d", pcm);
        chk(mag(pcm) < 64, "B negative plateau is removed");

        ear = 1'b1;                        // step to +2072
        @(posedge clk); @(posedge clk);
        peak = pcm;
        $display("B: pcm right after the step = %0d (want ~+16384)", peak);
        chk(peak > 16'sd15000, "B step is passed through (headroom is intact)");

        // The old integer accumulator froze here and the DAC sat at +16384.
        repeat (SETTLE) @(posedge clk);
        $display("B: pcm after settle = %0d", pcm);
        chk(mag(pcm) < 64, "B offset decays back to zero (no frozen +16384)");

        // ------------------------------------------------- D: Covox step
        // audio_mix adds the 16-bit signed Covox word to the raw mix.  Silent
        // beeper + silent AY + covox = 0 must give the same idle point as
        // before, and a +2048 step must appear at the output immediately.
        covox = 16'sd2048;
        @(posedge clk); @(posedge clk);
        peak = pcm;
        $display("D: pcm after Covox step = %0d (want ~+2048)", peak);
        chk(peak > 16'sd1900 && peak < 16'sd2200,
            "D Covox step reaches the mixer at full scale");
        repeat (SETTLE) @(posedge clk);
        chk(mag(pcm) < 64, "D Covox DC is removed by the blocker");
        covox = 16'sd0;
        repeat (SETTLE) @(posedge clk);

        // ---------------------------------------------------- E: SAA step
        // The SAA1099 path is unipolar, scaled to 0..16320.  A +8192 step must
        // reach the mixer at that scale and then be removed by the blocker
        // (a sign-extension or width bug would show up here, not with saa=0).
        saa = 16'sd8192;
        @(posedge clk); @(posedge clk);
        peak = pcm;
        $display("E: pcm after SAA step = %0d (want ~+8192)", peak);
        chk(peak > 16'sd7900 && peak < 16'sd8400,
            "E SAA step reaches the mixer at the 64x scale");
        repeat (SETTLE) @(posedge clk);
        chk(mag(pcm) < 64, "E SAA DC is removed by the blocker");
        saa = 16'sd0;
        repeat (SETTLE) @(posedge clk);

        // ------------------------------------------- C: sample rate strobe
        meas_wr;
        $display("C: aud_wr period = %0d clk (want 525)", wr_period);
        chk(wr_period == 525, "C aud_wr runs at 25.2 MHz / 525 = 48 kHz");
        // aud_l/aud_r must carry the filtered sample, not the raw one.
        chk(aud_l === aud_r, "C both channels are fed (mono machine)");
        chk(mag(aud_l) < 64 + 2, "C island samples are DC free too");

        // Full-scale step from silence to all six channels plus beeper.
        @(negedge clk); ear=0;
        repeat (SETTLE) @(negedge clk);
        ear=1; ay_a=510; ay_b=510; ay_c=510;
        @(negedge clk);
        chk(pcm === 16'sh7fff, "TurboSound positive peak clips without wrapping");
        repeat (SETTLE) @(negedge clk);
        ear=0; ay_a=0; ay_b=0; ay_c=0;
        @(negedge clk);
        chk(pcm === 16'sh8000, "TurboSound negative peak clips without wrapping");

        // --------------------- F: sustained full-scale sum stays stable
        // raw = 8192 + 18360 + 4096 + 16320 = 46968.  At this test's
        // DC_SHIFT = 12 the accumulator cannot overflow, so the width of
        // dc_acc is covered by tb_audio_dc.v; here the point is that the
        // widened 17-bit raw sum is mixed and DC-blocked as a whole.
        ear = 1'b1; ay_a = 510; ay_b = 510; ay_c = 510;
        covox = 16'sd4096; saa = 16'sd16320;
        repeat (SETTLE) @(posedge clk);
        $display("F: pcm at sustained full scale = %0d (raw 46968)", pcm);
        chk(mag(pcm) < 64, "F full-scale sum is DC blocked as a whole");
        ear = 1'b0; ay_a = 0; ay_b = 0; ay_c = 0;
        covox = 16'sd0; saa = 16'sd0;

        if (fail) begin
            $display("AUDIO FAILED (%0d)", fail);
            $fatal(1, "tb_audio failed");
        end
        $display("AUDIO PASS");
        $finish;
    end

    initial begin
        #12_000_000;
        $display("AUDIO: timeout");
        $fatal(1, "tb_audio timeout");
    end

endmodule


