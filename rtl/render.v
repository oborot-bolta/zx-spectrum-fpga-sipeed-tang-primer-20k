// ============================================================================
//  render.v -- video renderer: 640x480@60, ZX picture 2x + real border
// ----------------------------------------------------------------------------
//  Free-running: own h/v counters at video_clk (25.2 MHz), 1 px/clk, never
//  stalled -- ULA writes BSRAM through port A/B while the renderer reads the
//  *other* half of the double-buffered line store (tearing accepted).
//
//  Timing (CEA 640x480@60, 800x525 total):
//    h: 0..799   active 0..639,  HSync 656..751  (active LOW)
//    v: 0..524   active 0..479,  VSync 490..491  (active LOW)
//
//  Picture geometry (classic ZX look, integer 2x, no distortion):
//    256x192 screen -> 512x384 at x=64..575, y=48..431
//    border         -> 64 px left/right, 48 px top/bottom, colour = ULA border
//    (the previous 2.5x full-screen stretch had no visible border at all)
//
//  Screen row mapping:  y = (v - 48) >> 1   for v in 48..431, else clamped
//    Each ZX pixel row is shown for exactly 2 video lines, so the line store
//    is fetched once per *screen* row, not once per video line, and held until
//    the next row.
//
//  Fetch offsets (== ULA off_b byte-for-byte, see ARCHITECTURE.md):
//    r     = y[7:3]  (0..23)                  y_row = y[2:0]
//    off_bits = {y[7:6], y[2:0], y[5:3], cell}   = 2048*(y>>6)+256*(y&7)
//                                                 + 32*((y>>3)&7) + cell
//    off_attr = {3'b110, r, cell}                = 6144 + 32*r + cell
//    cell = fidx[4:0]  (0..31 for chars, 0..31 for attrs)
//
//  Fetch is gated by ~tstate2 & ~ula_window because the BSRAM read port is
//  shared with the CPU and the ULA.  A full 64-byte row fits easily inside one
//  of the ~690-clk ULA-free windows (~2 lines per row = 1600 clks), so the
//  buffer for row y+1 is normally ready well before y advances.  The display
//  buffer only swaps at a line boundary once the next row is fully fetched
//  (ready/swap handshake).
//
//  Pixel path: 16 display px per cell, sub 0..15, bit_idx = sub>>1
//    bits  = bits_buf[{sel,cell}]  (already the bitmap row for this line --
//            off_bits is the classic Spectrum screen address, so no font ROM
//            lookup is needed; the bitmap byte is the 8-pixel glyph row)
//    bit   = bits[7-bit_idx]
//    pix   = bit ^ (attr[7] & flash[4])     (the XOR is off in ULAplus mode)
//    attr  = {flash, bright, paper[2:0], ink[2:0]}   (bit6 = bright)
//    fg    = bright ? BRIGHT[ink]   : NORMAL[ink]
//    bg    = bright ? BRIGHT[paper] : NORMAL[paper]
//    fg/bg = ULAplus CLUT[idx] when the palette is enabled
//    out   = in_picture ? (pix ? fg : bg) : border_rgb   (registered, 1 clk)
//
//  den/hsync/vsync are registered together with rgb so the whole stream is
//  aligned at the module output (DVI_TX consumes them directly).
// ============================================================================

module render (
    input  wire        clk,          // video_clk (25.2 MHz)
    input  wire        rst_n,

    // ---- CPU / ULA status (shared BSRAM read-port arbitration) ----
    input  wire        tstate2,      // CPU data phase (level, ~7 clks)
    input  wire        ula_window,   // ULA port-B fetch window

    // ---- zx_mem port B ----
    output wire        render_fetch,
    output wire [12:0] render_addr,
    input  wire [7:0]  render_q,     // zx_mem tap: valid 1 clk after fetch

    // ---- ULA status ----
    input  wire [4:0]  flash,
    input  wire [3:0]  border,       // {bright, color}

    // ---- ULAplus v1.1 palette (ports decoded in zx_top) ----
    input  wire        ulp_wr,       // $FF3B write, palette group
    input  wire [5:0]  ulp_addr,     // $BF3B sub-group
    input  wire [7:0]  ulp_data,
    input  wire        ulp_mode_wr,  // $FF3B write, mode group
    input  wire        ulp_mode,     // data[0]

    // $FF3B read-back for the CPU (entry selected by $BF3B / mode byte)
    output wire [7:0]  ulp_rd_q,
    output wire        ulp_en_out,

    // ---- video out ----
    output reg  [9:0]  h,
    output reg  [9:0]  v,
    output wire        den,
    output wire        hsync,        // active LOW (656..751)
    output wire        vsync,        // active LOW (490..491)
    output wire [15:0] rgb           // {R5,G6,B5}
);

    // ---------------------------------------------------------- line counters
    wire       h_last   = (h == 10'd799);
    wire [9:0] v_next   = (v == 10'd524) ? 10'd0 : (v + 10'd1);

    // picture window: 256x192 at 2x, centred
    localparam [9:0] X0 = 10'd64;    //   (640 - 512)/2
    localparam [9:0] X1 = 10'd576;
    localparam [9:0] Y0 = 10'd48;    //   (480 - 384)/2
    localparam [9:0] Y1 = 10'd432;

    always @(posedge clk) begin
        if (!rst_n)                h <= 10'd0;
        else if (h_last)           h <= 10'd0;
        else                       h <= h + 10'd1;
    end

    always @(posedge clk) begin
        if (!rst_n)                v <= 10'd0;
        else if (h_last)           v <= v_next;
    end

    // y = (v-48)>>1 for the picture rows; clamped during the border so the
    // prefetch/swap state machine never asks for an out-of-range row.
    wire       in_win_n = (v_next >= Y0) && (v_next < Y1);
    wire [7:0] y_next   = in_win_n ? ((v_next - Y0) >> 1)
                                   : ((v_next < Y0) ? 8'd0 : 8'd191);

    // ------------------------------------------------- double-buffered store
    // flattened {sel, cell} indexing: Gowin TD does not infer 2-D arrays well.
    reg [7:0] bits_buf [0:63];
    reg [7:0] attr_buf [0:63];
    reg       sel      = 1'b0;              // buffer currently displayed

    // ------------------------------------------------------- fetch sequencer
    // disp_y  : screen row held in bits_buf[sel]
    // fy      : screen row currently being fetched into bits_buf[~sel]
    // nxt_y   : row that finished, waiting for the display to reach it
    reg [7:0] disp_y    = 8'hFF;     // invalid at reset -> first row always swaps
    reg [7:0] fy        = 8'd0;
    reg [7:0] nxt_y     = 8'd0;
    reg       nxt_ready = 1'b0;
    reg       fetching  = 1'b1;
    reg [6:0] fidx      = 7'd0;

    wire [4:0]  fcell    = fidx[4:0];               // 0..31
    wire        use_attr = fidx[5];                 // fidx 32..63 -> attrs
    wire        fetch_en = fetching & (fidx < 7'd64);
    wire        fetch_step = fetch_en & ~tstate2 & ~ula_window;

    wire [12:0] off_bits = {fy[7:6], fy[2:0], fy[5:3], fcell};
    wire [12:0] off_attr = {3'b110, fy[7:3],      fcell};

    assign render_fetch = fetch_step;
    assign render_addr  = use_attr ? off_attr : off_bits;

    always @(posedge clk) begin
        if (!rst_n) begin
            fidx      <= 7'd0;
            fetching  <= 1'b1;
            nxt_ready <= 1'b0;
            nxt_y     <= 8'd0;
            sel       <= 1'b0;
            disp_y    <= 8'hFF;
            fy        <= 8'd0;
        end else if (h_last && nxt_ready && (y_next != disp_y)) begin
            // swap at a line boundary once the next row is fully fetched.
            sel       <= ~sel;
            disp_y    <= nxt_y;
            nxt_ready <= 1'b0;
            fy        <= (nxt_y == 8'd191) ? 8'd0 : (nxt_y + 8'd1);
            fidx      <= 7'd0;
            fetching  <= 1'b1;
        end else if (fetch_step) begin
            fidx <= fidx + 7'd1;
            if (fidx == 7'd63) begin
                fetching  <= 1'b0;
                nxt_ready <= 1'b1;
                nxt_y     <= fy;
            end
        end
    end

    // write pipeline: render_q is valid 1 clk after the step.  Latch the
    // target buffer at step time so a swap can never misroute a late write.
    reg       d1_wr   = 1'b0;
    reg       d1_attr = 1'b0;
    reg       d1_sel  = 1'b1;
    reg [4:0] d1_idx  = 5'd0;

    always @(posedge clk) begin
        if (!rst_n) begin
            d1_wr   <= 1'b0;
            d1_attr <= 1'b0;
            d1_sel  <= 1'b1;
            d1_idx  <= 5'd0;
        end else begin
            d1_wr   <= fetch_step;
            d1_attr <= use_attr;
            d1_sel  <= ~sel;
            d1_idx  <= fcell;
        end
    end

    always @(posedge clk) begin
        if (d1_wr) begin
            if (d1_attr) attr_buf[{d1_sel, d1_idx}] <= render_q;
            else         bits_buf[{d1_sel, d1_idx}] <= render_q;
        end
    end

    // ---------------------------------------------------------- pixel position
    // 16 display px per cell (2x), 2 px per ZX pixel: bit_idx = sub>>1.
    wire [9:0] hx      = h - X0;            // valid only when in_win
    wire [4:0] pcell   = hx[8:4];           // 0..31
    wire [3:0] psub    = hx[3:0];           // 0..15
    wire [2:0] bit_idx = psub[3:1];         // 0..7, two px per ZX pixel

    wire in_win = (h >= X0) && (h < X1) && (v >= Y0) && (v < Y1);

    // ------------------------------------------------------------ pixel decode
    // bits_buf holds the fetched bitmap row for the displayed line (off_bits is
    // the classic Spectrum screen address for pixel row y), so the byte IS the
    // 8-pixel glyph row -- no font ROM lookup in the ULA path.
    wire [7:0] bits_p = bits_buf[{sel, pcell}];         // bitmap row (1 = ink)
    wire [7:0] attr_p = attr_buf[{sel, pcell}];

    wire [3:0] bit_sel = 4'd7 - {1'b0, bit_idx};        // MSB-first

    // ULAplus mode bit (1 = palette active), driven by u_ulp below.
    wire       ulp_en;

    // FLASH: in 64-colour mode attribute bit 7 selects the FLASH CLUT and the
    // hardware does not flash at all -- "FLASH doesn't work in the 64-colour
    // mode. You get extra colours instead." (ULAplus FAQ), and the spec index
    // takes FLASH straight from the attribute.  So the classic ink/paper
    // inversion is only applied while the palette is off.
    wire       flash_bit = flash[4] & ~ulp_en;
    wire       pix = bits_p[bit_sel] ^ (attr_p[7] & flash_bit);

    // ZX attribute: bit7 flash, bit6 bright, bits5-3 paper, bits2-0 ink
    wire [15:0] fg_cl = attr_p[6] ? BRIGHT(attr_p[2:0]) : NORMAL(attr_p[2:0]);
    wire [15:0] bg_cl = attr_p[6] ? BRIGHT(attr_p[5:3]) : NORMAL(attr_p[5:3]);

    // ------------------------------------------------------------ ULAplus
    // Four CLUTs of 16 entries selected by {FLASH,BRIGHT}; bit 3 of the entry
    // is 0 for ink and 1 for paper.  The bitmap bit used above still selects
    // ink or paper, but with the palette on it is not XORed with FLASH: bit 7
    // of the attribute is part of the index instead.  Outside the picture the
    // border uses the PAPER entry of CLUT 0 (index $08-$0F): the spec says
    // "the BORDER colour is the same as the PAPER colour in the first CLUT",
    // i.e. BRIGHT and FLASH are not involved, so D6 of $FE does not brighten
    // it here. Select the index before reading the palette so synthesis can
    // drop the second display mux. CPU read-back remains independent.
    wire [5:0] ulp_ink   = {attr_p[7], attr_p[6], 1'b0, attr_p[2:0]};
    wire [5:0] ulp_paper = {attr_p[7], attr_p[6], 1'b1, attr_p[5:3]};
    wire [5:0] ulp_bord  = {1'b0, 1'b0, 1'b1, border[2:0]};

    wire [5:0] ulp_idx = in_win ? (pix ? ulp_ink : ulp_paper) : ulp_bord;
    wire [15:0] ulp_rgb;

    ula_plus u_ulp (
        .clk       (clk),
        .rst_n     (rst_n),
        .wr        (ulp_wr),
        .addr      (ulp_addr),
        .data      (ulp_data),
        .mode_wr   (ulp_mode_wr),
        .mode_data (ulp_mode),
        .idx_a     (ulp_idx),
        .idx_b     (6'd0),
        .rgb_a     (ulp_rgb),
        .rgb_b     (),
        .rd_idx    (ulp_addr),
        .rd_data   (ulp_rd_q),
        .enabled   (ulp_en)
    );

    assign ulp_en_out = ulp_en;

    // ------------------------------------------------------------------- syncs
    wire den_c   = (v < 10'd480) & (h < 10'd640);
    wire hsync_c = ~((h >= 10'd656) & (h <= 10'd751));
    wire vsync_c = ~((v >= 10'd490) & (v <= 10'd491));

    // registered video stream (all aligned, 1 clk)
    reg [15:0] rgb_r   = 16'h0000;
    reg        den_r   = 1'b0;
    reg        hsync_r = 1'b1;
    reg        vsync_r = 1'b1;

    wire [15:0] border_rgb = border[3] ? BRIGHT(border[2:0]) : NORMAL(border[2:0]);
    wire [15:0] classic_rgb = (den_c && in_win) ? (pix ? fg_cl : bg_cl) : border_rgb;

    always @(posedge clk) begin
        if (!rst_n) begin
            rgb_r   <= 16'h0000;
            den_r   <= 1'b0;
            hsync_r <= 1'b1;
            vsync_r <= 1'b1;
        end else begin
            rgb_r   <= ulp_en ? ulp_rgb : classic_rgb;
            den_r   <= den_c;
            hsync_r <= hsync_c;
            vsync_r <= vsync_c;
        end
    end

    assign den   = den_r;
    assign hsync = hsync_r;
    assign vsync = vsync_r;
    assign rgb   = rgb_r;

    // --------------------------------------------------------------- palettes
    // RGB565 {R5,G6,B5}; classic ZX levels (normal 0.8, bright 1.0)
    function [15:0] NORMAL;
        input [2:0] i;
        begin
            case (i)
                3'd0: NORMAL = 16'h0000;   // black
                3'd1: NORMAL = 16'h0019;   // blue
                3'd2: NORMAL = 16'hC800;   // red
                3'd3: NORMAL = 16'hC819;   // magenta
                3'd4: NORMAL = 16'h0660;   // green
                3'd5: NORMAL = 16'h0679;   // cyan
                3'd6: NORMAL = 16'hCE60;   // yellow
                3'd7: NORMAL = 16'hCE79;   // white
            endcase
        end
    endfunction

    function [15:0] BRIGHT;
        input [2:0] i;
        begin
            case (i)
                3'd0: BRIGHT = 16'h0000;
                3'd1: BRIGHT = 16'h001F;
                3'd2: BRIGHT = 16'hF800;
                3'd3: BRIGHT = 16'hF81F;
                3'd4: BRIGHT = 16'h07E0;
                3'd5: BRIGHT = 16'h07FF;
                3'd6: BRIGHT = 16'hFFE0;
                3'd7: BRIGHT = 16'hFFFF;
            endcase
        end
    endfunction

endmodule
