`timescale 1ns/1ps
// Unit test for kbd_probe with Z80-like bus timing.
//
// The merged column word is built exactly as zx_top does it (kbd_col_eff =
// pins & ~hid_col, hid_col selected by the driven half-row), so the probe's
// two outputs stay distinguishable: D is the merged word, P is the raw pin
// level.  A key injected through `hid` must show up in D while P stays 1F; a
// wiring fault would show up in P instead.
//
// Timing of one access (video-domain edges):
//   edge A      : tstate2 <= 1
//   edges A+1..A+TC : tstate2 high, last one (C) is the CPU latch edge
//   edge C+1    : probe samples (rd_end = io_rd & ts2_q & ~tstate2)
// keyboard.v registers the columns twice, so a change applied at edge C-2 is
// visible in kbd_dout exactly at C+1 -- i.e. it moves across the CPU latch
// edge and must be rejected.
//
//   A: partial scan reports only the addressed rows, no key.
//   B: full scan with "A" (row $FD, column 0) via the merge: D=1E, P=1F.
//   C: word moving on the latch edge is rejected; the next quiet read
//      reports the new word.
`default_nettype none

module tb_kbd_probe;
    localparam integer TCLK = 7;         // video clocks per Z80 T-state
    localparam integer TC   = 2 * TCLK;  // edges with tstate2 high

    reg vclk_en = 1'b1;
    reg vclk = 1'b0;  always #19.84 if (vclk_en) vclk = ~vclk;   // 25.2 MHz
    reg uclk = 1'b0;  always #41.67 uclk = ~uclk;                // 12 MHz

    reg rst_v   = 1'b1;
    reg rst_u_n = 1'b0;

    reg  [15:0] addr    = 16'hFFFF;
    reg         nIORQ   = 1'b1;
    reg         io_rd   = 1'b0;
    reg         ts2     = 1'b0;
    reg  [4:0]  raw_col = 5'b11111;      // pins: no key, external pull-ups
    reg  [39:0] hid     = 40'd0;         // HID mask, video domain

    wire [7:0] row_n;
    reg  [4:0] hid_col;
    wire [4:0] kcol;
    wire [4:0] kbd_dout;

    // same case table as zx_top.v
    always @* begin
        case (row_n)
            8'b1111_1110: hid_col = hid[ 4: 0];
            8'b1111_1101: hid_col = hid[ 9: 5];
            8'b1111_1011: hid_col = hid[14:10];
            8'b1111_0111: hid_col = hid[19:15];
            8'b1110_1111: hid_col = hid[24:20];
            8'b1101_1111: hid_col = hid[29:25];
            8'b1011_1111: hid_col = hid[34:30];
            8'b0111_1111: hid_col = hid[39:35];
            default:      hid_col = 5'b00000;   // no row driven
        endcase
    end

    assign kcol = raw_col & ~hid_col;

    keyboard u_kbd (
        .clk      (vclk),
        .addr     (addr),
        .nIORQ    (nIORQ),
        .col      (kcol),
        .jsel     (3'd0),
        .joy0     (6'd0),
        .joy1     (6'd0),
        .row_n    (row_n),
        .kbd_dout (kbd_dout)
    );

    wire        fe_ev;
    wire [7:0]  seen_rows, fd_key, fd_col;
    wire        fd_hit;
    wire [39:0] vid_mask;
    wire [4:0]  pins_low;

    kbd_probe #(.SNAP_DIV(100)) u_probe (
        .video_clk    (vclk),
        .rst_n_v      (~rst_v),
        .io_rd        (io_rd),
        .tstate2      (ts2),
        .addr         (addr),
        .kbd_dout     (kbd_dout),
        .col_n        (raw_col),
        .hid_mask_vid (hid),
        .usb_clk12    (uclk),
        .usb12_rst_n  (rst_u_n),
        .fe_ev        (fe_ev),
        .vid_mask     (vid_mask),
        .seen_rows    (seen_rows),
        .fd_key       (fd_key),
        .fd_col       (fd_col),
        .fd_hit       (fd_hit),
        .pins_low     (pins_low)
    );

    integer ev = 0;
    always @(posedge uclk) if (fe_ev) ev = ev + 1;

    // One IN A,(n) access to port $FE.  With chg=1 the caller's value `nval`
    // is applied to `hid` at edge C-2, i.e. two clocks before the probe
    // samples, so kbd_dout moves exactly across the CPU latch edge.
    task in_fe;
        input [7:0] b;
        input       chg;
        input [4:0] nval;
        input       chgcol;      // drive raw_col low at edge C-1
        integer i;
        begin
            @(posedge vclk);
            addr  <= {b, 8'hFE};
            nIORQ <= 1'b0;                                     // T1
            repeat (4) @(posedge vclk);
            io_rd <= 1'b1;
            repeat (4) @(posedge vclk);
            ts2   <= 1'b1;                                     // edge A
            for (i = 0; i < TC; i = i + 1) begin
                @(posedge vclk);
                if (chg && (i == TC - 3)) hid <= {35'd0, nval};     // edge C-2
                if (chgcol && (i == TC - 2)) raw_col <= 5'b11110;   // edge C-1
            end
            ts2   <= 1'b0;                                     // edge C
            @(posedge vclk);                                   // edge C+1: sample
            repeat (2) @(posedge vclk);
            io_rd <= 1'b0;                                     // T3
            repeat (4) @(posedge vclk);
            nIORQ <= 1'b1;
            addr  <= 16'hFFFF;
        end
    endtask

    integer j, n_acc, fail;
    integer low_seen;
    reg [7:0] rows [0:7];

    task chk;
        input cond;
        input [255:0] msg;
        begin
            if (!cond) begin
                $display("TEST FAIL: %0s", msg);
                fail = 1;
            end
        end
    endtask

    // warm reset of the 12 MHz side with a frozen video clock
    task drain_test;
        input integer pre;
        begin
            repeat (pre) @(posedge vclk);
            @(posedge uclk);
            vclk_en = 1'b0;                 // CLKDIV holds video_clk low
            repeat (4) @(posedge uclk);
            rst_u_n = 1'b0;
            repeat (4) @(posedge uclk);
            rst_u_n = 1'b1;
            repeat (40) @(posedge uclk);    // let the shift register fill
            $display("D(%0d): key=%02h hit=%b vid=%010h after warm reset",
                     pre, fd_key, fd_hit, vid_mask);
            chk(fd_key === 8'hFF, "D standing toggle captured (key)");
            chk(fd_hit === 1'b0,  "D standing toggle captured (hit)");
            chk(vid_mask === 40'h0, "D standing toggle captured (mask)");
            vclk_en = 1'b1;
            repeat (300) @(posedge vclk);
            $display("D(%0d): key=%02h hit=%b after resume", pre, fd_key, fd_hit);
            chk(fd_key === 8'h1F, "D fresh snapshot after resume (key)");
            chk(fd_hit === 1'b1,  "D fresh snapshot after resume (hit)");
        end
    endtask

    initial begin
        fail = 0;
        n_acc = 0;
        rows[0] = 8'hFE; rows[1] = 8'hFD; rows[2] = 8'hFB; rows[3] = 8'hF7;
        rows[4] = 8'hEF; rows[5] = 8'hDF; rows[6] = 8'hBF; rows[7] = 8'h7F;

        repeat (10) @(posedge vclk);
        rst_v = 1'b0;
        repeat (3) @(posedge uclk);
        rst_u_n = 1'b1;

        // ---------------- A: partial scan, no key
        in_fe(8'hFD, 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;
        in_fe(8'hFD, 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;
        // IN A,(#FE) with a non-matrix address in A: drives every row at once
        // but is not a scan step, so it must not light up a row bit
        in_fe(8'h00, 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;
        repeat (300) @(posedge vclk);
        $display("A: ev=%0d rows=%02h key=%02h col=%02h hit=%b vid=%010h",
                 ev, seen_rows, fd_key, fd_col, fd_hit, vid_mask);
        chk(ev === n_acc,        "A event count");
        chk(seen_rows === 8'h02, "A row mask");
        chk(fd_key === 8'h1F,    "A no key expected");
        chk(fd_col === 8'h1F,    "A pins should be high");
        chk(fd_hit === 1'b0,     "A hit flag must stay 0");
        chk(vid_mask === 40'h0,  "A mask snapshot");

        // ---------------- B: full scan, "A" held via the merge
        hid = 40'h0000000020;                       // row 1, column 0
        for (j = 0; j < 8; j = j + 1) begin
            in_fe(rows[j], 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;
        end
        repeat (300) @(posedge vclk);
        $display("B: ev=%0d rows=%02h key=%02h col=%02h hit=%b vid=%010h",
                 ev, seen_rows, fd_key, fd_col, fd_hit, vid_mask);
        chk(ev === n_acc,        "B event count");
        chk(seen_rows === 8'hFF, "B full row mask expected");
        chk(fd_key === 8'h1E,    "B merged word should show column 0");
        chk(fd_col === 8'h1F,    "B raw pins must stay high");
        chk(fd_hit === 1'b1,     "B hit flag");
        chk(vid_mask === 40'h20, "B mask snapshot");

        // ---------------- C: key released exactly on the CPU latch edge
        in_fe(8'hFD, 1'b1, 5'd0, 1'b0); n_acc = n_acc + 1;
        repeat (300) @(posedge vclk);
        $display("Ca: ev=%0d key=%02h col=%02h hit=%b (word moves on the latch edge)",
                 ev, fd_key, fd_col, fd_hit);
        chk(ev === n_acc,        "Ca event count");
        chk(fd_key === 8'h1E,    "Ca moving word was reported");
        chk(fd_col === 8'h1F,    "Ca raw pins stay high");
        chk(fd_hit === 1'b1,     "Ca hit flag is sticky");

        in_fe(8'hFD, 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;   // quiet read, key released
        repeat (300) @(posedge vclk);
        $display("Cb: ev=%0d key=%02h col=%02h hit=%b", ev, fd_key, fd_col, fd_hit);
        chk(ev === n_acc,        "Cb event count");
        chk(fd_key === 8'h1F,    "Cb released key must read 1F");
        chk(fd_hit === 1'b1,     "Cb hit flag is sticky");

        // ---------------- D: warm reset of the 12 MHz side while the video
        // clock stands still (CLKDIV holds video_clk low during reset).  The
        // standing toggle must be discarded (`drained`): a capture here would
        // resurrect the stale 1E/1 snapshot after the 12 MHz side was cleared.
        drain_test(1000);
        drain_test(1050);

        // ---------------- E: something else on the board drives the pins low.
        // Nothing is attached to this matrix, so Q must stay 0 in every phase
        // above; this phase proves the detector actually sees it.
        chk(pins_low === 5'd0, "E pins must be high before");
        raw_col = 5'b00000;
        for (j = 0; j < 12; j = j + 1) in_fe(8'hFD, 1'b0, 5'd0, 1'b0);
        low_seen = 0;
        for (j = 0; j < 200; j = j + 1) begin
            @(posedge vclk);
            if (pins_low === 5'h1F) low_seen = 1;
        end
        $display("E: pins_low=%b after the pins were held low", pins_low);
        chk(low_seen == 1'b1, "E pins low not reported");
        raw_col = 5'b11111;

        // ---------------- F: the pin changes one clock after the CPU latch.
        // kbd_dout still carries the old word at the sample edge, so D must be
        // the old word and P must be the pins that produced it -- a live pin
        // sample there would report 1E next to D=1F.
        in_fe(8'hFD, 1'b0, 5'd0, 1'b1); n_acc = n_acc + 1;
        repeat (150) @(posedge vclk);       // wait for the 4 ms snapshot
        $display("F: key=%02h col=%02h (both must be the pre-change 1F)",
                 fd_key, fd_col);
        chk(fd_key === 8'h1F, "F word must be pre-change");
        chk(fd_col === 8'h1F, "F pins must match word");

        in_fe(8'hFD, 1'b0, 5'd0, 1'b0); n_acc = n_acc + 1;  // settled read
        repeat (300) @(posedge vclk);
        $display("F2: key=%02h col=%02h (now the held column)", fd_key, fd_col);
        chk(fd_key === 8'h1E, "F2 held column must be reported");
        chk(fd_col === 8'h1E, "F2 pins must agree with the word");
        raw_col = 5'b11111;

        if (fail) $display("TEST FAILED");
        else      $display("TEST PASS");
        $finish;
    end
endmodule

`default_nettype wire
