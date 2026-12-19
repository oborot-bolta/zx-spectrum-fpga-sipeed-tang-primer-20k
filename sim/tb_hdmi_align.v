// ============================================================================
//  tb_hdmi_align.v -- pixel alignment of the TMDS framing in hdmi_tx
// ----------------------------------------------------------------------------
//  hdmi_tx is fed exactly like zx_top feeds it: the renderer registers rgb,
//  den, hsync and vsync one clock after the h/v counters, so the encoder's
//  video_data is two registers behind h.  The test therefore checks, for every
//  pixel of the synthetic stream:
//
//    A. mode(n) matches the period of the *video_data* pixel it is sent with
//       (active 0..639, preamble 644..651 / 790..797, guard 652/653 and
//       782/783, island 654..781, video guard 798/799, row 524 excluded);
//    B. video_data carries the pixel of that same column;
//    C. the packet byte index inside the island starts at 0 on the first
//       island pixel (654) and ends at 31 on the last one (781), so the
//       receiver sees the header first -- a one-pixel skew here rotates the
//       whole packet and every island fails its ECC;
//    D. D3 (island lane 0 bit 3) is 0 on the first island pixel and 1 after,
//       per HDMI 1.4a 5.2.3.4.
//
//  Exit code: 0 on PASS, 1 on any failure.
// ============================================================================
`timescale 1ns / 1ps

module tb_hdmi_align;

    integer errors = 0;

    task chk;
        input [8*72-1:0] what;
        input [31:0]     got;
        input [31:0]     exp;
        begin
            if (got !== exp) begin
                $display("ALIGN FAIL %0s: got %0d, expected %0d", what, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    // ---------------------------------------------------------------- clocks
    reg clk = 1'b0;
    always #19.84 clk = ~clk;              // 25.2 MHz
    reg clk_x5 = 1'b0;
    always #3.968 clk_x5 = ~clk_x5;        // 126 MHz (only feeds OSER10)

    reg rst_n = 1'b0;

    // ------------------------------------------- renderer replica (zx_top)
    reg  [9:0] h = 10'd0, v = 10'd0;
    reg  [15:0] rgb = 16'h0000;
    reg         den = 1'b0, hsync = 1'b1, vsync = 1'b1;

    wire        den_c   = (v < 10'd480) & (h < 10'd640);
    wire        hsync_c = ~((h >= 10'd656) & (h <= 10'd751));
    wire        vsync_c = ~((v >= 10'd490) & (v <= 10'd491));
    // Distinct RGB565 pattern: every field carries a piece of h.
    wire [15:0] rgb_c    = {h[9:5], h[4:0], v[5:0], v[5:1]};

    always @(posedge clk) begin
        if (!rst_n) begin
            h <= 10'd0; v <= 10'd0;
        end else if (h == 10'd799) begin
            h <= 10'd0;
            v <= (v == 10'd524) ? 10'd0 : v + 10'd1;
        end else begin
            h <= h + 10'd1;
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            rgb <= 16'h0000; den <= 1'b0; hsync <= 1'b1; vsync <= 1'b1;
        end else begin
            rgb <= rgb_c; den <= den_c; hsync <= hsync_c; vsync <= vsync_c;
        end
    end

    // ------------------------------------------------------------------ DUT
    wire [2:0] tmds_p, tmds_n;
    wire       tmds_clk_p, tmds_clk_n;

    hdmi_tx u_tx (
        .clk        (clk),
        .clk_x5     (clk_x5),
        .rst_n      (rst_n),
        .h          (h),
        .v          (v),
        .den        (den),
        .hsync      (hsync),
        .vsync      (vsync),
        .rgb        (rgb),
        .aud_l      (16'd0),
        .aud_r      (16'd0),
        .aud_wr     (1'b0),
        .tmds_p     (tmds_p),
        .tmds_n     (tmds_n),
        .tmds_clk_p (tmds_clk_p),
        .tmds_clk_n (tmds_clk_n)
    );

    // ------------------------------------------------- shadow of the stream
    // The encoder input at clock n describes the pixel at column (h-2) of the
    // h/v counters (rgb is registered once by the renderer, once by hdmi_tx).
    wire [9:0]  shc = (h == 10'd0) ? 10'd799 : (h - 10'd1);
    wire [31:0] pp = (v * 32'd800 + h) + (32'd525 * 32'd800 - 32'd2);
    wire [9:0]  scol = pp % 32'd800;
    wire [9:0]  srow = (pp / 32'd800) % 32'd525;

    wire vg = (scol >= 10'd798) && ((srow == 10'd524) || (srow < 10'd479));
    wire vp = (scol >= 10'd790) && (scol < 10'd798) &&
              ((srow == 10'd524) || (srow < 10'd479));

    reg [2:0] exp_mode;
    always @(*) begin
        if (scol >= 10'd652 && scol <= 10'd653)      exp_mode = 3'd4;
        else if (scol >= 10'd782 && scol <= 10'd783) exp_mode = 3'd4;
        else if (scol >= 10'd654 && scol <= 10'd781) exp_mode = 3'd3;
        else if (vg)                                 exp_mode = 3'd2;
        else if (scol < 10'd640 && srow < 10'd480)   exp_mode = 3'd1;
        else                                         exp_mode = 3'd0;
    end

    // Expected expanded RGB for the pixel at (scol, srow) -- same formula the
    // renderer replica above uses, evaluated for the stream column.
    wire [15:0] exp_rgb  = {scol[9:5], scol[4:0], srow[5:0], srow[5:1]};
    wire [7:0]  exp_r8   = {exp_rgb[15:11], exp_rgb[15:13]};
    wire [7:0]  exp_g8   = {exp_rgb[10:5],  exp_rgb[10:9]};
    wire [7:0]  exp_b8   = {exp_rgb[4:0],   exp_rgb[4:2]};

    // Island byte index must be 0 at column 654 and 31 at 781: pkt_data is
    // registered inside hdmi_tx, so compare against the previous cycle.
    reg [4:0] pkt_cnt_d = 5'd0;

    integer checked = 0;

    // Row 524 is only reachable through the wrap: its column 799 is presented
    // while the counters already read h==1, v==0.  Skip the checks only until
    // the first complete frame has gone by, so that pixel is covered too.
    reg frame_seen = 1'b0;
    always @(posedge clk) begin
        if (!rst_n)            frame_seen <= 1'b0;
        else if (v == 10'd524) frame_seen <= 1'b1;
    end

    always @(posedge clk) begin
        pkt_cnt_d <= u_tx.pkt_cnt;
        #1;
        if (rst_n && (v >= 10'd3 || frame_seen) &&
                ((srow <= 10'd6) || (srow >= 10'd478 && srow <= 10'd482) ||
                 (srow >= 10'd523))) begin
            checked = checked + 1;
            if (u_tx.mode !== exp_mode) begin
                $display("ALIGN mode @h=%0d v=%0d scol=%0d srow=%0d: got %0d, exp %0d",
                         h, v, scol, srow, u_tx.mode, exp_mode);
                errors = errors + 1;
            end
            if (u_tx.mode == 3'd1) begin
                chk("B video_data", u_tx.video_data[7:0],   exp_b8);
                chk("B video_data", u_tx.video_data[15:8],  exp_g8);
                chk("B video_data", u_tx.video_data[23:16], exp_r8);
            end
            if (u_tx.mode == 3'd3) begin
                chk("C pkt_cnt", pkt_cnt_d, (scol - 10'd654) & 5'd31);
                chk("D D3 first island pixel", u_tx.island_data[3],
                    (scol == 10'd654) ? 1'b0 : 1'b1);
            end
            // Preamble needs the control-symbol preamble bit on lane 1
            // (control_data[2]) and the data-island preamble on lane 2
            // (control_data[4]) while the video preamble runs.
            if (vp) begin
                chk("E video preamble bit", u_tx.control_data[2], 1'b1);
                chk("E data preamble lane 2", u_tx.control_data[4], 1'b0);
            end
            if (scol >= 10'd644 && scol < 10'd652) begin
                chk("E island preamble bit", u_tx.control_data[2], 1'b1);
                chk("E island preamble lane 2", u_tx.control_data[4], 1'b1);
            end
        end
    end

    // Exactly four packet-slot pulses per line, each one pixel before byte 0
    // of a slot (653/685/717/749); a picker pulse anywhere else would steal
    // samples during active video and break the ACR/ASP cadence.
    integer   slot_cnt = 0;
    reg [9:0] prev_row = 10'h3FF;

    always @(posedge clk) begin
        if (rst_n) begin
            if (srow != prev_row) begin
                // Row 524 is only entered through the wrap (partial at the
                // start of the run), so it is not counted here.
                if (prev_row != 10'h3FF && prev_row != 10'd524 &&
                    ((prev_row <= 10'd6) ||
                     (prev_row >= 10'd478 && prev_row <= 10'd482)))
                    chk("slot pulses per row", slot_cnt, 4);
                slot_cnt = 0;
                prev_row = srow;
            end
            if (u_tx.slot) begin
                slot_cnt = slot_cnt + 1;
                if (!((shc == 10'd653) || (shc == 10'd685) ||
                      (shc == 10'd717) || (shc == 10'd749))) begin
                    $display("ALIGN slot at column %0d (row %0d)", shc, srow);
                    errors = errors + 1;
                end
            end
        end
    end

    initial begin
        $dumpfile("tb_hdmi_align.vcd");
        $dumpvars(0, tb_hdmi_align);
        repeat (8) @(posedge clk);
        rst_n = 1'b1;
        // 3 full lines warm-up, then rows 1..5 and 478..481 and 523..525.
        wait (v == 10'd4);
        wait (v == 10'd6);
        wait (v == 10'd480);
        wait (v == 10'd482);
        wait (v == 10'd524);
        wait (v == 10'd0);
        wait (v == 10'd2);
        if (errors == 0) $display("ALIGN PASS (%0d pixels)", checked);
        else             $display("ALIGN FAILED (%0d errors)", errors);
        $finish;
    end

    initial begin
        #60_000_000;
        $display("ALIGN FAIL: timeout");
        $finish;
    end

endmodule
