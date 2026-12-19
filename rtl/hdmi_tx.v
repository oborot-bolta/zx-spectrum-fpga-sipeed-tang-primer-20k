// ============================================================================
//  hdmi_tx.v -- HDMI 1.4a transmitter (640x480p60 + 48 kHz stereo L-PCM)
// ----------------------------------------------------------------------------
//  Verilog-2005 port of the top level of hdl-util/hdmi (Sameer Puri, MIT
//  licence), reduced to the single video mode this machine generates.  The
//  encrypted Gowin `DVI_TX_Top` can only carry video, so this module replaces
//  it and adds the data islands that carry audio.
//
//  Timing follows the renderer: 800x525 pixels, active 0..639 / 0..479,
//  hsync low in 656..751, vsync low in 490..491.  Data islands sit in the
//  horizontal blanking of *every* line (640+14 .. 640+14+4*32), four 32-pixel
//  packets per line, which leaves plenty of bandwidth for 48 kHz audio.
//
//  Everything runs in the 25.2 MHz pixel clock; the serializer is a Gowin
//  OSER10 fed by the 126 MHz serial clock (5x), and the pairs go out through
//  TLVDS_OBUF.
// ============================================================================
`default_nettype none

module hdmi_tx (
    input  wire        clk,        // 25.2 MHz pixel clock
    input  wire        clk_x5,     // 126 MHz serial clock
    input  wire        rst_n,      // synchronous, active low
    input  wire [9:0]  h,          // 0..799
    input  wire [9:0]  v,          // 0..524
    input  wire        den,        // active picture
    input  wire        hsync,      // active low, 656..751
    input  wire        vsync,      // active low, 490..491
    input  wire [15:0] rgb,        // {R5,G6,B5}
    input  wire [15:0] aud_l,      // 48 kHz samples from audio_mix
    input  wire [15:0] aud_r,
    input  wire        aud_wr,
    output wire [2:0]  tmds_p,
    output wire [2:0]  tmds_n,
    output wire        tmds_clk_p,
    output wire        tmds_clk_n
);

    localparam [9:0] SW = 10'd640;     // screen width
    localparam [9:0] SH = 10'd480;     // screen height

    // ------------------------------------------------ period flags (pixel h)
    // The renderer registers rgb/den/hsync/vsync one clock after h/v, and this
    // module registers the 8b/10b inputs once more, so the symbol that leaves
    // the encoder next cycle belongs to column h-1 (of the previous line when
    // h == 0).  Every flag below is evaluated for that column, otherwise the
    // guard bands and the packet byte counter land one pixel away from the
    // pixel they are sent with -- the receiver then sees the island rotated by
    // one symbol and every packet fails its ECC.
    wire [9:0] hc = (h == 10'd0) ? 10'd799 : (h - 10'd1);
    // The column-799 pixel of the previous row is also the last pixel of the
    // frame when v == 0, and that row is 524, not 1023: the video guard band
    // at the end of row 524 precedes the active video of row 0 of the next
    // frame, so it must be transmitted (reference hdmi.sv:257 sends it).
    wire [9:0] vc = (h != 10'd0) ? v :
                    ((v != 10'd0) ? (v - 10'd1) : 10'd524);

    // Video guard/preamble are sent on screen lines 0..478 and on line 524,
    // skipped on the last active line (479) and on the vertical blanking lines
    // 480..523: the guard band precedes the first active pixel of the *next*
    // line, so line 524 needs one for row 0 of the next frame (reference
    // hdmi.sv:257-258).
    wire vgrd = (hc >= 10'd798) && ((vc == 10'd524) || (vc < SH - 10'd1));
    wire vpre = (hc >= 10'd790) && (hc < 10'd798) &&
                ((vc == 10'd524) || (vc < SH - 10'd1));

    wire dgrd = (hc == 10'd652) || (hc == 10'd653) ||
                (hc == 10'd782) || (hc == 10'd783);
    wire dpre = (hc >= 10'd644) && (hc < 10'd652);
    wire dper = (hc >= 10'd654) && (hc < 10'd782);

    // Byte position inside the current packet: 0 at hc=654 .. 31 at hc=781.
    wire [4:0] pkt_cnt = hc[4:0] - 5'd14;

    // One pulse per 32-pixel slot, one pixel before byte 0 (654/686/718/750),
    // so the packet picker has selected the type when byte 0 is assembled.
    // It must not fire anywhere else: pkt_cnt also equals 31 once per 32
    // pixels across the whole line.
    wire slot = (hc == 10'd653) || (hc == 10'd685) ||
                (hc == 10'd717) || (hc == 10'd749);

    wire field_end = (hc == SW - 10'd1) && (vc == SH - 10'd1);

    // ------------------------------------------------------ packet assembly
    wire [8:0] pkt_data;

    hdmi_packets u_packets (
        .clk       (clk),
        .rst_n     (rst_n),
        .pkt_cnt   (pkt_cnt),
        .diper     (dper),
        .pkt_slot  (slot),
        .field_end (field_end),
        .aud_l     (aud_l),
        .aud_r     (aud_r),
        .aud_wr    (aud_wr),
        .pkt_data  (pkt_data)
    );

    // --------------------------------------------------------- TMDS framing
    reg  [2:0]  mode;
    reg  [23:0] video_data;
    reg  [5:0]  control_data;
    reg  [11:0] island_data;

    // 5/6/5 -> 8 bit by replicating the low bits (11 -> 255, 00000 -> 0).
    wire [7:0] r8 = {rgb[15:11], rgb[15:13]};
    wire [7:0] g8 = {rgb[10:5],  rgb[10:9]};
    wire [7:0] b8 = {rgb[4:0],   rgb[4:2]};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mode         <= 3'd2;
            video_data   <= 24'd0;
            control_data <= 6'd0;
            island_data  <= 12'd0;
        end else begin
            mode <= dgrd ? 3'd4 : dper ? 3'd3 : vgrd ? 3'd2 :
                    den  ? 3'd1 : 3'd0;
            video_data <= {r8, g8, b8};
            // ctrl3..ctrl0, then vsync/hsync (active low, as the renderer
            // produces them: invert=1 in the reference for VIC 1).
            control_data <= {1'b0, dpre, 1'b0, (vpre | dpre),
                             vsync, hsync};
            // HDMI 1.4a 5.2.3.4: D3 is 0 on the first pixel of the island
            // and 1 afterwards, so the sink can mark the island start.
            island_data  <= {pkt_data[8:1], (hc != 10'd654), pkt_data[0],
                             vsync, hsync};
        end
    end

    // ------------------------------------------------------------ encoders
    wire [9:0] tmds_b, tmds_g, tmds_r;

    hdmi_tmds_enc #(.CN(0)) u_enc_b (
        .clk    (clk),
        .rst_n  (rst_n),
        .video  (video_data[7:0]),
        .island (island_data[3:0]),
        .ctrl   (control_data[1:0]),
        .mode   (mode),
        .tmds   (tmds_b)
    );

    hdmi_tmds_enc #(.CN(1)) u_enc_g (
        .clk    (clk),
        .rst_n  (rst_n),
        .video  (video_data[15:8]),
        .island (island_data[7:4]),
        .ctrl   (control_data[3:2]),
        .mode   (mode),
        .tmds   (tmds_g)
    );

    hdmi_tmds_enc #(.CN(2)) u_enc_r (
        .clk    (clk),
        .rst_n  (rst_n),
        .video  (video_data[23:16]),
        .island (island_data[11:8]),
        .ctrl   (control_data[5:4]),
        .mode   (mode),
        .tmds   (tmds_r)
    );

    // --------------------------------------------------------- serializers
    wire ser_b, ser_g, ser_r;

    OSER10 u_oser_b (
        .Q (ser_b),
        .D0(tmds_b[0]), .D1(tmds_b[1]), .D2(tmds_b[2]), .D3(tmds_b[3]),
        .D4(tmds_b[4]), .D5(tmds_b[5]), .D6(tmds_b[6]), .D7(tmds_b[7]),
        .D8(tmds_b[8]), .D9(tmds_b[9]),
        .PCLK(clk), .FCLK(clk_x5), .RESET(~rst_n)
    );
    TLVDS_OBUF u_obuf_b (.O(tmds_p[0]), .OB(tmds_n[0]), .I(ser_b));

    OSER10 u_oser_g (
        .Q (ser_g),
        .D0(tmds_g[0]), .D1(tmds_g[1]), .D2(tmds_g[2]), .D3(tmds_g[3]),
        .D4(tmds_g[4]), .D5(tmds_g[5]), .D6(tmds_g[6]), .D7(tmds_g[7]),
        .D8(tmds_g[8]), .D9(tmds_g[9]),
        .PCLK(clk), .FCLK(clk_x5), .RESET(~rst_n)
    );
    TLVDS_OBUF u_obuf_g (.O(tmds_p[1]), .OB(tmds_n[1]), .I(ser_g));

    OSER10 u_oser_r (
        .Q (ser_r),
        .D0(tmds_r[0]), .D1(tmds_r[1]), .D2(tmds_r[2]), .D3(tmds_r[3]),
        .D4(tmds_r[4]), .D5(tmds_r[5]), .D6(tmds_r[6]), .D7(tmds_r[7]),
        .D8(tmds_r[8]), .D9(tmds_r[9]),
        .PCLK(clk), .FCLK(clk_x5), .RESET(~rst_n)
    );
    TLVDS_OBUF u_obuf_r (.O(tmds_p[2]), .OB(tmds_n[2]), .I(ser_r));

    // Clock lane: five ones then five zeros = 25.2 MHz at 50% duty.
    wire ser_clk;
    OSER10 u_oser_clk (
        .Q     (ser_clk),
        .D0    (1'b1),
        .D1    (1'b1),
        .D2    (1'b1),
        .D3    (1'b1),
        .D4    (1'b1),
        .D5    (1'b0),
        .D6    (1'b0),
        .D7    (1'b0),
        .D8    (1'b0),
        .D9    (1'b0),
        .PCLK  (clk),
        .FCLK  (clk_x5),
        .RESET (~rst_n)
    );
    TLVDS_OBUF u_obuf_clk (.O(tmds_clk_p), .OB(tmds_clk_n), .I(ser_clk));

endmodule

`default_nettype wire
