`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_saa1099.v -- SAA1099 model: tone period, per-side amplitude, noise,
// envelope shapes, sound enable and generator reset.
//
// The chip is clocked by a 25.2 MHz clk_sys with an 8 MHz `ce` (Bresenham
// 20/63), the same way it is fed in zx_top.v.  Everything is measured on the
// 8-bit unsigned outputs, i.e. exactly what the audio mixer will see.
//============================================================================
module tb_saa1099;

    reg clk = 1'b0;
    always #19.841 clk = ~clk;              // 25.2 MHz

    reg rst_n = 1'b0;
    reg cs_n = 1'b1, a0 = 1'b0, wr_n = 1'b1;
    reg [7:0] din = 8'h00;
    wire [7:0] out_l, out_r;

    // ---- 8 MHz enable -----------------------------------------------------
    // Stopped during reset, like zx_top (the Bresenham counter is held), so
    // the first CE after release is really the first one and an output
    // register without a reset stays X when sampled right after release.
    reg  [6:0] acc = 7'd0;
    reg        ce = 1'b0;
    wire [6:0] acc_n = acc + 7'd20;
    always @(posedge clk) begin
        if (!rst_n) begin
            acc <= 7'd0;
            ce  <= 1'b0;
        end else if (acc_n >= 7'd63) begin
            acc <= acc_n - 7'd63;
            ce  <= 1'b1;
        end else begin
            acc <= acc_n;
            ce  <= 1'b0;
        end
    end

    saa1099 u (
        .clk_sys (clk),
        .ce      (ce),
        .rst_n   (rst_n),
        .cs_n    (cs_n),
        .a0      (a0),
        .wr_n    (wr_n),
        .din     (din),
        .out_l   (out_l),
        .out_r   (out_r)
    );

    integer fails = 0;
    integer t0, t1, period, peak, peak_hi;

    task wr;
        input [7:0] idx;
        input [7:0] val;
        begin
            @(negedge clk);
            cs_n = 1'b0; a0 = 1'b1; wr_n = 1'b0; din = idx;
            @(posedge clk);
            @(negedge clk);
            cs_n = 1'b1; wr_n = 1'b1;
            @(posedge clk);
            @(negedge clk);
            cs_n = 1'b0; a0 = 1'b0; wr_n = 1'b0; din = val;
            @(posedge clk);
            @(negedge clk);
            cs_n = 1'b1; wr_n = 1'b1;
            @(posedge clk);
        end
    endtask

    // Wait for `n` rising edges of out_l and return the average period in ns
    // plus the peak value seen on the way.
    task measure;
        input  integer n;
        output integer per;
        output integer pk;
        integer i, ta, tb, guard;
        reg seen;
        begin
            i = 0; seen = 1'b0; pk = 0; ta = 0; tb = 0; guard = 0;
            // Bounded: a broken decode or tone generator must FAIL the test,
            // not hang the whole suite.
            while (i < n && guard < 5000000) begin
                @(posedge clk);
                guard = guard + 1;
                if (out_l > pk[7:0]) pk = out_l;
                if ((out_l != 8'd0) && !seen) begin
                    seen = 1'b1;
                    if (i == 0) ta = $time; else tb = $time;
                    i = i + 1;
                end else if (out_l == 8'd0) begin
                    seen = 1'b0;
                end
            end
            if (i < n) begin
                $display("FAIL measure: %0d of %0d edges within %0d clocks",
                         i, n, guard);
                fails = fails + 1;
                per = 0;
            end else begin
                per = (tb - ta) / (n - 1);
            end
        end
    endtask

    task expect_i;
        input integer got;
        input integer want;
        input integer tol;          // allowed absolute error
        input [8*40-1:0] what;
        begin
            // (^got) === 1'bx catches an X input: integer conversion leaves X,
            // and a plain `got < want` comparison would silently be false.
            if (((^got) === 1'bx) || got < want - tol || got > want + tol) begin
                $display("FAIL %0s: got %0d, want %0d +-%0d", what, got, want, tol);
                fails = fails + 1;
            end
        end
    endtask

    integer n, edges;
    reg [7:0] prev;
    reg xsee;                               // any X on out_l in a window
    // Noise sequence capture: one sample per 256 CE (rate 0), then compare
    // against the 17-bit LFSR built from seed 0.
    reg        cap_en = 1'b0;
    integer    sidx;
    reg        ob [0:95];
    reg        refbits [0:131167];
    reg [16:0] rref;
    integer    ii, off, i, mism, best, bestoff;
    integer    ce_win, expected;
    reg [15:0] cecnt;

    always @(posedge clk) begin
        if (!rst_n) begin
            cecnt <= 16'd0;
            sidx  <= 0;
        end else if (ce) begin
            cecnt <= cecnt + 16'd1;
            if ((cecnt[7:0] == 8'd255) && cap_en && (sidx < 96)) begin
                ob[sidx] <= (out_l != 8'd0);
                sidx <= sidx + 1;
            end
        end
    end

    initial begin
        // ---- reset: everything silent ------------------------------------
        // The first edge after release comes before the first CE (the enable
        // counter is held while rst_n is low), so a model whose output
        // register has no reset is caught here as X - the zx_top case.
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        if (out_l !== 8'd0 || out_r !== 8'd0) begin
            $display("FAIL outputs not zero before the first CE after reset");
            fails = fails + 1;
        end
        repeat (4) @(posedge clk);
        if (out_l !== 8'd0 || out_r !== 8'd0) begin
            $display("FAIL outputs not zero after reset");
            fails = fails + 1;
        end

        // ---- channel 0 tone on the left only ------------------------------
        wr(8'h00, 8'h0F);                   // amplitude: left 15, right 0
        wr(8'h08, 8'hFF);                   // tone 255
        wr(8'h10, 8'h07);                   // octave 7 for channel 0
        wr(8'h14, 8'h01);                   // tone enable, channel 0
        wr(8'h1C, 8'h01);                   // sound enable

        measure(9, period, peak);
        // 8e6 / ((511-255) * 4) = 7812.5 Hz -> 128 us
        expect_i(period, 128000, 4000, "tone period (ns)");
        expect_i(peak,   42,     1,    "left amplitude");
        if (out_r !== 8'd0) begin
            $display("FAIL right channel not silent: %0d", out_r);
            fails = fails + 1;
        end

        // ---- swap sides ---------------------------------------------------
        wr(8'h00, 8'hF0);                   // amplitude: left 0, right 15
        repeat (2000) @(posedge clk);
        if (out_l !== 8'd0) begin
            $display("FAIL left channel not silent after swap: %0d", out_l);
            fails = fails + 1;
        end
        peak = 0;
        repeat (3000) @(posedge clk);       // ~one period
        for (n = 0; n < 3000; n = n + 1) begin
            @(posedge clk);
            if (out_r > peak[7:0]) peak = out_r;
        end
        expect_i(peak, 42, 1, "right amplitude");

        // ---- noise instead of tone ----------------------------------------
        wr(8'h00, 8'h0F);
        wr(8'h14, 8'h00);                   // tone off
        wr(8'h15, 8'h01);                   // noise on, channel 0
        wr(8'h16, 8'h00);                   // noise rate 8 MHz / 256
        prev = out_l;
        edges = 0;
        for (n = 0; n < 60000; n = n + 1) begin
            @(posedge clk);
            if (out_l != prev) edges = edges + 1;
            prev = out_l;
        end
        if (edges < 20) begin
            $display("FAIL noise does not toggle (edges=%0d)", edges);
            fails = fails + 1;
        end
        if (out_l > 8'd42) begin
            $display("FAIL noise amplitude too big: %0d", out_l);
            fails = fails + 1;
        end

        // ---- noise sequence == 17-bit LFSR (polynomial and rate) ------------
        // At rate 0 the generator shifts every 256 CE, so sampling out_l once
        // per 256 CE yields consecutive LFSR bits (a fixed output latency only
        // shifts the phase).  The expected sequence is stored over 131168
        // states from seed 0 (it covers the 114681-state cycle of this
        // recurrence, its repeat, and a 96-bit window across the wrap) and
        // searched for any offset, so the result does not depend on the phase
        // the free-running generator happens to have.  A changed polynomial
        // (lfsr[0]^lfsr[3]) cannot match at any offset.
        cap_en = 1'b1;
        sidx = 0;
        n = 0;
        while ((sidx < 96) && (n < 6000000)) begin
            @(posedge clk);
            n = n + 1;
        end
        cap_en = 1'b0;
        if (sidx < 96) begin
            $display("FAIL noise capture stalled at %0d samples", sidx);
            fails = fails + 1;
        end

        rref = 17'd0;
        for (ii = 0; ii < 131168; ii = ii + 1) begin
            refbits[ii] = rref[0];
            rref = {rref[0] ^ rref[2] ^ ~(|rref), rref[16:1]};
        end
        best = 99;
        bestoff = -1;
        for (off = 0; off <= 131072 - 96; off = off + 1) begin
            mism = 0;
            for (i = 0; i < 96; i = i + 1)
                if (ob[i] !== refbits[off + i]) mism = mism + 1;
            if (mism < best) begin
                best = mism;
                bestoff = off;
            end
        end
        if (best != 0) begin
            $display("FAIL noise LFSR mismatch: best %0d mismatches at offset %0d",
                     best, bestoff);
            fails = fails + 1;
        end

        // ---- noise rate: absolute edge density ----------------------------
        // The sequence search cannot see a 2x rate error: decimating an
        // m-sequence by 2 (or 4, 8, ...) is another shift of the same
        // sequence in GF(2).  At rate 0 the chip shifts every 256 CE, so the
        // output toggles on average once per 512 CE.  Count real edges over
        // 4M clocks (about 1.3M CE) and require the expected density; a
        // 128<< period doubles it.
        edges = 0;
        prev  = out_l;
        ce_win = 0;
        xsee = 1'b0;
        for (n = 0; n < 4000000; n = n + 1) begin
            @(posedge clk);
            if (ce) ce_win = ce_win + 1;
            if ((^out_l) === 1'bx) xsee = 1'b1;
            if (out_l != prev) begin
                edges = edges + 1;
                prev  = out_l;
            end
        end
        if (xsee) begin
            $display("FAIL noise output produced X during the rate window");
            fails = fails + 1;
        end
        expected = ce_win / 512;
        if (edges < (expected * 85) / 100 || edges > (expected * 115) / 100) begin
            $display("FAIL noise rate: %0d edges, want ~%0d (CE %0d)",
                     edges, expected, ce_win);
            fails = fails + 1;
        end

        // ---- envelope generator on channel 2, shape "maximum" -------------
        wr(8'h15, 8'h00);                   // noise off
        wr(8'h00, 8'h00);                   // channel 0 silent (keeps the
                                            // expected level unambiguous)
        wr(8'h02, 8'hFF);                   // channel 2 amplitude, both sides 15
        wr(8'h09, 8'hFF);                   // channel 1 tone 255: envelope clock
        wr(8'h10, 8'h70);                   // octave 7 for channel 1 only
        wr(8'h1C, 8'h03);                   // reset generators: reload 64 us tone
        wr(8'h1C, 8'h01);
        wr(8'h18, 8'h82);                   // envelope 0: enable, shape 1 (max)
        wr(8'h18, 8'h82);                   // second data write latches the shape
        repeat (60000) @(posedge clk);      // 16 envelope clocks, ~2.4 ms
        expect_i(out_l, 37, 1, "envelope max level");
        expect_i(out_r, 37, 1, "envelope max level (right)");

        // invert right side: bit 0 of the envelope register
        wr(8'h18, 8'h83);
        wr(8'h18, 8'h83);
        repeat (60000) @(posedge clk);
        expect_i(out_l, 37, 1, "envelope max, left");
        expect_i(out_r, 0,  1, "envelope inverted right");

        // ---- envelope off: only tone/noise keep a channel audible ----------
        wr(8'h18, 8'h00);
        wr(8'h0A, 8'hFF);                   // channel 2 tone 255
        wr(8'h11, 8'h07);                   // octave 7 for channel 2
        wr(8'h14, 8'h04);                   // channel 2 tone on
        wr(8'h1C, 8'h03);                   // reset: reload the tone counter
        wr(8'h1C, 8'h01);
        peak = 0;
        for (n = 0; n < 4000; n = n + 1) begin
            @(posedge clk);
            if (out_l > peak[7:0]) peak = out_l;
        end
        expect_i(peak, 42, 1, "amplitude after envelope off");
        peak = 0;
        for (n = 0; n < 4000; n = n + 1) begin
            @(posedge clk);
            if (out_r > peak[7:0]) peak = out_r;
        end
        expect_i(peak, 42, 1, "right amplitude after envelope off");

        // ---- the envelope belongs to channel 2 only -----------------------
        // Enabling $18 must not touch channel 0 (the MiSTer model ties the
        // envelope to amp2; wiring it into all three mutes channels 0/1).
        wr(8'h18, 8'h00);                   // envelope off
        wr(8'h02, 8'h00);                   // channel 2 silent
        wr(8'h00, 8'hFF);                   // channel 0, both sides, level 15
        wr(8'h08, 8'hFF);                   // channel 0 tone
        wr(8'h10, 8'h07);                   // octave 7 for channel 0
        wr(8'h14, 8'h01);                   // tone on, channel 0
        wr(8'h1C, 8'h03);                   // reset generators
        wr(8'h1C, 8'h01);
        peak = 0;
        for (n = 0; n < 4000; n = n + 1) begin
            @(posedge clk);
            if (out_l > peak[7:0]) peak = out_l;
        end
        expect_i(peak, 42, 1, "channel 0 tone before envelope");
        wr(8'h18, 8'h82);                   // envelope on, shape 1
        wr(8'h18, 8'h82);
        repeat (60000) @(posedge clk);
        peak = 0;
        for (n = 0; n < 4000; n = n + 1) begin
            @(posedge clk);
            if (out_l > peak[7:0]) peak = out_l;
        end
        expect_i(peak, 42, 1, "channel 0 level after envelope write");

        // ---- shape 6 attacks and then holds at the maximum ----------------
        wr(8'h18, 8'h00);                   // envelope off
        wr(8'h00, 8'h00);                   // channel 0 silent
        wr(8'h02, 8'hFF);                   // channel 2, both sides, level 15
        wr(8'h09, 8'hFF);                   // channel 1 tone: envelope clock
        wr(8'h10, 8'h70);                   // octave 7 for channel 1 (clock)
        wr(8'h1C, 8'h03);                   // reset generators
        wr(8'h1C, 8'h01);
        wr(8'h18, 8'h8C);                   // enable, shape 6 (attack, hold)
        wr(8'h18, 8'h8C);
        repeat (160000) @(posedge clk);     // attack done, counter holds at 15
        peak = 8'hFF;
        peak_hi = 0;
        xsee = 1'b0;
        for (n = 0; n < 20000; n = n + 1) begin
            @(posedge clk);
            if ((^out_l) === 1'bx) xsee = 1'b1;
            if (out_l < peak[7:0]) peak = out_l;
            if (out_l > peak_hi[7:0]) peak_hi = out_l;
        end
        if (xsee) begin
            $display("FAIL shape 6 produced X");
            fails = fails + 1;
        end
        expect_i(peak, 37, 1, "shape 6 holds at maximum");
        expect_i(peak_hi, 37, 1, "shape 6 has no overshoot");

        // ---- shape 4 is a triangle: attack then decay ----------------------
        wr(8'h18, 8'h00);                   // reload with the envelope off
        wr(8'h18, 8'h88);                   // enable, shape 4 (attack + decay)
        wr(8'h18, 8'h88);
        peak = 8'hFF;
        peak_hi = 0;
        xsee = 1'b0;
        for (n = 0; n < 240000; n = n + 1) begin   // ~9.5 ms: attack + decay
            @(posedge clk);
            if ((^out_l) === 1'bx) xsee = 1'b1;
            if (out_l > peak_hi[7:0]) peak_hi = out_l;
            if (out_l < peak[7:0])    peak = out_l;
        end
        expect_i(peak_hi, 37, 1, "shape 4 reaches the maximum");
        if (xsee) begin
            $display("FAIL shape 4 produced X");
            fails = fails + 1;
        end
        // After the decays the level holds at zero: the tail must be flat, so
        // the earlier "minimum 0" at the start of the attack cannot hide it.
        repeat (400000) @(posedge clk);
        peak = 8'hFF;
        peak_hi = 0;
        xsee = 1'b0;
        for (n = 0; n < 20000; n = n + 1) begin
            @(posedge clk);
            if ((^out_l) === 1'bx) xsee = 1'b1;
            if (out_l > peak_hi[7:0]) peak_hi = out_l;
            if (out_l < peak[7:0])    peak = out_l;
        end
        expect_i(peak_hi, 0, 1, "shape 4 holds zero after the decay");
        if (xsee) begin
            $display("FAIL shape 4 tail produced X");
            fails = fails + 1;
        end

        // ---- sound enable off, then generator reset -----------------------
        wr(8'h1C, 8'h00);
        repeat (8) @(posedge clk);
        if (out_l !== 8'd0 || out_r !== 8'd0) begin
            $display("FAIL sound disable leaves output %0d/%0d", out_l, out_r);
            fails = fails + 1;
        end

        wr(8'h1C, 8'h03);                   // enable + reset all generators
        repeat (8) @(posedge clk);
        if (out_l !== 8'd0 || out_r !== 8'd0) begin
            $display("FAIL generator reset leaves output %0d/%0d", out_l, out_r);
            fails = fails + 1;
        end

        if (fails == 0) $display("SAA1099 PASS");
        else            $display("SAA1099 FAIL (%0d)", fails);
        $finish;
    end

endmodule
