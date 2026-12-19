`timescale 1ns/1ps
// Unit test for rtl/ay38910.v (port of the tang20k-speccy AY3-8910 core).
//
// Deterministic because the AY clock enable is generated here: one `ena` pulse
// every 4 clk, so an "AY clock" is 4 clk, a tone tick is 8 ena (32 clk), a
// noise tick is 16 ena (64 clk) and an envelope step is 2*EP tone ticks.
//
//  A. volume table: with both sources disabled (R7=3F) every channel's output
//     is the raw log table, so all 16 steps can be read off directly.
//  B. tone frequency: half period must be `period` tone ticks = 8*TP ena,
//     i.e. f = fAY/(16*TP) as in the datasheet; TP=0 gives the fastest rate.
//  C. noise: with noise only, the sampled LFSR must be periodic with
//     2^17-1 = 131071 steps (maximal length, taps 0 and 3).  A 64-bit window is
//     compared against itself one full period later, and checked to differ at
//     half the period.
//  D. envelope: shapes 8/12/10 are checked by their monotonic structure
//     (sawtooth down, sawtooth up, triangle), shapes 0/1 by reaching 0 and then
//     staying silent.  Levels are compared through the same log table.
`default_nettype none

module tb_ay;
    localparam integer DIV = 4;          // one ena every 4 clk

    reg clk = 1'b0;
    always #9.92 clk = ~clk;             // ~50.4 MHz sim clock: 2x faster than real

    reg rst_n = 1'b0;

    reg        ena = 1'b0;
    reg        addr_wr = 1'b0;
    reg        data_wr = 1'b0;
    reg  [7:0] din = 8'h00;
    wire [7:0] out_a, out_b, out_c;

    integer cyc = 0;
    always @(posedge clk) cyc <= cyc + 1;
    always @(posedge clk) ena <= ((cyc % DIV) == (DIV - 1));

    ay38910 u (
        .clk     (clk),
        .rst_n   (rst_n),
        .ena     (ena),
        .addr_wr (addr_wr),
        .data_wr (data_wr),
        .din     (din),
        .out_a   (out_a),
        .out_b   (out_b),
        .out_c   (out_c)
    );

    integer fail = 0;

    task chk;
        input cond;
        input [8*96-1:0] msg;
        begin
            if (!cond) begin
                $display("AY FAIL: %0s", msg);
                fail = fail + 1;
            end
        end
    endtask

    // ---------------------------------------------------- log volume table
    function [7:0] vt;
        input [3:0] v;
        begin
            case (v)
                4'hF: vt = 8'd255; 4'hE: vt = 8'd180; 4'hD: vt = 8'd127;
                4'hC: vt = 8'd90;  4'hB: vt = 8'd63;  4'hA: vt = 8'd45;
                4'h9: vt = 8'd31;  4'h8: vt = 8'd22;  4'h7: vt = 8'd15;
                4'h6: vt = 8'd11;  4'h5: vt = 8'd7;   4'h4: vt = 8'd5;
                4'h3: vt = 8'd3;   4'h2: vt = 8'd2;   4'h1: vt = 8'd1;
                default: vt = 8'd0;
            endcase
        end
    endfunction

    // --------------------------------------------------------- stimuli
    task wr;
        input [3:0] a;
        input [7:0] d;
        begin
            @(negedge clk); addr_wr = 1'b1; din = {4'h0, a};
            @(negedge clk); addr_wr = 1'b0;
            data_wr = 1'b1; din = d;
            @(negedge clk); data_wr = 1'b0;
        end
    endtask

    task nena;                       // wait n AY clocks
        input integer n;
        integer k;
        begin
            repeat (DIV * n) @(posedge clk);
        end
    endtask

    // ---------------------------------------------- B: tone half period (clk)
    // Two consecutive half periods are measured: the first one right after a
    // register write may be short (the counter is mid-count), but from then on
    // every half period is exactly 8*TP AY clocks, so both measured values must
    // agree with the datasheet rate.
    integer t_half, t_half2;
    task meas_half;
        integer guard;
        begin
            guard = 0;
            while (out_a != 8'h00 && guard < 200000) begin
                @(posedge clk); guard = guard + 1;
            end
            while (out_a == 8'h00 && guard < 200000) begin
                @(posedge clk); guard = guard + 1;
            end
            t_half = 0;
            @(posedge clk);              // leave the edge
            while (out_a != 8'h00 && t_half < 200000) begin
                @(posedge clk); t_half = t_half + 1;
            end
            t_half2 = 0;
            while (out_a == 8'h00 && t_half2 < 200000) begin
                @(posedge clk); t_half2 = t_half2 + 1;
            end
        end
    endtask

    // ------------------------------------------------------------ D: envelope
    // Level changes are captured, not every tick, so duplicated endpoints of a
    // triangle (the chip holds the level one extra step there) do not show up.
    // Alignment to the restart uses u.reset_req/reset_ack -- a hierarchical
    // reference, kept only for synchronising the capture window.
    reg [7:0] lvl [0:255];
    integer   nlvl;
    integer   i, n, dir, lv, nv, exp_lv, guard, k;
    integer   d_step0, d_step1;
    reg [7:0] lprev;

    task env_capture;
        input integer ticks;
        begin
            guard = 0;
            while (u.reset_req === u.reset_ack && guard < 3 * 16 * DIV) begin
                @(posedge clk); guard = guard + 1;
            end
            while (u.reset_req !== u.reset_ack && guard < 3 * 16 * DIV) begin
                @(posedge clk); guard = guard + 1;
            end
            nena(1);                       // out_a now carries the restart level
            lprev = out_a;
            nlvl  = 0;
            for (k = 0; k < ticks * 16 * DIV; k = k + 1) begin
                @(posedge clk);
                if (ena && out_a !== lprev) begin
                    if (nlvl < 256) lvl[nlvl] = out_a;
                    nlvl = nlvl + 1;
                    lprev = out_a;
                end
            end
        end
    endtask

    // Distance in clk between two consecutive envelope level changes, measured
    // after the restart edge, so the first (partial) interval is skipped.
    task env_step_measure;
        output integer d;
        integer g;
        reg [7:0] p;
        begin
            g = 0;
            while (u.reset_req === u.reset_ack && g < 4 * 16 * DIV) begin
                @(posedge clk); g = g + 1;
            end
            while (u.reset_req !== u.reset_ack && g < 4 * 16 * DIV) begin
                @(posedge clk); g = g + 1;
            end
            p = out_a;
            while (out_a === p) @(posedge clk);   // restart level
            p = out_a;
            d = 0;
            while (out_a === p) begin @(posedge clk); d = d + 1; end
        end
    endtask

    // expected level index of a table value (returns -1 if not in the table)
    function integer vindex;
        input [7:0] v;
        integer j;
        begin
            vindex = -1;
            for (j = 0; j < 16; j = j + 1)
                if (vt(j[3:0]) == v) vindex = j;
        end
    endfunction

    reg [63:0] win, first_win;
    integer    tick;
    integer    nx;
    integer    bit, g;
    integer    noise_gap_min, noise_gap_max, noise_gap_ok;
    reg [7:0]  prev_samp;
    reg        noise_done;

    initial begin
        win = 64'd0; first_win = 64'd0; tick = 0; noise_done = 0;
        nx = 0; bit = 0; prev_samp = 8'h00;

        repeat (8) @(posedge clk);
        rst_n = 1'b1;
        nena(20);

        // ================================================== A: volume table
        wr(4'd7, 8'h3F);                    // both sources disabled on all ch
        for (i = 0; i < 16; i = i + 1) begin
            wr(4'd8, i[7:0]);
            nena(3);
            if (out_a !== vt(i[3:0])) begin
                $display("A: vol=%0d got %02h want %02h", i, out_a, vt(i[3:0]));
                fail = fail + 1;
            end
        end
        wr(4'd9, 8'h0F);  nena(3);
        chk(out_b === 8'd255, "A channel B volume 15");
        wr(4'd10, 8'h0F); nena(3);
        chk(out_c === 8'd255, "A channel C volume 15");
        wr(4'd10, 8'h00); nena(3);
        chk(out_c === 8'd0,  "A channel C volume 0");
        wr(4'd8, 8'h0F);

        // ================================================== B: tone frequency
        wr(4'd7, 8'h38);                    // tone only: bits3..5 disable noise
        wr(4'd0, 8'd249);  wr(4'd1, 8'd0);  // TP=249 -> 439.6 Hz at 1.75125 MHz
        nena(4);
        meas_half;
        $display("B: TP=249 half period = %0d/%0d clk (want %0d)",
                 t_half, t_half2, 8 * 249 * DIV);
        chk(t_half  >= 8 * 249 * DIV - 1 && t_half  <= 8 * 249 * DIV + 1,
            "B TP=249 high time");
        chk(t_half2 >= 8 * 249 * DIV - 1 && t_half2 <= 8 * 249 * DIV + 1,
            "B TP=249 low time");

        wr(4'd0, 8'd0); wr(4'd1, 8'd0);     // TP=0 -> half period 1 tone tick
        nena(4);
        meas_half;
        $display("B: TP=0 half period = %0d/%0d clk (want %0d)",
                 t_half, t_half2, 8 * DIV);
        chk(t_half  >= 8 * DIV - 1 && t_half  <= 8 * DIV + 1,
            "B TP=0 high time");
        chk(t_half2 >= 8 * DIV - 1 && t_half2 <= 8 * DIV + 1,
            "B TP=0 low time");

        // ================================================== C: noise LFSR period
        wr(4'd7, 8'h07);                    // tone off, noise on (R7 bit=1 off)
        wr(4'd6, 8'd1);                     // NP=1 -> one shift per 16 AY clocks
        nena(4);

        // Rate: output changes must be multiples of 16 AY clocks apart and the
        // shortest run (two different noise bits in a row) must be exactly 16
        // AY clocks.  An /8 cadence would make the shortest run 8 AY clocks.
        noise_gap_min = 1 << 24;
        noise_gap_max = 0;
        noise_gap_ok  = 1;
        prev_samp = out_a;
        while (out_a === prev_samp) @(posedge clk);   // skip partial interval
        for (k = 0; k < 64; k = k + 1) begin
            prev_samp = out_a;
            g = 0;
            while (out_a === prev_samp) begin @(posedge clk); g = g + 1; end
            if ((g % (16 * DIV)) != 0) noise_gap_ok = 0;
            if (g < noise_gap_min) noise_gap_min = g;
            if (g > noise_gap_max) noise_gap_max = g;
        end
        $display("C: noise gap %0d..%0d clk (want multiples of %0d, min %0d)",
                 noise_gap_min, noise_gap_max, 16 * DIV, 16 * DIV);
        chk(noise_gap_ok == 1, "C noise changes are a multiple of 16 AY clocks");
        chk(noise_gap_min == 16 * DIV, "C fastest noise step is 16 AY clocks");

        // Period: sample once per 16 AY clocks (one LFSR bit per sample) and
        // compare a 64-bit window with itself one full period later.
        tick = 0;
        bit  = 0;
        while (tick < 131071 + 64) begin
            nena(16);                       // one LFSR bit
            tick = tick + 1;
            if (out_a !== 8'h00 && out_a !== 8'hFF) nx = nx + 1;
            win = {out_a[7], win[63:1]};    // out_a is 0 or 255 here
            bit = bit + 1;
            if (bit == 64)                      first_win = win;
            if (bit == 64 + 65535) begin
                chk(win !== first_win, "C LFSR repeats at half the period");
            end
            if (bit == 64 + 131071) begin
                chk(win === first_win, "C LFSR period is not 131071");
                noise_done = 1;
            end
        end
        chk(noise_done == 1, "C noise loop did not finish");
        chk(nx == 0, "C noise output is always 0 or 255 (no X, no intermediate level)");

        // ================================================== D: envelope shapes
        wr(4'd7, 8'h3F);                    // gate open: out = envelope level
        wr(4'd8, 8'h1F);                    // channel A follows the envelope
        wr(4'd11, 8'd1); wr(4'd12, 8'd0);   // envelope period 1 -> 16 ena/step

        // --- 8: sawtooth down, wraps every 16 steps
        wr(4'd13, 8'h08);
        env_capture(40);
        $display("D8: %0d levels, first level %0d", nlvl, vindex(lvl[0]));
        chk(nlvl >= 30, "D8 sawtooth keeps stepping");
        for (i = 0; i + 1 < 30; i = i + 1) begin
            lv = vindex(lvl[i]);
            nv = vindex(lvl[i+1]);
            exp_lv = (lv + 15) % 16;
            if (nv != exp_lv) begin
                $display("D8: step %0d: level %0d -> %0d (want %0d)", i, lv, nv, exp_lv);
                fail = fail + 1;
            end
        end

        // --- 12: sawtooth up
        wr(4'd13, 8'h0C);
        env_capture(40);
        $display("D12: %0d levels, first level %0d", nlvl, vindex(lvl[0]));
        chk(nlvl >= 30, "D12 sawtooth keeps stepping");
        for (i = 0; i + 1 < 30; i = i + 1) begin
            lv = vindex(lvl[i]);
            nv = vindex(lvl[i+1]);
            exp_lv = (lv + 1) % 16;
            if (nv != exp_lv) begin
                $display("D12: step %0d: level %0d -> %0d (want %0d)", i, lv, nv, exp_lv);
                fail = fail + 1;
            end
        end

        // --- 10: triangle (15 down to 0, then up to 15, then down again)
        wr(4'd13, 8'h0A);
        env_capture(40);
        $display("D10: %0d levels, first level %0d", nlvl, vindex(lvl[0]));
        chk(nlvl >= 30, "D10 triangle keeps stepping");
        chk(vindex(lvl[0]) == 14, "D10 first captured step is level 14");
        dir = 0;                                  // 0 = going down
        for (i = 0; i + 1 < 40 && i + 1 < nlvl; i = i + 1) begin
            lv = vindex(lvl[i]);
            nv = vindex(lvl[i+1]);
            if (dir == 0) begin
                if (lv == 0) begin dir = 1; exp_lv = 1;  end
                else               exp_lv = lv - 1;
            end else begin
                if (lv == 15) begin dir = 0; exp_lv = 14; end
                else                exp_lv = lv + 1;
            end
            if (nv != exp_lv) begin
                $display("D10: step %0d: level %0d -> %0d (want %0d)", i, lv, nv, exp_lv);
                fail = fail + 1;
            end
        end

        // --- 0 and 1: ramp down, then silence forever (no continuation)
        for (n = 0; n < 2; n = n + 1) begin
            wr(4'd13, (n == 0) ? 8'h00 : 8'h01);
            env_capture(40);
            $display("D%0d: %0d levels, first level %0d, last %0d",
                     n, nlvl, vindex(lvl[0]), vindex(lvl[nlvl-1]));
            chk(vindex(lvl[0]) == 14, "D0/D1 first captured step is level 14");
            chk(nlvl == 15, "D0/D1 stops after one ramp");
            chk(vindex(lvl[nlvl-1]) == 0, "D0/D1 ends at level 0");
            // and stays silent for another 32 envelope steps
            guard = 1;
            for (i = 0; i < 32 * 16 * DIV; i = i + 1) begin
                @(posedge clk);
                if (ena && out_a !== 8'h00) guard = 0;
            end
            chk(guard == 1, "D0/D1 stays silent");
        end

        // --- 9: same decay as 8 but with Hold set, so it must stop at 0
        // instead of wrapping back to 15 (this is the only observable effect of
        // the hold bit: 8 vs 9 differ in nothing else).
        wr(4'd13, 8'h09);
        env_capture(40);
        $display("D9: %0d levels, first %0d, last %0d",
                 nlvl, vindex(lvl[0]), vindex(lvl[nlvl-1]));
        chk(vindex(lvl[0]) == 14, "D9 first captured step is level 14");
        chk(nlvl == 15, "D9 holds after one ramp");
        chk(vindex(lvl[nlvl-1]) == 0, "D9 ends at level 0");
        guard = 1;
        for (i = 0; i < 32 * 16 * DIV; i = i + 1) begin
            @(posedge clk);
            if (ena && out_a !== 8'h00) guard = 0;
        end
        chk(guard == 1, "D9 stays at level 0 while held");

        // ================================================== E: EP=0 is faster
        // The chip makes envelope period 0 take half the time of period 1
        // (MAME ay8910.cpp note); tone and noise treat 0 like 1 instead.
        wr(4'd11, 8'd0); wr(4'd12, 8'd0);   // EP=0
        wr(4'd13, 8'h08);                   // restart with EP=0
        env_step_measure(d_step0);
        wr(4'd11, 8'd1); wr(4'd12, 8'd0);   // EP=1
        wr(4'd13, 8'h08);                   // restart with EP=1
        env_step_measure(d_step1);
        $display("E: envelope step EP=0 %0d clk, EP=1 %0d clk (want %0d / %0d)",
                 d_step0, d_step1, 8 * DIV, 16 * DIV);
        chk(d_step0 >= 8 * DIV - 2 && d_step0 <= 8 * DIV + 2,
            "E EP=0 step is 8 AY clocks");
        chk(d_step1 >= 16 * DIV - 2 && d_step1 <= 16 * DIV + 2,
            "E EP=1 step is 16 AY clocks");
        chk(d_step0 < d_step1, "E EP=0 runs faster than EP=1");

        // ========================================== F: period written mid-step
        // If R11/R12 shrink the period below the current counter value, an
        // equality test would never fire again and the amplitude would freeze
        // until the 17-bit counter wraps.  The next step must arrive within
        // one new period.
        begin : ep_shrink
            reg [7:0] pl;
            integer   g2, d2;
            wr(4'd8,  8'h1F);                    // channel A follows the envelope
            wr(4'd11, 8'd20); wr(4'd12, 8'd0);   // EP=20 -> 40-tick modulus
            wr(4'd13, 8'h08);                    // restart
            g2 = 0;
            while (u.env_cnt < 17'd8 && g2 < 4 * 40 * DIV) begin
                @(posedge clk); g2 = g2 + 1;
            end
            $display("F: env_cnt before shrink = %0d", u.env_cnt);
            chk(u.env_cnt >= 17'd8, "F counter reached the shrink window");
            wr(4'd11, 8'd1);                     // EP=1 while env_cnt >= 8
            pl = out_a;
            d2 = 0;
            while (out_a === pl && d2 < 8 * 16 * DIV) begin
                @(posedge clk); d2 = d2 + 1;
            end
            $display("F: step after shrink = %0d clk, level %0d -> %0d",
                     d2, pl, out_a);
            chk(out_a !== pl, "F envelope steps after the period shrinks");
            chk(d2 <= 3 * 8 * DIV, "F step is not delayed to the counter wrap");
        end

        if (fail) begin
            $display("AY FAILED (%0d)", fail);
            $fatal(1, "tb_ay failed");
        end
        $display("AY PASS");
        $finish;
    end
endmodule

`default_nettype wire
