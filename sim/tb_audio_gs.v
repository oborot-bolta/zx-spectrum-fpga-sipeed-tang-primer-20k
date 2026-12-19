// ============================================================================
//  tb_audio_gs.v -- General Sound stereo pair in rtl/audio_mix.v
// ----------------------------------------------------------------------------
//  GS is the only stereo source.  Its DAC is bipolar and centred by
//  construction (the 8-bit sample is XORed with $80 and scaled by the
//  per-channel volume), so audio_mix adds it *after* the DC blocker and keeps a
//  single accumulator for the mono sources.
//
//  A. left only  : pcm moves by the GS level, pcm_r stays at the mono point
//  B. right only : the reverse
//  C. polarity   : -8000 on the left gives -8000, not a mid-scale offset
//  D. no blocker : a sustained GS level is passed through unchanged (if it were
//                  summed before the blocker, pcm_r would drift by -8000)
//  E. saturation : hp + GS clips at both rails instead of wrapping
//  F. 48 kHz copy: aud_l/aud_r carry the per-side sample
//
//  DC_SHIFT is overridden to 12 (as in tb_audio.v) so the mono blocker settles
//  within the run; the production value only changes the time constant.  The
//  blocker decays asymptotically, so the mono point is compared with a small
//  tolerance (tb_audio.v uses the same <64 window at this shift).
// ============================================================================
`timescale 1ns / 1ps

module tb_audio_gs;

    localparam integer SH     = 12;
    localparam integer SETTLE = 40_000;
    localparam integer TOL    = 3;

    reg clk = 1'b0;
    always #9.92 clk = ~clk;

    reg  rst_n = 1'b0;
    reg  ear = 1'b0;
    reg  [8:0] ay_a = 9'd0, ay_b = 9'd0, ay_c = 9'd0;
    reg  signed [15:0] covox = 16'sd0, saa = 16'sd0;
    reg  signed [15:0] gs_l = 16'sd0, gs_r = 16'sd0;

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

    function integer dist;
        input signed [15:0] v;
        input integer want;
        begin
            dist = v - want;
            if (dist < 0) dist = -dist;
        end
    endfunction

    task chk;
        input cond;
        input [8*96-1:0] msg;
        begin
            // Strict on purpose: `if (!cond)` treats an X comparison as a
            // pass, so a channel that went unknown would report AUDIO-GS PASS.
            if (cond !== 1'b1) begin
                $display("AUDIO-GS FAIL: %0s (pcm=%0d pcm_r=%0d)", msg, pcm, pcm_r);
                fail = fail + 1;
            end
        end
    endtask

    integer guard, i;
    reg [15:0] held_l, held_r;

    initial begin
        repeat (8) @(posedge clk);
        rst_n = 1'b1;
        repeat (4) @(posedge clk);

        // ----------------------------------------- silence, GS off (A0)
        repeat (SETTLE) @(posedge clk);
        chk(dist(pcm, 0) <= TOL && dist(pcm_r, 0) <= TOL,
            "A0 silent mono mix is DC free with GS at 0");
        chk(pcm === pcm_r, "A0 a mono machine drives both channels alike");

        // ------------------------------------------- A: left channel only
        gs_l = 16'sd8000;
        @(posedge clk); @(posedge clk);
        chk(dist(pcm, 8000) <= TOL, "A GS left reaches pcm at full scale");
        chk(dist(pcm_r, 0) <= TOL, "A GS left does not leak into pcm_r");

        // ----------------- D: sustained level must not be blocked away,
        // and must not move the mono operating point either.
        repeat (SETTLE) @(posedge clk);
        chk(dist(pcm, 8000) <= TOL, "D sustained GS level is passed, not blocked");
        chk(dist(pcm_r, 0) <= TOL, "D GS does not shift the mono operating point");

        // ------------------------------------------- B: right channel only
        gs_l = 16'sd0;
        gs_r = 16'sd6000;
        @(posedge clk); @(posedge clk);
        chk(dist(pcm, 0) <= TOL && dist(pcm_r, 6000) <= TOL,
            "B GS right reaches only pcm_r");

        // ---------------------------------------------- C: negative polarity
        gs_l = -16'sd8000;
        gs_r = -16'sd6000;
        @(posedge clk); @(posedge clk);
        chk(dist(pcm, -8000) <= TOL, "C GS left is bipolar, no mid-scale offset");
        chk(dist(pcm_r, -6000) <= TOL, "C GS right is bipolar too");

        // ---------------------------------------- E: saturation, not wrapping
        // Force the mono point so both rails are reachable in one step.
        force u.hp = 38'sd30000;
        gs_l = 16'sd16128; gs_r = 16'sd0;
        @(posedge clk); @(posedge clk);
        chk(pcm === 16'sh7fff, "E positive overflow clips at the rail");
        chk(pcm_r === 16'sd30000, "E the other side is untouched");

        force u.hp = -38'sd30000;
        gs_l = 16'sd0; gs_r = -16'sd16128;
        @(posedge clk); @(posedge clk);
        chk(pcm === -16'sd30000, "E the unanswered side stays negative");
        chk(pcm_r === 16'sh8000, "E negative overflow clips at the rail");
        release u.hp;

        gs_l = 16'sd0; gs_r = 16'sd0;
        repeat (SETTLE) @(posedge clk);

        // -------------------------------- F: aud_wr cadence with a GS split
        gs_l = 16'sd4000; gs_r = -16'sd4000;
        repeat (4) @(posedge clk);
        // Wait for a sample strobe taken *after* the split so the island copy
        // cannot be a stale pre-split value.
        guard = 0;
        while (aud_wr !== 1'b1 && guard < 10000) begin
            @(posedge clk); guard = guard + 1;
        end
        chk(guard < 10000, "F aud_wr keeps running with GS active");
        @(negedge clk);
        chk(aud_l === pcm && aud_r === pcm_r,
            "F island samples follow the continuous output");
        chk(dist(pcm_r, -4000) <= TOL && dist(pcm, 4000) <= TOL,
            "F the split survives the 48 kHz copy");
        held_l = aud_l; held_r = aud_r;
        // A snapshot, not a live value: move the GS pair right after the
        // strobe and require the 48 kHz copy to keep the old sample while the
        // continuous output already follows the new one.
        gs_l = 16'sd2000; gs_r = -16'sd2000;
        repeat (4) @(posedge clk);
        chk(dist(pcm, 2000) <= TOL, "F the continuous output follows the new split");
        chk({aud_l, aud_r} === {held_l, held_r},
            "F the island sample holds until the next strobe");
        // ... and catches up on the next strobe.
        guard = 0;
        while (aud_wr !== 1'b1 && guard < 10000) begin
            @(posedge clk); guard = guard + 1;
        end
        chk(guard < 10000, "F a second strobe arrives");
        @(negedge clk);
        chk(dist(aud_l, 2000) <= TOL && dist(aud_r, -2000) <= TOL,
            "F the island sample catches up on the next strobe");

        if (fail) begin
            $display("AUDIO-GS FAILED (%0d)", fail);
            $fatal(1, "tb_audio_gs failed");
        end
        $display("AUDIO-GS PASS");
        $finish;
    end

    initial begin
        #12_000_000;
        $display("AUDIO-GS: timeout");
        $fatal(1, "tb_audio_gs timeout");
    end

endmodule
