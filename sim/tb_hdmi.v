// ============================================================================
//  tb_hdmi.v -- self-checking test for the HDMI transmitter building blocks
// ----------------------------------------------------------------------------
//  1. hdmi_tmds_enc: all 256 video bytes are encoded and decoded back through
//     the TMDS 8b/10b mapping; control and TERC4 symbols are matched against
//     the tables of HDMI 1.4a section 5.4.
//  2. hdmi_packets: the 32-pixel bit stream of each packet type is checked --
//     the BCH ECC must be zero over every 64-bit codeword and the payloads
//     (ACR N/CTS, ASP samples, InfoFrame bytes) must match what was fed in.
//  3. hdmi_tx: the mode pipeline is sampled at the data island boundaries.
//
//  Exit code: 0 on PASS, 1 on any failure.
// ============================================================================
`timescale 1ns / 1ps

module tb_hdmi;

    integer errors = 0;

    task check;
        input [255:0] what;
        input [31:0]  got;
        input [31:0]  exp;
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got %0d (0x%0h), expected %0d (0x%0h)",
                         what, got, got, exp, exp);
                errors = errors + 1;
            end
        end
    endtask

    // ---------------------------------------------------------------- clocks
    reg clk = 1'b0;
    always #5 clk = ~clk;              // 100 MHz stand-in for the pixel clock
    reg clk_x5 = 1'b0;
    always #1 clk_x5 = ~clk_x5;        // 500 MHz stand-in: only feeds OSER10

    reg rst_n = 1'b0;

    // ==================================================== 1. TMDS encoder
    reg  [7:0] enc_video;
    reg  [3:0] enc_island;
    reg  [1:0] enc_ctrl;
    reg  [2:0] enc_mode;
    wire [9:0] enc_tmds;

    hdmi_tmds_enc #(.CN(0)) u_enc (
        .clk    (clk),
        .rst_n  (rst_n),
        .video  (enc_video),
        .island (enc_island),
        .ctrl   (enc_ctrl),
        .mode   (enc_mode),
        .tmds   (enc_tmds)
    );

    // Inverse of the 8b/10b mapping (section 5.4.4.1).
    function [7:0] tmds_dec;
        input [9:0] t;
        reg   [8:0] qm;
        reg   [7:0] v;
        integer k;
        begin
            qm[8]   = t[8];
            qm[7:0] = t[9] ? ~t[7:0] : t[7:0];
            v[0]    = qm[0];
            for (k = 0; k < 7; k = k + 1)
                v[k+1] = qm[8] ? (qm[k] ^ qm[k+1]) : (qm[k] ~^ qm[k+1]);
            tmds_dec = v;
        end
    endfunction

    integer b;
    reg [7:0] dec;

    task t_encoder;
        begin
            for (b = 0; b < 256; b = b + 1) begin
                @(negedge clk);
                enc_video = b[7:0];
                enc_mode  = 3'd1;
                @(posedge clk);
                #1;
                dec = tmds_dec(enc_tmds);
                if (dec !== b[7:0]) begin
                    $display("FAIL tmds round-trip 0x%02h -> 0x%02h (10b 0x%03h)",
                             b[7:0], dec, enc_tmds);
                    errors = errors + 1;
                end
            end
        end
    endtask

    // Control and data-island codes, section 5.4.2 / 5.4.3.
    task t_tables;
        begin
            @(negedge clk); enc_mode = 3'd0;
            enc_ctrl = 2'b00; @(posedge clk); #1; check("ctrl 00", enc_tmds, 10'b1101010100);
            enc_ctrl = 2'b01; @(posedge clk); #1; check("ctrl 01", enc_tmds, 10'b0010101011);
            enc_ctrl = 2'b10; @(posedge clk); #1; check("ctrl 10", enc_tmds, 10'b0101010100);
            enc_ctrl = 2'b11; @(posedge clk); #1; check("ctrl 11", enc_tmds, 10'b1010101011);

            @(negedge clk); enc_mode = 3'd3;
            for (b = 0; b < 16; b = b + 1) begin
                enc_island = b[3:0];
                @(posedge clk); #1;
                case (b)
                    0:  check("terc4 0",  enc_tmds, 10'b1010011100);
                    1:  check("terc4 1",  enc_tmds, 10'b1001100011);
                    2:  check("terc4 2",  enc_tmds, 10'b1011100100);
                    3:  check("terc4 3",  enc_tmds, 10'b1011100010);
                    4:  check("terc4 4",  enc_tmds, 10'b0101110001);
                    5:  check("terc4 5",  enc_tmds, 10'b0100011110);
                    6:  check("terc4 6",  enc_tmds, 10'b0110001110);
                    7:  check("terc4 7",  enc_tmds, 10'b0100111100);
                    8:  check("terc4 8",  enc_tmds, 10'b1011001100);
                    9:  check("terc4 9",  enc_tmds, 10'b0100111001);
                    10: check("terc4 A", enc_tmds, 10'b0110011100);
                    11: check("terc4 B", enc_tmds, 10'b1011000110);
                    12: check("terc4 C", enc_tmds, 10'b1010001110);
                    13: check("terc4 D", enc_tmds, 10'b1001110001);
                    14: check("terc4 E", enc_tmds, 10'b0101100011);
                    default: check("terc4 F", enc_tmds, 10'b1011000011);
                endcase
            end

            // Guard bands for CN=0.
            @(negedge clk); enc_mode = 3'd2;
            @(posedge clk); #1; check("video guard CN0", enc_tmds, 10'b1011001100);
            @(negedge clk); enc_mode = 3'd4; enc_ctrl = 2'b01;
            @(posedge clk); #1; check("data guard CN0 ctrl01", enc_tmds, 10'b1001110001);
        end
    endtask

    // ==================================================== 2. packet builder
    reg  [4:0]  pkt_cnt = 5'd0;
    reg         diper = 1'b0, pkt_slot = 1'b0, field_end = 1'b0;
    reg  [15:0] aud_l = 16'd0, aud_r = 16'd0;
    reg         aud_wr = 1'b0;
    wire [8:0]  pkt_data;
    reg  [15:0] sample_rom [0:15];

    hdmi_packets u_pkt (
        .clk       (clk),
        .rst_n     (rst_n),
        .pkt_cnt   (pkt_cnt),
        .diper     (diper),
        .pkt_slot  (pkt_slot),
        .field_end (field_end),
        .aud_l     (aud_l),
        .aud_r     (aud_r),
        .aud_wr    (aud_wr),
        .pkt_data  (pkt_data)
    );

    // One captured 32-pixel packet.
    reg [8:0] cap [0:31];
    integer c, i, k;
    reg [63:0] cw;
    reg [31:0] cw32;
    reg [7:0]  ecc;
    reg [55:0] sp;

    // Run the BCH recurrence over a codeword: zero means it is valid.
    function [7:0] ecc_of;
        input [63:0] code;
        integer j;
        reg [7:0] e;
        begin
            e = 8'd0;
            for (j = 0; j < 64; j = j + 1)
                e = (e >> 1) ^ ((e[0] ^ code[j]) ? 8'b10000011 : 8'd0);
            ecc_of = e;
        end
    endfunction

    function [7:0] ecc32_of;
        input [31:0] code;
        integer j;
        reg [7:0] e;
        begin
            e = 8'd0;
            for (j = 0; j < 32; j = j + 1)
                e = (e >> 1) ^ ((e[0] ^ code[j]) ? 8'b10000011 : 8'd0);
            ecc32_of = e;
        end
    endfunction

    // 64-bit codeword of subpacket `si` from the captured pixels.
    function [63:0] code_of;
        input integer si;
        integer j;
        reg [63:0] w;
        begin
            w = 64'd0;
            for (j = 0; j < 32; j = j + 1) begin
                w[2*j]     = cap[j][1 + si];
                w[2*j + 1] = cap[j][5 + si];
            end
            code_of = w;
        end
    endfunction

    function [55:0] sub_of;
        input integer si;
        reg [63:0] w;
        begin
            w = code_of(si);
            sub_of = w[55:0];
        end
    endfunction

    // 24-bit packet header, transmitted one bit per pixel.
    reg [23:0] cap_hdr;
    task get_hdr;
        integer j;
        begin
            cap_hdr = 24'd0;
            for (j = 0; j < 24; j = j + 1) cap_hdr[j] = cap[j][0];
        end
    endtask

    // Pick a packet (pulse pkt_slot at pkt_cnt==31) and capture 32 pixels.
    // Samples are taken before the clock edge, matching the hardware where the
    // payload is registered into the encoder in the same cycle the ECC advances.
    task get_packet;
        begin
            @(negedge clk);
            pkt_cnt  = 5'd31;
            pkt_slot = 1'b1;
            diper    = 1'b1;
            @(negedge clk);
            pkt_slot = 1'b0;
            for (c = 0; c < 32; c = c + 1) begin
                pkt_cnt = c[4:0];
                #1 cap[c] = pkt_data;
                @(negedge clk);
            end
        end
    endtask

    task check_codewords;
        input [255:0] what;
        begin
            for (i = 0; i < 4; i = i + 1) begin
                ecc = ecc_of(code_of(i));
                if (ecc !== 8'd0) begin
                    $display("FAIL %0s: ECC of subpacket %0d is 0x%02h",
                             what, i, ecc);
                    errors = errors + 1;
                end
            end
            cw32 = 32'd0;
            for (c = 0; c < 32; c = c + 1) cw32[c] = cap[c][0];
            ecc = ecc32_of(cw32);
            if (ecc !== 8'd0) begin
                $display("FAIL %0s: header ECC is 0x%02h", what, ecc);
                errors = errors + 1;
            end
        end
    endtask

    task push_sample;
        input [15:0] l, r;
        begin
            @(negedge clk);
            aud_l  = l;
            aud_r  = r;
            aud_wr = 1'b1;
            @(negedge clk);
            aud_wr = 1'b0;
        end
    endtask

    task t_packets;
        begin
            // Start from a clean frame boundary.
            @(negedge clk);
            field_end = 1'b1; diper = 1'b1;
            @(negedge clk);
            field_end = 1'b0;

            // ---- ACR: first packet of the field.
            get_packet;
            get_hdr; check("ACR header", cap_hdr, 24'h00_00_01);
            sp = sub_of(0);
            check("ACR N lo",   sp[55:48], 8'h00);
            check("ACR N mid",  sp[47:40], 8'h18);
            check("ACR N hi",   sp[39:32], 8'h00);
            check("ACR CTS lo", sp[31:24], 8'h70);
            check("ACR CTS mid", sp[23:16], 8'h62);
            check("ACR CTS hi", sp[15:8], 8'h00);
            check("ACR byte 6", sp[7:0], 8'h00);
            check_codewords("ACR");

            // ---- Audio InfoFrame next.
            get_packet;
            get_hdr; check("AIF header", cap_hdr, 24'h0A_01_84);
            sp = sub_of(0);
            check("AIF byte 1", sp[15:8], 8'h01);   // L-PCM, 2 channels
            check_codewords("AIF");

            // ---- AVI InfoFrame.
            get_packet;
            get_hdr; check("AVI header", cap_hdr, 24'h0D_02_82);
            sp = sub_of(0);
            check("AVI VIC",  sp[39:32], 8'h01);
            check("AVI ITC",  sp[31:24], 8'h80);
            check_codewords("AVI");

            // ---- Null packet (nothing left to send in this field).
            get_packet;
            get_hdr; check("null header", cap_hdr, 24'h00_00_00);

            // ---- Audio: push exactly four samples and expect an ASP.
            for (k = 0; k < 4; k = k + 1)
                push_sample(sample_rom[k*2], sample_rom[k*2 + 1]);
            get_packet;
            // HB0 = 0x02, HB1 = 0x0F (LAYOUT 0, all four samples present),
            // HB2 = 0x10: only subpacket 0 is frame 0 of the IEC 60958 block,
            // so the B flag sits in HB2 bit 4 (header bit 20).
            get_hdr; check("ASP header", cap_hdr, 24'h10_0F_02);
            for (i = 0; i < 4; i = i + 1) begin
                sp = sub_of(i);
                check("ASP right sample", sp[47:24], {sample_rom[2*i + 1], 8'h00});
                check("ASP left sample",  sp[23:0],  {sample_rom[2*i],     8'h00});
            end
            // Frame 2 of the block carries the copyright bit (channel status 2)
            // and both parity bits: byte 6 = {Pr,Cr,Ur,Vr,Pl,Cl,Ul,Vl}, i.e.
            // bits 7/6/3/2 of the last byte, everything else zero.
            for (i = 0; i < 4; i = i + 1) begin
                sp = sub_of(i);
                check("ASP cs_l position", sp[50], (i == 2));
                check("ASP cs_r position", sp[54], (i == 2));
                check("ASP par_l even",    sp[51], ^{sp[50], sp[23:0]});
                check("ASP par_r even",    sp[55], ^{sp[54], sp[47:24]});
                check("ASP PCUV spare",    {sp[53:52], sp[49:48]}, 2'd0);
            end
            check_codewords("ASP");

            // Second ASP continues the frame counter (4..7): B clears and the
            // channel status bit at index 2 is no longer present.
            for (k = 0; k < 4; k = k + 1)
                push_sample(sample_rom[8 + k*2], sample_rom[9 + k*2]);
            get_packet;
            get_hdr; check("ASP2 header", cap_hdr, 24'h00_0F_02);
            for (i = 0; i < 4; i = i + 1) begin
                sp = sub_of(i);
                check("ASP2 left sample",  sp[23:0],  {sample_rom[8 + 2*i],     8'h00});
                check("ASP2 right sample", sp[47:24], {sample_rom[9 + 2*i],     8'h00});
                check("ASP2 no cs bit 2", (sp[55:48] & 8'h44), 8'h00);
                check("ASP2 PCUV spare",  {sp[53:52], sp[49:48]}, 2'd0);
            end
            check_codewords("ASP2");

            // ---- ACR cadence: one packet per 48 audio samples (1 ms), not one
            // per video field.  acr_cnt is 8 here (two ASPs were sent), so 39
            // more samples must not trigger ACR and the 48th must.
            for (k = 0; k < 39; k = k + 1)
                push_sample(16'd0, 16'd0);
            get_packet;
            get_hdr;
            if (cap_hdr === 24'h00_00_01) begin
                $display("FAIL ACR sent after only 47 samples");
                errors = errors + 1;
            end
            push_sample(16'd0, 16'd0);
            get_packet;
            get_hdr; check("ACR after 48 samples", cap_hdr, 24'h00_00_01);
        end
    endtask

    // ==================================================== 3. mode pipeline
    reg  [9:0]  th = 10'd0, tv = 10'd0;
    reg         tden = 1'b0, ths = 1'b1, tvs = 1'b1;

    hdmi_tx u_tx (
        .clk        (clk),
        .clk_x5     (clk_x5),
        .rst_n      (rst_n),
        .h          (th),
        .v          (tv),
        .den        (tden),
        .hsync      (ths),
        .vsync      (tvs),
        .rgb        (16'h0000),
        .aud_l      (16'd0),
        .aud_r      (16'd0),
        .aud_wr     (1'b0),
        .tmds_p     (),
        .tmds_n     (),
        .tmds_clk_p (),
        .tmds_clk_n ()
    );

    // h/v are one pixel ahead of the stream (the renderer registers rgb, den
    // and the syncs one clock after the counters), so drive th = column+1 and
    // the mode that appears after the clock edge belongs to that column.
    // tb_hdmi_align.v checks every pixel; this is a spot check of the same
    // pipeline: active 0..639, preamble 644..651, guards 652/653 and 782/783,
    // island 654..781, video guard 798/799.
    task t_modes;
        begin
            for (b = 0; b < 800; b = b + 1) begin
                @(negedge clk);
                th   = (b == 799) ? 10'd0 : (b[9:0] + 10'd1);
                tv   = (b >= 798) ? 10'd4 : 10'd3;
                tden = (b < 640);
                ths  = ~(b >= 656 && b < 752);
                tvs  = 1'b1;
                @(posedge clk); #1;
                case (b)
                    0:   check("mode line start", u_tx.mode, 3'd1);
                    500: check("mode active", u_tx.mode, 3'd1);
                    640: check("mode first blank", u_tx.mode, 3'd0);
                    644: check("mode preamble", u_tx.mode, 3'd0);
                    652: check("mode leading guard", u_tx.mode, 3'd4);
                    654: check("mode island start", u_tx.mode, 3'd3);
                    700: check("mode island mid", u_tx.mode, 3'd3);
                    781: check("mode island end", u_tx.mode, 3'd3);
                    782: check("mode trailing guard", u_tx.mode, 3'd4);
                    783: check("mode trailing guard 2", u_tx.mode, 3'd4);
                    784: check("mode back to control", u_tx.mode, 3'd0);
                    798: check("mode video guard", u_tx.mode, 3'd2);
                    799: check("mode video guard 2", u_tx.mode, 3'd2);
                    default: ;
                endcase
                if (b == 644) begin
                    check("preamble lane 1", u_tx.control_data[2], 1);
                    check("preamble lane 2", u_tx.control_data[4], 1);
                end
            end
        end
    endtask

    // ================================================================= main
    initial begin
        for (k = 0; k < 16; k = k + 1) sample_rom[k] = k * 16'h1111;

        $dumpfile("tb_hdmi.vcd");
        $dumpvars(0, tb_hdmi);

        rst_n = 1'b0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        t_tables;
        t_encoder;
        t_packets;
        t_modes;

        if (errors != 0) begin
            $display("HDMI: %0d FAILURE(S)", errors);
            $fatal(1, "tb_hdmi failed");
        end
        $display("HDMI PASS");
        $finish;
    end

    // Watchdog.
    initial begin
        #4_000_000;
        $display("HDMI: timeout");
        $fatal(1, "tb_hdmi timeout");
    end

endmodule
