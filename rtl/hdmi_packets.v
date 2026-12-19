// ============================================================================
//  hdmi_packets.v -- HDMI data island packets + BCH ECC
// ----------------------------------------------------------------------------
//  Verilog-2005 port of `packet_picker.sv`, `packet_assembler.sv` and the four
//  packet builders from hdl-util/hdmi (Sameer Puri, MIT licence), specialised
//  for the only mode this machine produces: 640x480p60, 48 kHz, 16-bit,
//  2-channel L-PCM.
//
//  Packet order at each 32-pixel slot: ACR (once per field) > ASP (when at
//  least four samples are buffered) > Audio InfoFrame > AVI InfoFrame > null.
//
//  A packet is 32 bytes: a 3-byte header, four 7-byte subpackets and the BCH
//  ECC.  The assembler emits nine of those bits per pixel (one byte plus one
//  ECC bit), which is exactly the payload the three TMDS lanes carry during a
//  data island.
// ============================================================================
`default_nettype none

module hdmi_packets (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [4:0]  pkt_cnt,    // 0..31, byte position inside the packet
    input  wire        diper,      // data island period (ECC runs while high)
    input  wire        pkt_slot,   // one-clk pulse at the start of each slot
    input  wire        field_end,  // last active pixel of the frame
    input  wire [15:0] aud_l,      // 48 kHz sample, signed
    input  wire [15:0] aud_r,
    input  wire        aud_wr,     // one-clk sample strobe
    output reg  [8:0]  pkt_data
);

    // ------------------------------------------------------ audio sample FIFO
    reg [15:0] fifo_l [0:7];
    reg [15:0] fifo_r [0:7];
    reg [2:0]  wr_p, rd_p;
    reg [3:0]  cnt;                // samples currently buffered (0..8)
    reg [23:0] buf_l [0:3];        // four samples latched for the ASP
    reg [23:0] buf_r [0:3];

    // ------------------------------------------------------------ picker state
    reg [2:0] ptype;
    reg       aif_sent, avi_sent;
    reg [5:0] acr_cnt;             // audio samples since the last ACR packet
    reg       acr_req;
    reg [7:0] frame_cnt;           // IEC 60958 frame number, 0,4,...,188

    wire wr_ok   = aud_wr && (cnt != 4'd8);
    wire asp_pop = pkt_slot && !acr_req && (cnt >= 4'd4);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_p <= 3'd0;
            rd_p <= 3'd0;
            cnt  <= 4'd0;
        end else begin
            if (wr_ok) begin
                fifo_l[wr_p] <= aud_l;
                fifo_r[wr_p] <= aud_r;
                wr_p <= wr_p + 3'd1;
            end
            if (asp_pop) rd_p <= rd_p + 3'd4;
            case ({wr_ok, asp_pop})
                2'b10:   cnt <= cnt + 4'd1;
                2'b01:   cnt <= cnt - 4'd4;
                2'b11:   cnt <= cnt - 4'd3;
                default: ;
            endcase
        end
    end

    // The four oldest samples are latched as soon as the packet is chosen, so
    // the ASP builder reads a stable buffer for the whole 32-pixel slot.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            buf_l[0] <= 24'd0; buf_r[0] <= 24'd0;
            buf_l[1] <= 24'd0; buf_r[1] <= 24'd0;
            buf_l[2] <= 24'd0; buf_r[2] <= 24'd0;
            buf_l[3] <= 24'd0; buf_r[3] <= 24'd0;
        end else if (asp_pop) begin
            buf_l[0] <= {fifo_l[rd_p],        8'h00};
            buf_r[0] <= {fifo_r[rd_p],        8'h00};
            buf_l[1] <= {fifo_l[rd_p + 3'd1], 8'h00};
            buf_r[1] <= {fifo_r[rd_p + 3'd1], 8'h00};
            buf_l[2] <= {fifo_l[rd_p + 3'd2], 8'h00};
            buf_r[2] <= {fifo_r[rd_p + 3'd2], 8'h00};
            buf_l[3] <= {fifo_l[rd_p + 3'd3], 8'h00};
            buf_r[3] <= {fifo_r[rd_p + 3'd3], 8'h00};
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptype    <= 3'd0;
            aif_sent <= 1'b0;
            avi_sent <= 1'b0;
        end else if (field_end) begin
            aif_sent <= 1'b0;
            avi_sent <= 1'b0;
            ptype    <= 3'd0;
        end else if (pkt_slot) begin
            if (acr_req) begin
                ptype   <= 3'd1;
            end else if (cnt >= 4'd4) begin
                ptype <= 3'd2;
            end else if (!aif_sent) begin
                ptype    <= 3'd4;
                aif_sent <= 1'b1;
            end else if (!avi_sent) begin
                ptype    <= 3'd3;
                avi_sent <= 1'b1;
            end else begin
                ptype <= 3'd0;
            end
        end
    end

    // ACR cadence.  The sink recovers the audio clock from the (N, CTS) pair, so
    // the packet has to be refreshed at the audio sample rate, not once per
    // video field: the reference design sends one every 128/IEC-frame wrap,
    // i.e. every N/128 = 48 samples = 1 ms (CTS = 25200 pixel clocks).  One
    // packet per field would be 16x too slow for the sink's clock recovery.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acr_cnt <= 6'd0;
            acr_req <= 1'b1;           // one packet right after reset
        end else begin
            if (pkt_slot && acr_req) acr_req <= 1'b0;
            if (aud_wr) begin
                if (acr_cnt == 6'd47) begin
                    acr_cnt <= 6'd0;
                    acr_req <= 1'b1;
                end else begin
                    acr_cnt <= acr_cnt + 6'd1;
                end
            end
        end
    end

    // IEC 60958 channel status, one bit per subpacket.  Only four positions are
    // set: copyright not asserted (2), channel number 1 = left / 2 = right
    // (20/21), 48 kHz (25) and the reversed 16-bit word length (33).
    function cs_left;
        input [7:0] idx;
        begin
            cs_left = (idx == 8'd2) || (idx == 8'd20) ||
                      (idx == 8'd25) || (idx == 8'd33);
        end
    endfunction

    function cs_right;
        input [7:0] idx;
        begin
            cs_right = (idx == 8'd2) || (idx == 8'd21) ||
                       (idx == 8'd25) || (idx == 8'd33);
        end
    endfunction

    // Parity over one IEC 60958 frame: channel status bit, no user data,
    // validity bit 0, and the 24 sample bits.
    function par_bit;
        input [23:0] smp;
        input        cs;
        begin
            par_bit = ^{cs, smp};
        end
    endfunction

    // ------------------------------------------------------- packet contents
    localparam [19:0] ACR_N   = 20'h0_1800;    // 6144
    localparam [19:0] ACR_CTS = 20'h0_6270;    // 25200

    wire [55:0] sub_acr = {ACR_N[7:0], ACR_N[15:8], {4'd0, ACR_N[19:16]},
                           ACR_CTS[7:0], ACR_CTS[15:8], {4'd0, ACR_CTS[19:16]},
                           8'd0};

    // AVI InfoFrame: header + checksum + 13 payload bytes (see CEA-861).
    wire [7:0] avi_chk = 8'd1 + ~(8'h0D + 8'h02 + 8'h82 +
                                  8'h00 + 8'h08 + 8'h80 + 8'h01 + 8'h00);
    wire [55:0] sub_avi0 = {8'h00, 8'h00, 8'h01, 8'h80, 8'h08, 8'h00, avi_chk};

    // Audio InfoFrame: header + checksum + 10 payload bytes (HDMI 1.4a 8.2.2).
    wire [7:0] aif_chk = 8'd1 + ~(8'h0A + 8'h01 + 8'h84 +
                                  8'h01 + 8'h00 + 8'h00 + 8'h00 + 8'h00);
    wire [55:0] sub_aif0 = {8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h01, aif_chk};

    reg [23:0] hdr;
    reg [55:0] sb [0:3];
    integer    i;

    always @(*) begin
        hdr = 24'h00_0000;
        for (i = 0; i < 4; i = i + 1) sb[i] = 56'd0;

        case (ptype)
            // ------------------------------------ Audio Clock Regeneration
            3'd1: begin
                hdr = 24'h00_0001;
                for (i = 0; i < 4; i = i + 1) sb[i] = sub_acr;
            end
            // ------------------------------------ Audio Sample Packet
            3'd2: begin
                // HB0 = 0x02, HB1 = {4'b0000, LAYOUT=0, present[3:0]},
                // HB2 = {B3,B2,B1,B0, 4'b0000}.  frame_cnt is a multiple of 4,
                // so only subpacket 0 can be frame 0 of the 192-frame block:
                // its B flag is HB2[4] (header bit 20), not HB2[7].
                hdr = {3'b000, (frame_cnt == 8'd0), 4'b0000, 3'b000,
                       1'b0, 4'b1111, 8'h02};
                for (i = 0; i < 4; i = i + 1)
                    // See HDMI 1.4a Table 5-13: the 56-bit subpacket is
                    //   byte 6 = {Pr, Cr, Ur, Vr, Pl, Cl, Ul, Vl}
                    //   bytes 3..5 = right sample, bytes 0..2 = left sample,
                    // so the channel-status and parity bits sit at D7/D6/D3/D2
                    // of the last pixel quad, not shifted into the sample.
                    sb[i] = {{par_bit(buf_r[i], cs_right(frame_cnt + i)),
                              cs_right(frame_cnt + i), 1'b0, 1'b0,
                              par_bit(buf_l[i], cs_left(frame_cnt + i)),
                              cs_left(frame_cnt + i),  1'b0, 1'b0},
                             buf_r[i], buf_l[i]};
            end
            // ------------------------------------ AVI InfoFrame
            3'd3: begin
                hdr  = {8'h0D, 8'h02, 8'h82};
                sb[0] = sub_avi0;
            end
            // ----------------------------------- Audio InfoFrame
            3'd4: begin
                hdr  = {8'h0A, 8'h01, 8'h84};
                sb[0] = sub_aif0;
            end
            default: ;
        endcase
    end

    // The B flag marks the start of an IEC 60958 block: frame 0 of 192.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            frame_cnt <= 8'd0;
        else if (pkt_cnt == 5'd31 && ptype == 3'd2)
            frame_cnt <= (frame_cnt >= 8'd188) ? 8'd0 : frame_cnt + 8'd4;
    end

    // ------------------------------------------------------ BCH ECC assembly
    function [7:0] next_ecc;
        input [7:0] ecc;
        input       bit_in;
        begin
            next_ecc = (ecc >> 1) ^ ((ecc[0] ^ bit_in) ? 8'b10000011 : 8'd0);
        end
    endfunction

    reg  [7:0]  parity [0:4];
    wire [63:0] bch0 = {parity[0], sb[0]};
    wire [63:0] bch1 = {parity[1], sb[1]};
    wire [63:0] bch2 = {parity[2], sb[2]};
    wire [63:0] bch3 = {parity[3], sb[3]};
    wire [31:0] bch4 = {parity[4], hdr};

    wire [5:0] c2   = {pkt_cnt, 1'b0};
    wire [5:0] c2p1 = {pkt_cnt, 1'b1};

    wire [7:0] pn0 = next_ecc(parity[0], bch0[c2]);
    wire [7:0] pn1 = next_ecc(parity[1], bch1[c2]);
    wire [7:0] pn2 = next_ecc(parity[2], bch2[c2]);
    wire [7:0] pn3 = next_ecc(parity[3], bch3[c2]);
    wire [7:0] pn4 = next_ecc(parity[4], bch4[pkt_cnt]);

    wire [7:0] pnn0 = next_ecc(pn0, bch0[c2p1]);
    wire [7:0] pnn1 = next_ecc(pn1, bch1[c2p1]);
    wire [7:0] pnn2 = next_ecc(pn2, bch2[c2p1]);
    wire [7:0] pnn3 = next_ecc(pn3, bch3[c2p1]);

    always @(*) begin
        pkt_data = {bch3[c2p1], bch2[c2p1], bch1[c2p1], bch0[c2p1],
                    bch3[c2],   bch2[c2],   bch1[c2],   bch0[c2],
                    bch4[pkt_cnt]};
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            parity[0] <= 8'd0;
            parity[1] <= 8'd0;
            parity[2] <= 8'd0;
            parity[3] <= 8'd0;
            parity[4] <= 8'd0;
        end else if (diper) begin
            if (pkt_cnt < 5'd28) begin
                parity[0] <= pnn0;
                parity[1] <= pnn1;
                parity[2] <= pnn2;
                parity[3] <= pnn3;
                if (pkt_cnt < 5'd24) parity[4] <= pn4;
            end else if (pkt_cnt == 5'd31) begin
                parity[0] <= 8'd0;
                parity[1] <= 8'd0;
                parity[2] <= 8'd0;
                parity[3] <= 8'd0;
                parity[4] <= 8'd0;
            end
        end
    end

endmodule

`default_nettype wire
