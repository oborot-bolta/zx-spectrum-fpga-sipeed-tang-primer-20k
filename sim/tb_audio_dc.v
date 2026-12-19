`timescale 1ns/1ps
// ============================================================================
//  tb_audio_dc.v -- DC blocker at the production shift (DC_SHIFT = 20)
//
//  The full-scale raw sum is 8192 (beeper) + 18360 (both AYs) + 4096 (Covox) +
//  16320 (SAA) = 46968.  A signed 36-bit Q20 accumulator can only hold an
//  average up to 32767, so it wrapped and produced a limit cycle instead of
//  settling.  This test drives the worst case at the real shift and requires
//  the output to settle to zero; it also checks that dropping to the minimum
//  (-18408, a -65376 step) clips at the rail instead of wrapping.
//  The clip comparison in audio_mix uses the full accumulator width as a
//  defensive measure: with the production raw range |hp| stays below 2^16, so
//  this step does not distinguish the wide comparison from a 17-bit slice.
//
//  tb_audio.v runs the same mixer at DC_SHIFT = 12 for speed, which cannot
//  expose the 36-bit overflow (46968 << 12 = 1.9e8 fits easily).
// ============================================================================
module tb_audio_dc;
    localparam SH     = 20;             // production value from zx_top
    localparam SETTLE = 8_000_000;      // ~7.6 time constants at SH = 20

    reg clk = 0;
    always #19.841 clk = ~clk;

    reg rst_n = 0;
    reg ear = 1'b0;
    reg [8:0] ay_a = 0, ay_b = 0, ay_c = 0;
    reg signed [15:0] covox = 16'sd0, saa = 16'sd0;

    wire signed [15:0] pcm, pcm_r;
    wire [15:0] aud_l, aud_r;
    wire aud_wr;

    audio_mix #(.DC_SHIFT(SH)) u (
        .clk    (clk),
        .rst_n  (rst_n),
        .ear    (ear),
        .ay_a   (ay_a),
        .ay_b   (ay_b),
        .ay_c   (ay_c),
        .pcm    (pcm),
        .pcm_r  (pcm_r),
        .aud_l  (aud_l),
        .aud_r  (aud_r),
        .aud_wr (aud_wr),
        .covox  (covox),
        .saa    (saa),
        .gs_l   (16'sd0),
        .gs_r   (16'sd0)
    );

    integer fail = 0;

    function integer mag;
        input signed [15:0] v;
        begin mag = v < 0 ? -v : v; end
    endfunction

    task chk;
        input cond;
        input [8*56-1:0] msg;
        begin
            if (!cond) begin
                $display("FAIL %0s (pcm=%0d)", msg, pcm);
                fail = fail + 1;
            end
        end
    endtask

    initial begin
        repeat (8) @(posedge clk);
        rst_n = 1'b1;
        repeat (4) @(posedge clk);

        // ---- sustained full-scale DC: raw = 46968 -------------------------
        ear = 1'b1; ay_a = 510; ay_b = 510; ay_c = 510;
        covox = 16'sd4096; saa = 16'sd16320;
        repeat (SETTLE) @(posedge clk);
        $display("full-scale: pcm = %0d (want 0)", pcm);
        chk(mag(pcm) < 64, "sustained +46968 settles to zero");

        // ---- step down to the minimum: must clip, not wrap ---------------
        ear = 1'b0; ay_a = 0; ay_b = 0; ay_c = 0;
        covox = -16'sd4096; saa = 16'sd0;
        @(posedge clk); @(posedge clk);
        $display("step down: pcm = %0d (want -32768)", pcm);
        chk(pcm === 16'sh8000, "step of -65376 clips at the negative rail");

        // ---- and the negative average settles too ------------------------
        repeat (SETTLE) @(posedge clk);
        $display("minimum: pcm = %0d (want 0)", pcm);
        chk(mag(pcm) < 64, "sustained -18408 settles to zero");

        if (fail) begin
            $display("AUDIO-DC FAIL (%0d)", fail);
            $fatal(1, "tb_audio_dc failed");
        end
        $display("AUDIO-DC PASS");
        $finish;
    end

    initial begin
        #2_000_000_000;                 // 2 s of sim time
        $display("AUDIO-DC: timeout");
        $fatal(1, "tb_audio_dc timeout");
    end

endmodule
