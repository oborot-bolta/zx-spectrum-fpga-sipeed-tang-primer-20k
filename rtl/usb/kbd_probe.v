`default_nettype none
//============================================================================
// kbd_probe.v -- bring-up probe for the ZX keyboard path.
//
// It answers three questions at once, all from the video domain at the bus
// cycle the ROM reads port $FE:
//   * H (seen_rows): which of the eight half-rows the CPU has addressed since
//     reset.  H=FF means the ROM really walks the whole matrix (KEY-SCAN), so
//     the CPU is in the key-scan loop; a partial mask means it reads only some
//     rows and the fault is elsewhere.
//   * D (fd_key) / P (fd_col): the matrix word and the RAW column pins on the
//     last quiet read of row $FD (the "A S D F G" row).  D is what the CPU
//     gets (merge included), P is what the pins alone say, so a merge problem
//     and a wiring problem look different.  P is the pin level two clocks
//     earlier, i.e. exactly the one that produced D (keyboard.v registers the
//     columns twice), so the pair always describes the same instant.
//   * X (fd_hit): row $FD once returned a key.
//   * Q (pins_low): which column pins were ever seen LOW while the CPU drives
//     a half-row.  With nothing attached to the matrix the pull-ups must keep
//     them all high, so Q!=0 means something else on the board drives those
//     pins.  The ROM then reads keys nobody pressed (KEY-SCAN keeps two and
//     drops the scan at the third, Spectrum48.asm:764), which breaks input.
//
// Sampling is one event per access at the end of the CPU data phase
// (`io_rd & ts2_q & ~tstate2`).  tv80n_sync latches DI one video_clk earlier
// (tv80n_sync.v:126) from the same kbd_dout register, so let L be the edge
// where the CPU latches: the CPU keeps the word written at L-1, this probe
// reads the one written at L.  Comparing kbd_dout with its delayed copy at L+1
// compares exactly those two writes, so equality proves both sides latched the
// same word; a difference means the word moved across the CPU's latch edge:
// D/P/X are then not updated (the values would not belong to a CPU read), but
// R and the event counter still record that the CPU addressed the row.
//
// Everything leaves through ONE 4 ms snapshot with its own toggle, so no
// multi-bit value crosses the clock domains unguarded.  The 12 MHz side
// discards the first toggle transition after its own reset (`drained`): while
// it was in reset the toggle may have stopped at either level (CLKDIV holds
// video_clk low while rst_n is low, clkgen.v:70), and the shift register
// filling with a standing level must not look like a fresh snapshot.
//============================================================================

module kbd_probe #(
    parameter integer SNAP_DIV = 100800      // 4 ms at 25.2 MHz
) (
    // ---- video domain ----
    input  wire        video_clk,
    input  wire        rst_n_v,         // video-domain reset, active low
    input  wire        io_rd,           // M1-gated I/O read strobe
    input  wire        tstate2,         // CPU data phase (T2)
    input  wire [15:0] addr,
    input  wire [4:0]  kbd_dout,        // registered merged matrix word
    input  wire [4:0]  col_n,           // raw column pins, 0 = pressed
    input  wire [39:0] hid_mask_vid,    // cdc_mask destination
    // ---- 12 MHz domain ----
    input  wire        usb_clk12,
    input  wire        usb12_rst_n,     // active low, same reset as ser_log
    output wire        fe_ev,           // one-cycle pulse per $FE access
    output wire [39:0] vid_mask,        // snapshot of hid_mask_vid
    output wire [7:0]  seen_rows,       // which half-rows were scanned
    output wire [7:0]  fd_key,          // last word read on row $FD
    output wire [7:0]  fd_col,          // raw column pins on that read
    output wire        fd_hit,          // row $FD once showed a key
    output wire [4:0]  pins_low          // column pins low while a row is driven
);

    // --------------------------------------------------------- video domain
    reg        ts2_q     = 1'b0;
    reg        pfe_tog   = 1'b0;
    reg  [4:0] kd_q      = 5'h1F;        // kbd_dout one clock earlier
    reg  [4:0] col_d1    = 5'h1F;        // col_n delayed by one clock
    reg  [4:0] col_d2    = 5'h1F;        // ... and by two: the pins that made
                                         // kbd_dout (keyboard.v registers twice)

    reg  [7:0] rows_v    = 8'h00;        // sticky map of scanned half-rows
    reg  [7:0] fdkey_v   = 8'hFF;
    reg  [7:0] fdcol_v   = 8'h1F;
    reg  [4:0] plow_v    = 5'h00;        // pins seen low while a row is driven
    reg        fdany_v   = 1'b0;

    reg [17:0] snap_div = 18'd0;
    reg [39:0] snap_v   = 40'd0;
    reg [29:0] snap_p   = 30'd0;
    reg        snap_tog = 1'b0;

    // end of the CPU data phase: DI was latched one clock earlier
    wire rd_end = io_rd & ts2_q & ~tstate2;

    // the CPU is driving at least one half-row right now (keyboard.v: fe_sel
    // makes row_n = addr[15:8], so every zero bit of the high byte is a driven
    // row; A=$00 drives all eight at once -- still valid for pin detection)
    wire row_driven = io_rd & (addr[7:0] == 8'hFE) & (addr[15:8] != 8'hFF);

    // same word on both sides of the CPU's latch edge (see the header)
    wire kbd_quiet = (kbd_dout == kd_q);

    // half-row index: $FE -> 0, $FD -> 1, $FB -> 2, ... $7F -> 7
    reg [2:0] ridx;
    reg       rval;
    always @* begin
        ridx = 3'd0;
        rval = 1'b1;
        case (addr[15:8])
            8'hFE:   ridx = 3'd0;
            8'hFD:   ridx = 3'd1;
            8'hFB:   ridx = 3'd2;
            8'hF7:   ridx = 3'd3;
            8'hEF:   ridx = 3'd4;
            8'hDF:   ridx = 3'd5;
            8'hBF:   ridx = 3'd6;
            8'h7F:   ridx = 3'd7;
            default: rval = 1'b0;    // IN A,($FE) puts A on A15..A8
        endcase
    end

    always @(posedge video_clk) begin
        if (!rst_n_v) begin
            ts2_q     <= 1'b0;
            pfe_tog   <= 1'b0;
            kd_q      <= 5'h1F;
            col_d1    <= 5'h1F;
            col_d2    <= 5'h1F;
            rows_v    <= 8'h00;
            fdkey_v   <= 8'hFF;
            fdcol_v   <= 8'h1F;
            plow_v    <= 5'h00;
            fdany_v   <= 1'b0;
            snap_div  <= 18'd0;
            snap_v    <= 40'd0;
            // neutral payload: same as the 12 MHz side's reset values, so the
            // post-reset transition cannot look like a read of 00 on row $FD
            snap_p    <= {1'b0, 8'h00, 8'hFF, 8'h1F, 5'h00};
            snap_tog  <= 1'b0;
        end else begin
            ts2_q <= tstate2;
            kd_q  <= kbd_dout;
            col_d1 <= col_n;
            col_d2 <= col_d1;

            // any column pin low while the CPU drives a half-row: pressed on
            // a real matrix, but with nothing attached the pull-ups must keep
            // it high -- a 1 here means something else drives those pins
            if (row_driven) plow_v <= plow_v | ~col_n;

            if (rd_end && (addr[7:0] == 8'hFE)) begin
                pfe_tog <= ~pfe_tog;
                if (rval) rows_v[ridx] <= 1'b1;
                if (kbd_quiet && (addr[15:8] == 8'hFD)) begin
                    fdkey_v <= {3'b000, kbd_dout};
                    fdcol_v <= {3'b000, col_d2};   // pins that made this word
                    if (kbd_dout != 5'b11111) fdany_v <= 1'b1;
                end
            end

            if (snap_div == SNAP_DIV - 1) begin
                snap_div <= 18'd0;
                snap_v   <= hid_mask_vid;
                // include the bits of this very cycle, or a low seen only on
                // the snapshot edge would fall between two windows
                snap_p   <= {fdany_v, rows_v, fdkey_v, fdcol_v,
                             row_driven ? (plow_v | ~col_n) : plow_v};
                snap_tog <= ~snap_tog;
                plow_v   <= 5'h00;       // report, then start a new window
            end else begin
                snap_div <= snap_div + 18'd1;
            end
        end
    end

    // --------------------------------------------------------- 12 MHz side
    reg [2:0] pfe_s  = 3'b000;
    reg [2:0] snap_s = 3'b000;

    reg [39:0] vid_q   = 40'd0;
    reg  [7:0] rows_q  = 8'h00;
    reg  [7:0] fdkey_q = 8'hFF;
    reg  [7:0] fdcol_q = 8'h1F;
    reg  [4:0] plow_q  = 5'h00;
    reg        fdany_q = 1'b0;
    reg        drained = 1'b0;           // first toggle after reset is ignored

    always @(posedge usb_clk12 or negedge usb12_rst_n) begin
        if (!usb12_rst_n) begin
            pfe_s   <= 3'b000;
            snap_s  <= 3'b000;
            vid_q   <= 40'd0;
            rows_q  <= 8'h00;
            fdkey_q <= 8'hFF;
            fdcol_q <= 8'h1F;
            plow_q  <= 5'h00;
            fdany_q <= 1'b0;
            drained <= 1'b0;
        end else begin
            pfe_s  <= {pfe_s[1:0],  pfe_tog};
            snap_s <= {snap_s[1:0], snap_tog};

            // snapshot data is written on the same video edge as its toggle,
            // i.e. at least two 12 MHz clocks before this capture
            if (snap_s[2] ^ snap_s[1]) begin
                if (!drained) begin
                    drained <= 1'b1;     // standing level from before reset
                end else begin
                    vid_q   <= snap_v;
                    fdany_q <= snap_p[29];
                    rows_q  <= snap_p[28:21];
                    fdkey_q <= snap_p[20:13];
                    fdcol_q <= snap_p[12:5];
                    plow_q  <= snap_p[4:0];
                end
            end
        end
    end

    assign fe_ev     = pfe_s[2] ^ pfe_s[1];
    assign vid_mask  = vid_q;
    assign seen_rows = rows_q;
    assign fd_key    = fdkey_q;
    assign fd_col    = fdcol_q;
    assign fd_hit    = fdany_q;
    assign pins_low  = plow_q;

endmodule

`default_nettype wire
