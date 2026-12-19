`default_nettype none
//============================================================================
// ser_fs_link.v -- bit-level Full-Speed USB link for the USB3317 in 6-pin
//                  FS/LS serial mode (raw DP/DM levels, 60 MHz clock).
//
// Replacement for ulpi_link on the board where only the serial-mode PHY is
// proven on hardware.  The PHY is a "dumb transceiver" here: the FPGA drives
// the DP/DM levels (tx_oe / tx_dp / tx_dm) and samples the PHY receive
// outputs: the differential receiver (rx_rcv) carries the J/K data stream
// and the single-ended receivers (rx_dp / rx_dm) provide the SE0/SE1 line
// state for EOP and bus-reset detection.  Single-ended sampling alone is not
// used for data: at 60 MHz (5 clocks per FS bit) the single-ended receivers
// produce one-clock SE0/SE1 transients on differential edges that corrupted
// ~8 % of real-hub control transfers on hardware.
//
// Clock domain: clk = 60 MHz, one FS bit = exactly 5 clocks (83.33 ns).
// Reset: rst active high, synchronous (same convention as usb_sie/usb_host).
//
// Clock phase requirement (integration):
//   DP/DM are source-synchronous to the PHY CLKOUT.  usb3317_ser drives and
//   samples the serial pads on ulpi_clk_usb = ~ulpi_clk (zx_top.v:771), half a
//   cycle before the PHY CLKOUT sampling edge.  This module must be clocked
//   from the same ulpi_clk_usb 60 MHz net (not the un-inverted ulpi_clk), so
//   tx_oe/tx_dp/tx_dm change on the falling CLKOUT edge and rx_dp/rx_dm are
//   sampled half a cycle after the PHY updates them.  It is the same 60 MHz
//   clock domain, not an asynchronous CDC.
//
// Byte-level contract (same as ulpi_link / usb_sie):
//   TX: byte 0 = TXCMD 0x40|PID[3:0]; it is NOT sent on the wire as-is.
//       Wire packet = SYNC(8 bits 0x80 LSB-first) + PID byte {~PID,PID} +
//       bytes 1..N (payload/CRC already appended by usb_sie), bit-stuffed
//       (including a trailing stuffed 0 before EOP per USB 2.0 7.1.9), NRZI,
//       EOP = SE0 2 bit times + J 1 bit time.
//       tx_ack is the accept handshake (valid/ack), tx_done pulses after the
//       EOP of the last byte, tx_abort pulses if the next byte is missing on
//       a byte boundary (line is never stretched, no tx_done).  New packet
//       bytes are accepted only while in_packet is clear; TXCMD is accepted
//       only in T_IDLE on a stable idle J line (RX idle, 2 bit times after
//       rx_end and 2 bit times after tx_done/abort as inter-packet gap).
//   RX: bytes are delivered LSB-first with the PID byte on the wire first
//       ({~pid,pid}), then payload and CRC bytes.  rx_valid per byte,
//       rx_end (1 clock) only after the EOP SE0 has ended in J, with rx_err
//       valid in the same cycle.  CRC5 (tokens) and CRC16 (DATA0/DATA1) are
//       checked here.
//
// Speed contract (LS hub / PRE):
//   ls is the speed of the transaction for whose TXCMD it is sampled: it
//   must be correct when each token/DATA/ACK TXCMD is accepted (T_IDLE),
//   and SOF is always FS (ls=0).  The link latches ls_pkt at TXCMD accept;
//   after TX it uses that latched packet speed for RX (ls_rx <= ls_pkt at
//   SYNC start), so the host may change ls right after tx_done without
//   corrupting the LS device response.  A direct LS RX-only test must have
//   sent an LS packet first.
//       The RX decoder is blanked while tx_oe=1 and for 2 clocks after
//       release (PHY serial mode can echo the link's own TX levels; a device
//       may start its reply 5 clocks after tx_oe falls).  A false start (no
//       J<->K transition for 44 clocks) times out back to idle.
//       One extra trailing raw '1' bit before EOP is ignored (hub dribble /
//       stretched last level); any other trailing partial bit is an error.
//       A trailing 7th consecutive one (missing stuffed 0) is an error.
//
// st_dbg = RX FSM state.
//============================================================================

module ser_fs_link (
    input  wire        clk,
    input  wire        rst,
    // transaction speed: 1 = low-speed (PRE + 40 clocks/bit), 0 = full-speed.
    // Stable for the whole transaction; latched at packet start.
    input  wire        ls,

    // ---- serial-mode PHY pads (as usb_hid_host: oe + DP/DM levels) ----
    input  wire        rx_dp,
    input  wire        rx_dm,
    input  wire        rx_rcv,       // differential receiver (1 = D+ > D- = J)

    output reg         tx_oe,        // 1 = drive the lines
    output reg         tx_dp,
    output reg         tx_dm,        // J=1/0, K=0/1, SE0=0/0

    // ---- packet TX ----
    input  wire        tx_valid,
    input  wire [7:0]  tx_data,
    input  wire        tx_last,
    output wire        tx_ack,
    output reg         tx_done,
    output reg         tx_abort,

    // ---- receive ----
    output reg  [7:0]  rx_data,
    output reg         rx_valid,
    output reg         rx_end,
    output reg         rx_err,

    output wire [2:0]  st_dbg
);

    localparam [3:0] PN_OUT   = 4'h1,
                     PN_IN    = 4'h9,
                     PN_SOF   = 4'h5,
                     PN_SETUP = 4'hD,
                     PN_DATA0 = 4'h3,
                     PN_DATA1 = 4'hB,
                     PN_ACK   = 4'h2,
                     PN_NAK   = 4'hA,
                     PN_STALL = 4'hE;

    // ------------------------------------------------------------ CRC helpers
    function [4:0] crc5fn;
        input [10:0] d;
        integer i;
        reg [4:0] c;
        begin
            c = 5'h1F;
            for (i = 0; i < 11; i = i + 1)
                c = (c[0] ^ d[i]) ? ((c >> 1) ^ 5'h14) : (c >> 1);
            crc5fn = ~c;
        end
    endfunction

    // one byte through the CRC16/USB LFSR (poly reflected 0xA001)
    function [15:0] crc16_byte;
        input [15:0] c;
        input [7:0]  by;
        integer b;
        reg [15:0] r;
        begin
            r = c;
            for (b = 0; b < 8; b = b + 1)
                r = (r[0] ^ by[b]) ? ((r >> 1) ^ 16'hA001) : (r >> 1);
            crc16_byte = r;
        end
    endfunction

    // shared inter-packet holds (FS 2 bit times = 10, LS = 80 clocks)
    reg [7:0] rx_hold;       // after rx_end: 2 bit times before own TX
    reg [7:0] tx_hold;       // after tx_done/abort: 2 bit times before next TX
    reg [2:0] rx_st;         // RX FSM state (declared early: used by tx_ack)
    reg       prev_k;        // last single-ended J/K line (1 = K)
    reg       ls_rx;         // latched RX speed (1 = LS)
    reg       ls_pkt;        // latched TX speed for the current packet

    // 2-FF synchronisers for the PHY serial-mode receive outputs.  The
    // differential receiver (rx_rcv) carries the clean J/K data stream; the
    // single-ended rx_dp/rx_dm are used only for SE0/SE1 line states (EOP,
    // reset), with multi-clock thresholds so one-clock transients caused by
    // differential edges crossing the single-ended receiver thresholds are
    // ignored.
    reg [1:0] rx_dp_s, rx_dm_s, rx_rcv_s;
    always @(posedge clk) begin
        if (rst) begin
            rx_dp_s  <= 2'b00;
            rx_dm_s  <= 2'b00;
            rx_rcv_s <= 2'b00;
        end else begin
            rx_dp_s  <= {rx_dp_s[0],  rx_dp};
            rx_dm_s  <= {rx_dm_s[0],  rx_dm};
            rx_rcv_s <= {rx_rcv_s[0], rx_rcv};
        end
    end
    wire sdp  = rx_dp_s[1];
    wire sdm  = rx_dm_s[1];
    wire srcv = rx_rcv_s[1];        // differential receiver (1 = D+ > D- = J)
    wire s_j  =  sdp & ~sdm;        // synchronised idle-J level
    wire s_k  = ~sdp &  sdm;        // synchronised K level
    // raw single-ended idle levels for the TX accept gate (no sync delay:
    // TX must hold off at once when the line is not idle J)
    wire r_j  =  rx_dp & ~rx_dm;
    wire r_k  = ~rx_dp &  rx_dm;
    wire r_jk = r_j | r_k;

    //========================================================================
    // TX: SYNC, PID, buffered payload bytes, bit stuffing, NRZI, EOP
    //========================================================================
    localparam [2:0] T_IDLE  = 3'd0,
                     T_SYNC  = 3'd1,
                     T_BITS  = 3'd2,
                     T_PRE   = 3'd3,   // FS SYNC of PRE (5 clk/bit)
                     T_SE0   = 3'd4,
                     T_J     = 3'd5,
                     T_PBITS = 3'd6,   // PRE PID 0x3C (5 clk/bit, no stuff)
                     T_PREJ  = 3'd7;   // J for 20 clocks after PRE

    reg [2:0]  tx_st;
    reg [5:0]  phase;        // within a bit: 0..4 (FS) or 0..39 (LS)
    wire [5:0] ph_last = ls_pkt ? 6'd39 : 6'd4;
    reg        line_k;       // 0 = J, 1 = K (NRZI state)
    reg [7:0]  tx_byte;
    reg [3:0]  bits_left;
    reg        last_byte;
    reg [2:0]  tx_ones;      // consecutive raw 1s (bit stuffing)
    reg [2:0]  sync_idx;
    reg [7:0]  pre_byte;     // PRE PID wire byte 0x3C
    reg [3:0]  pre_bits_left;
    reg [4:0]  pre_jcnt;     // 20-clock PRE->LS J interval
    reg        buf_valid;
    reg [7:0]  buf_data;
    reg        buf_last;
    reg        last_seen;    // tx_last already accepted for this packet
    reg [6:0]  eop_cnt;

    wire tx_in_pkt   = (tx_st == T_SYNC) || (tx_st == T_BITS) ||
                       (tx_st == T_PRE)  || (tx_st == T_PBITS) ||
                       (tx_st == T_PREJ);
    wire tx_can_buf  = tx_in_pkt && !buf_valid && !last_seen;
    // only T_IDLE starts a packet, only on a stable idle J line, only in RX
    // idle, and only after the post-RX and post-TX inter-packet gaps (2 bit
    // times each; tx_hold starts after tx_done at the end of T_J)
    assign tx_ack = ~rst & ( ((tx_st == T_IDLE) && (rx_st == R_IDLE) &&
                              r_j && !prev_k && (rx_hold == 8'd0) &&
                              (tx_hold == 8'd0)) ||
                             tx_can_buf );

    // direct hand-over of a byte arriving exactly on the byte boundary
    wire tx_direct_b = (tx_st == T_BITS) && (phase == ph_last) &&
                       (tx_ones != 3'd6) && (bits_left == 4'd0) &&
                       !last_byte && !buf_valid && !last_seen && tx_valid;

    // levels changed combinationally from the registered state, so they
    // switch exactly on the posedge where the state/bit advances
    always @(*) begin
        case (tx_st)
            T_SYNC, T_BITS, T_PRE, T_PBITS: begin
                tx_oe = 1'b1;
                tx_dp = ~line_k;
                tx_dm =  line_k;
            end
            T_SE0: begin
                tx_oe = 1'b1;
                tx_dp = 1'b0;
                tx_dm = 1'b0;
            end
            T_J, T_PREJ: begin
                tx_oe = 1'b1;
                tx_dp = 1'b1;
                tx_dm = 1'b0;
            end
            default: begin
                tx_oe = 1'b0;
                tx_dp = 1'b0;
                tx_dm = 1'b0;
            end
        endcase
    end

    always @(posedge clk) begin
        tx_done  <= 1'b0;
        tx_abort <= 1'b0;

        if (rst) begin
            tx_st     <= T_IDLE;
            phase     <= 6'd0;
            line_k    <= 1'b0;
            tx_byte   <= 8'h00;
            bits_left <= 4'd0;
            last_byte <= 1'b0;
            tx_ones   <= 3'd0;
            sync_idx  <= 3'd0;
            pre_byte  <= 8'h00;
            pre_bits_left <= 4'd0;
            pre_jcnt  <= 5'd0;
            ls_pkt    <= 1'b0;
            buf_valid <= 1'b0;
            buf_data  <= 8'h00;
            buf_last  <= 1'b0;
            last_seen <= 1'b0;
            eop_cnt   <= 7'd0;
            tx_hold   <= 8'd0;
        end else begin
            if (tx_hold != 8'd0) tx_hold <= tx_hold - 8'd1;

            // one-byte lookahead buffer for bytes after the TXCMD byte;
            // nothing is accepted after tx_last until T_IDLE
            if (tx_valid && tx_ack && (tx_st != T_IDLE) && !tx_direct_b) begin
                buf_data  <= tx_data;
                buf_last  <= tx_last;
                buf_valid <= 1'b1;
                if (tx_last) last_seen <= 1'b1;
            end

            case (tx_st)
            T_IDLE: begin
                if (tx_valid && tx_ack) begin
                    // byte 0 = TXCMD; the PID byte on the wire is {~PID,PID}
                    tx_byte   <= {~tx_data[3:0], tx_data[3:0]};
                    bits_left <= 4'd8;
                    last_byte <= tx_last;
                    last_seen <= tx_last;
                    tx_ones   <= 3'd0;
                    sync_idx  <= 3'd0;
                    line_k    <= 1'b0;         // start from idle J
                    phase     <= 6'd4;         // first SYNC bit on next clock
                    // if(ls) treats an undriven port (legacy FS TB) as FS
                    if (ls) begin
                        ls_pkt <= 1'b1;
                        tx_st  <= T_PRE;       // link prepends PRE itself
                    end else begin
                        ls_pkt <= 1'b0;
                        tx_st  <= T_SYNC;
                    end
                end
            end

            T_PRE: begin
                // FS SYNC of PRE: 8 bits at 5 clocks/bit
                if (phase == 6'd4) begin
                    phase <= 6'd0;
                    if (sync_idx == 3'd7) begin
                        pre_byte      <= 8'h3C;   // {~C, C}
                        pre_bits_left <= 4'd8;
                        tx_st         <= T_PBITS;
                    end else begin
                        line_k   <= ~line_k;
                        sync_idx <= sync_idx + 3'd1;
                    end
                end else begin
                    phase <= phase + 6'd1;
                end
            end

            T_PBITS: begin
                // PRE PID 0x3C: 8 bits at 5 clocks/bit, no bit stuffing
                if (phase == 6'd4) begin
                    phase <= 6'd0;
                    if (pre_bits_left != 4'd0) begin
                        if (pre_byte[0] == 1'b0) line_k <= ~line_k;
                        pre_byte      <= {1'b0, pre_byte[7:1]};
                        pre_bits_left <= pre_bits_left - 4'd1;
                    end else begin
                        // PID bit7 cell finished: J for exactly 20 clocks
                        tx_st    <= T_PREJ;
                        pre_jcnt <= 5'd0;
                    end
                end else begin
                    phase <= phase + 6'd1;
                end
            end

            T_PREJ: begin
                if (pre_jcnt == 5'd19) begin
                    pre_jcnt <= 5'd0;
                    tx_st    <= T_SYNC;
                    phase    <= 6'd0;      // LS bit 0 starts on this edge
                    sync_idx <= 3'd1;      // bit 0 preset below
                    line_k   <= 1'b1;      // SYNC bit 0 (0) = K from J
                    tx_ones  <= 3'd0;
                end else begin
                    pre_jcnt <= pre_jcnt + 5'd1;
                end
            end

            T_SYNC: begin
                if (phase == ph_last) begin
                    phase <= 6'd0;
                    if (sync_idx == 3'd7) begin
                        // 8th SYNC bit is 1: no NRZI transition
                        tx_st <= T_BITS;
                    end else begin
                        // 0x80 LSB-first: bits 0..6 are 0 -> transitions
                        line_k   <= ~line_k;
                        sync_idx <= sync_idx + 3'd1;
                    end
                end else begin
                    phase <= phase + 6'd1;
                end
            end

            T_BITS: begin
                if (phase == ph_last) begin
                    phase <= 6'd0;
                    if (tx_ones == 3'd6) begin
                        // bit stuffing: insert a 0 after six ones (also before EOP)
                        line_k  <= ~line_k;
                        tx_ones <= 3'd0;
                    end else if (bits_left != 4'd0) begin
                        if (tx_byte[0] == 1'b0) line_k <= ~line_k;
                        tx_ones   <= tx_byte[0] ? (tx_ones + 3'd1) : 3'd0;
                        tx_byte   <= {1'b0, tx_byte[7:1]};
                        bits_left <= bits_left - 4'd1;
                    end else if (last_byte) begin
                        tx_st   <= T_SE0;
                        eop_cnt <= 7'd0;
                    end else if (buf_valid) begin
                        if (buf_data[0] == 1'b0) line_k <= ~line_k;
                        tx_ones   <= buf_data[0] ? (tx_ones + 3'd1) : 3'd0;
                        tx_byte   <= {1'b0, buf_data[7:1]};
                        bits_left <= 4'd7;
                        last_byte <= buf_last;
                        buf_valid <= 1'b0;
                    end else if (tx_direct_b) begin
                        // next byte arrived exactly on the boundary: take it
                        // now without stretching the previous bit
                        if (tx_data[0] == 1'b0) line_k <= ~line_k;
                        tx_ones   <= tx_data[0] ? (tx_ones + 3'd1) : 3'd0;
                        tx_byte   <= {1'b0, tx_data[7:1]};
                        bits_left <= 4'd7;
                        last_byte <= tx_last;
                        if (tx_last) last_seen <= 1'b1;
                    end else begin
                        // next byte unavailable on the byte boundary: the
                        // line cannot be stretched, abort the packet at once
                        // (no tx_done, bus released, 2 bit times idle gap)
                        tx_st     <= T_IDLE;
                        tx_abort  <= 1'b1;
                        last_seen <= 1'b0;
                        last_byte <= 1'b0;
                        buf_valid <= 1'b0;
                        tx_hold   <= ls_pkt ? 8'd80 : 8'd10;
                    end
                end else begin
                    phase <= phase + 6'd1;
                end
            end

            T_SE0: begin
                // EOP: SE0 for 2 bit times = 10 clocks (FS) / 80 clocks (LS)
                if (eop_cnt == (ls_pkt ? 7'd79 : 7'd9)) begin
                    tx_st   <= T_J;
                    eop_cnt <= 7'd0;
                end else begin
                    eop_cnt <= eop_cnt + 7'd1;
                end
            end

            T_J: begin
                // EOP: J for 1 bit time = 5 clocks (FS) / 40 clocks (LS)
                if (eop_cnt == (ls_pkt ? 7'd39 : 7'd4)) begin
                    tx_st     <= T_IDLE;
                    tx_done   <= 1'b1;
                    last_seen <= 1'b0;
                    tx_hold   <= ls_pkt ? 8'd80 : 8'd10; // 2 bit times
                    eop_cnt   <= 7'd0;
                end else begin
                    eop_cnt <= eop_cnt + 7'd1;
                end
            end

            default: tx_st <= T_IDLE;
            endcase
        end
    end

    //========================================================================
    // RX: 5x oversampling DPLL, NRZI decode, destuff, SYNC/PID/CRC checks
    //========================================================================
    localparam [2:0] R_IDLE  = 3'd0,
                     R_SYNC  = 3'd1,
                     R_BYTE  = 3'd2,
                     R_EOPW  = 3'd3,
                     R_DEAD  = 3'd4,
                     R_DEADJ = 3'd5;

    // EOP SE0 detection threshold: USB 2.0 7.1.13.2.1 FS EOP SE0 is 82 ns
    // nominal (~5 clocks at 60 MHz) followed by J.  Use 4 clocks (~67 ns):
    // a 5-clock (or 4-clock shortened) EOP is detected, single-clock SE0
    // glitches are rejected, then R_EOPW requires the SE0 to end in J.
    // LS minimum EOP SE0 is 670 ns (~40 clocks at 60 MHz): use 32 clocks.
    wire [5:0] EOP_SE0_TH  = ls_rx ? 6'd32 : 6'd4;
    // false-start watchdog: max 6 ones between transitions = 30 clocks (FS),
    // + dribble margin = 35 clocks; timeout at 44 clocks (~8.8 bit times).
    // LS: 6 ones = 240 clocks, scaled watchdog = 352 clocks.
    wire [8:0] NOEDGE_TO  = ls_rx ? 9'd352 : 9'd44;
    wire [5:0] SAMP_PH    = ls_rx ? 6'd19 : 6'd1;   // mid-bit sample
    wire [5:0] PH_LAST    = ls_rx ? 6'd39 : 6'd4;   // DPLL free-run wrap
    wire [9:0] EOPW_TO    = ls_rx ? 10'd512 : 10'd64; // stuck SE0 timeout
    wire [13:0] DEAD_TO  = ls_rx ? 14'd8192 : 14'd1024;
    wire [7:0] RX_HOLD_N = ls_rx ? 8'd80 : 8'd10;

    reg [5:0]  ph;           // DPLL phase 0..4 (FS) / 0..39 (LS)
    reg        prev_sk;      // last sampled differential state (1 = J)
    reg        prev_d;       // previous rx_rcv sample (edge detect)
    reg [2:0]  sync_cnt;
    reg [2:0]  rx_ones;
    reg [7:0]  rx_shift;
    reg [2:0]  rx_bitcnt;
    reg        rx_err_f;
    reg        rx_stuff7;    // candidate 7th one (may be trailing dribble)
    reg        rx_got_pid;
    reg [3:0]  rx_pid;
    reg [6:0]  rx_bcnt;      // bytes after PID
    reg [7:0]  tok_b1, tok_b2;
    reg [15:0] crc16_reg;
    reg [5:0]  se0_cnt;
    reg [5:0]  se1_cnt;
    reg        sop_pend;     // one-clock SOP confirmation pending
    reg        se_bad_d;     // SE0/SE1 at the previous clock (all states)
    reg        se_bad_d2;    // SE0/SE1 two clocks ago
    reg [8:0]  noedge_cnt;
    reg [9:0]  eopw_cnt;
    reg [13:0] dead_cnt;
    reg [3:0]  rx_blank;     // blank RX while/after own TX (4 clocks)

    wire r_se0    = ~sdp & ~sdm;
    wire r_se1    =  sdp &  sdm;
    // data stream comes from the differential receiver; resync on every edge
    wire d_edge   = (srcv != prev_d);
    wire rx_samp  = (ph == SAMP_PH) && !d_edge && !r_se0 && !r_se1;
    wire rx_rawbit = (srcv == prev_sk);
    // SE1 transient tolerance: single-ended receivers may both read high for
    // a clock at a differential edge; only a sustained SE1 is an error.
    wire [5:0] SE1_TH = ls_rx ? 6'd32 : 6'd3;
    wire [7:0] rx_shift_next = {rx_rawbit, rx_shift[7:1]};
    wire [15:0] crc16_next = crc16_byte(crc16_reg, rx_shift_next);

    wire pkt_is_data  = (rx_pid == PN_DATA0) || (rx_pid == PN_DATA1);
    wire pkt_is_token = (rx_pid == PN_IN) || (rx_pid == PN_OUT) ||
                        (rx_pid == PN_SETUP) || (rx_pid == PN_SOF);
    wire pkt_is_hs    = (rx_pid == PN_ACK) || (rx_pid == PN_NAK) ||
                        (rx_pid == PN_STALL);
    wire [10:0] tok_field = {tok_b2[2:0], tok_b1};
    wire [4:0]  tok_crc_calc = crc5fn(tok_field);

    // CRC16/USB residue after payload + transmitted CRC bytes
    wire err_crc = pkt_is_data  ? ((rx_bcnt < 7'd2) || (crc16_reg != 16'hB001)) :
                   pkt_is_token ? ((rx_bcnt != 7'd2) ||
                                   (tok_crc_calc != tok_b2[7:3])) :
                   pkt_is_hs    ? (rx_bcnt != 7'd0) : 1'b0;
    // A single trailing raw '1' bit (partial byte of one bit = 1) is the
    // hub dribble / stretched last level before EOP: ignore it.
    wire dribble_tail = (rx_bitcnt == 3'd1) && rx_shift[7];
    wire err_partial  = (rx_bitcnt != 3'd0) && !dribble_tail;
    // six trailing ones with no stuff bit are only tolerated if the partial
    // dribble bit is what made the run six (or as a trailing 7th candidate)
    wire err_ones     = (rx_ones == 3'd6) && !dribble_tail;
    // USB 2.0 7.1.9.1 / UTMI 5.11: the transmitter MUST insert a stuffed 0
    // after six consecutive ones even as the last bit before EOP.  Seven raw
    // ones in a row with no stuffed 0 (rx_stuff7 set before EOP) is a
    // bit-stuff violation and must be rejected.  A legal trailing dribble is
    // only a one-bit stretch of the last transmitted bit (the proper stuffed
    // 0), which arrives as a single trailing raw=1 partial bit after the
    // stuffed 0 and is tolerated by dribble_tail, not by rx_stuff7.  Any bit
    // following the 7th one also sets rx_err_f in the destuff logic below.
    wire rx_final_err = rx_err_f | !rx_got_pid | err_partial | err_ones |
                        err_crc | rx_stuff7;

    assign st_dbg = rx_st;

    always @(posedge clk) begin
        if (rst) begin
            rx_st      <= R_IDLE;
            ph         <= 6'd0;
            prev_k     <= 1'b0;
            prev_sk    <= 1'b1;
            prev_d     <= 1'b0;
            ls_rx      <= 1'b0;
            sync_cnt   <= 3'd0;
            rx_ones    <= 3'd0;
            rx_shift   <= 8'h00;
            rx_bitcnt  <= 3'd0;
            rx_err_f   <= 1'b0;
            rx_stuff7  <= 1'b0;
            rx_got_pid <= 1'b0;
            rx_pid     <= 4'h0;
            rx_bcnt    <= 7'd0;
            tok_b1     <= 8'h00;
            tok_b2     <= 8'h00;
            crc16_reg  <= 16'hFFFF;
            se0_cnt    <= 6'd0;
            se1_cnt    <= 6'd0;
            sop_pend   <= 1'b0;
            se_bad_d   <= 1'b0;
            se_bad_d2  <= 1'b0;
            noedge_cnt <= 9'd0;
            eopw_cnt   <= 10'd0;
            dead_cnt   <= 14'd0;
            rx_blank   <= 4'd0;
            rx_hold    <= 8'd0;
            rx_data    <= 8'h00;
            rx_valid   <= 1'b0;
            rx_end     <= 1'b0;
            rx_err     <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            rx_end   <= 1'b0;

            if (r_jk) prev_k <= r_k;
            prev_d    <= srcv;
            se_bad_d  <= (r_se0 | r_se1);
            se_bad_d2 <= se_bad_d;
            if (rx_hold != 8'd0) rx_hold <= rx_hold - 8'd1;
            if (tx_oe) rx_blank <= 4'd4;
            else if (rx_blank != 4'd0) rx_blank <= rx_blank - 4'd1;

            if (tx_oe || (rx_blank != 4'd0)) begin
                // own TX echo: ignore the lines while driving and for
                // 2 clocks after release (the PHY echo ends with our EOP;
                // prev_k above still tracks J/K levels so after idle J the
                // next real J->K edge is recognized)
                rx_st      <= R_IDLE;
                ph         <= 6'd0;
                sync_cnt   <= 3'd0;
                rx_ones    <= 3'd0;
                rx_shift   <= 8'h00;
                rx_bitcnt  <= 3'd0;
                rx_err_f   <= 1'b0;
                rx_stuff7  <= 1'b0;
                rx_got_pid <= 1'b0;
                rx_bcnt    <= 7'd0;
                rx_pid     <= 4'h0;
                crc16_reg  <= 16'hFFFF;
                se0_cnt    <= 6'd0;
                noedge_cnt <= 9'd0;
                eopw_cnt   <= 10'd0;
                dead_cnt   <= 14'd0;
                prev_sk    <= 1'b1;
                sop_pend   <= 1'b0;
                rx_err     <= 1'b0;
            end else begin
                case (rx_st)
                R_IDLE: begin
                    se0_cnt    <= 6'd0;
                    se1_cnt    <= 6'd0;
                    noedge_cnt <= 9'd0;
                    eopw_cnt   <= 10'd0;
                    dead_cnt   <= 14'd0;
                    if (!sop_pend) begin
                        // candidate idle J -> K edge on the differential
                        // receiver; confirmed one clock later so a J -> SE0
                        // pulse (unplug / false EOP) or a one-clock rx_rcv
                        // glitch does not start a packet
                        if (!srcv && prev_d)
                            sop_pend <= 1'b1;
                    end else begin
                        sop_pend <= 1'b0;
                        if (srcv) begin
                            // back to idle J: not a packet
                        end else if ((se_bad_d2 & se_bad_d) |
                                     (se_bad_d & (r_se0 | r_se1))) begin
                            // two consecutive SE0/SE1 clocks in the window
                            // around the edge (any skew of rx_rcv vs the
                            // single-ended pair): line pulse, not a SYNC
                        end else begin
                            rx_st      <= R_SYNC;
                            // entry is one clock later than the direct edge:
                            // phase 1 is the normal DPLL phase on this cycle
                            ph         <= 6'd1;
                            // speed of the response = speed of the last
                            // packet we transmitted (latched at TXCMD accept)
                            ls_rx <= ls_pkt;
                            sync_cnt   <= 3'd0;
                            rx_ones    <= 3'd0;
                            rx_shift   <= 8'h00;
                            rx_bitcnt  <= 3'd0;
                            rx_err_f   <= 1'b0;
                            rx_stuff7  <= 1'b0;
                            rx_got_pid <= 1'b0;
                            rx_bcnt    <= 7'd0;
                            rx_pid     <= 4'h0;
                            crc16_reg  <= 16'hFFFF;
                            prev_sk    <= 1'b1;      // idle J
                            rx_err     <= 1'b0;
                        end
                    end
                end

                R_SYNC, R_BYTE: begin
                    // DPLL and transition watchdog run on the differential
                    // data stream even through one-clock single-ended
                    // transients (SE0/SE1 at edges): resync on every
                    // differential transition, free-run between transitions.
                    // Watchdog: no transition for too long (false start /
                    // noise).  Max legal run is six ones (FS 30, LS 240
                    // clocks); timeout FS 44 / LS 352.
                    if (d_edge) begin
                        noedge_cnt <= 9'd0;
                    end else if (noedge_cnt != (NOEDGE_TO - 9'd1)) begin
                        noedge_cnt <= noedge_cnt + 9'd1;
                    end
                    if (d_edge)              ph <= 6'd0;
                    else if (ph == PH_LAST)  ph <= 6'd0;
                    else                     ph <= ph + 6'd1;

                    if (rx_st == R_SYNC && !rx_got_pid &&
                        (r_se0 | r_se1) && se_bad_d) begin
                        // two consecutive SE0/SE1 clocks before any SYNC bit
                        // was accepted: an idle line pulse (possibly skewed
                        // against rx_rcv), not a packet start -> stay silent
                        rx_st    <= R_IDLE;
                        se0_cnt  <= 6'd0;
                        se1_cnt  <= 6'd0;
                        sop_pend <= 1'b0;
                    end else if (r_se0) begin
                        // SE0 runs: EOP when it lasts EOP_SE0_TH clocks; a
                        // short SE0 is a receiver transient at an edge and
                        // does not disturb the differential data path.
                        se1_cnt <= 6'd0;
                        if (se0_cnt >= (EOP_SE0_TH - 6'd1)) begin
                            rx_st    <= R_EOPW;  // wait for the ending J
                            eopw_cnt <= 10'd0;
                            se0_cnt  <= 6'd0;
                            noedge_cnt <= 9'd0;
                        end else begin
                            se0_cnt <= se0_cnt + 6'd1;
                        end
                    end else if (r_se1) begin
                        // illegal single-ended one; short SE1 is a receiver
                        // transient at a differential edge, sustained SE1
                        // aborts the packet
                        se0_cnt <= 6'd0;
                        if (se1_cnt >= (SE1_TH - 6'd1)) begin
                            rx_end    <= 1'b1;
                            rx_err    <= 1'b1;
                            rx_hold   <= RX_HOLD_N;
                            rx_st     <= R_DEAD;
                            dead_cnt  <= 14'd0;
                            se1_cnt   <= 6'd0;
                        end else begin
                            se1_cnt <= se1_cnt + 6'd1;
                        end
                    end else begin
                        se0_cnt <= 6'd0;
                        se1_cnt <= 6'd0;

                        if (!d_edge && (noedge_cnt == (NOEDGE_TO - 9'd1))) begin
                            rx_end     <= 1'b1;
                            rx_err     <= 1'b1;
                            rx_hold    <= RX_HOLD_N;
                            rx_st      <= R_IDLE;
                            noedge_cnt <= 9'd0;
                        end else if (rx_samp && (noedge_cnt != (NOEDGE_TO - 9'd1))) begin
                            prev_sk <= srcv;
                            if (rx_st == R_SYNC) begin
                                if (rx_rawbit != (sync_cnt == 3'd7))
                                    rx_err_f <= 1'b1;
                                if (sync_cnt == 3'd7) begin
                                    rx_st     <= R_BYTE;
                                    rx_ones   <= 3'd0;
                                    rx_bitcnt <= 3'd0;
                                    rx_shift  <= 8'h00;
                                end else begin
                                    sync_cnt <= sync_cnt + 3'd1;
                                end
                            end else begin
                                // destuff + byte assembly LSB first
                                if (rx_ones == 3'd6) begin
                                    if (rx_rawbit) begin
                                        // 7th one: stuff violation, unless
                                        // this is the last bit before EOP
                                        if (rx_stuff7) rx_err_f <= 1'b1;
                                        else           rx_stuff7 <= 1'b1;
                                    end else if (rx_stuff7) begin
                                        rx_err_f  <= 1'b1;
                                        rx_stuff7 <= 1'b0;
                                    end
                                    rx_ones <= 3'd0;
                                end else begin
                                    if (rx_stuff7) begin
                                        // a bit followed the 7th one: real
                                        // mid-packet stuff violation
                                        rx_err_f  <= 1'b1;
                                        rx_stuff7 <= 1'b0;
                                    end
                                    rx_ones <= rx_rawbit ?
                                               (rx_ones + 3'd1) : 3'd0;
                                    if (rx_bitcnt == 3'd7) begin
                                        rx_bitcnt <= 3'd0;
                                        rx_shift  <= 8'h00;
                                        rx_data   <= rx_shift_next;
                                        rx_valid  <= 1'b1;
                                        if (!rx_got_pid) begin
                                            rx_got_pid <= 1'b1;
                                            rx_pid     <= rx_shift_next[3:0];
                                            if (rx_shift_next[7:4] !=
                                                ~rx_shift_next[3:0])
                                                rx_err_f <= 1'b1;
                                            crc16_reg <= 16'hFFFF;
                                            rx_bcnt   <= 7'd0;
                                        end else begin
                                            if (rx_bcnt == 7'd0)
                                                tok_b1 <= rx_shift_next;
                                            if (rx_bcnt == 7'd1)
                                                tok_b2 <= rx_shift_next;
                                            rx_bcnt <= rx_bcnt + 7'd1;
                                            if (pkt_is_data)
                                                crc16_reg <= crc16_next;
                                        end
                                    end else begin
                                        rx_shift  <= rx_shift_next;
                                        rx_bitcnt <= rx_bitcnt + 3'd1;
                                    end
                                end
                            end
                        end
                    end
                end

                R_EOPW: begin
                    // EOP completed: SE0 must end with J, then packet ends
                    // (synchronised levels, aligned with the SE0 run count; a
                    // short SE1 from the single-ended receivers at the SE0->J
                    // edge is tolerated, a K terminator is always an error)
                    if (s_j) begin
                        rx_end   <= 1'b1;
                        rx_err   <= rx_final_err;
                        rx_hold  <= RX_HOLD_N;   // 2 bit times before own TX
                        rx_st    <= R_IDLE;
                        eopw_cnt <= 10'd0;
                        se0_cnt  <= 6'd0;
                        se1_cnt  <= 6'd0;
                    end else if (s_k) begin
                        // SE0 ended in K, not J: illegal EOP
                        rx_end   <= 1'b1;
                        rx_err   <= 1'b1;
                        rx_hold  <= RX_HOLD_N;
                        rx_st    <= R_IDLE;
                        eopw_cnt <= 10'd0;
                        se1_cnt  <= 6'd0;
                    end else if (r_se1) begin
                        // SE1 transient at the EOP terminator: tolerate short,
                        // error on a sustained single-ended one
                        if (se1_cnt >= (SE1_TH - 6'd1)) begin
                            rx_end   <= 1'b1;
                            rx_err   <= 1'b1;
                            rx_hold  <= RX_HOLD_N;
                            rx_st    <= R_IDLE;
                            eopw_cnt <= 10'd0;
                            se1_cnt  <= 6'd0;
                        end else begin
                            se1_cnt <= se1_cnt + 6'd1;
                        end
                    end else begin
                        // SE0 continues (or a short SE0 glitch at the J edge):
                        // count towards the stuck-SE0 / bus-reset timeout
                        se1_cnt <= 6'd0;
                        if (eopw_cnt == (EOPW_TO - 10'd1)) begin
                            // > 64 (FS) / 512 (LS) clocks SE0: bus reset / stuck
                            rx_end   <= 1'b1;
                            rx_err   <= 1'b1;
                            rx_hold  <= RX_HOLD_N;
                            rx_st    <= R_IDLE;
                            eopw_cnt <= 10'd0;
                        end else begin
                            eopw_cnt <= eopw_cnt + 10'd1;
                        end
                    end
                end

                R_DEAD: begin
                    // swallow the rest of a corrupted packet up to its EOP
                    if (r_se0) begin
                        dead_cnt <= 14'd0;
                        if (se0_cnt >= (EOP_SE0_TH - 6'd1)) begin
                            rx_st   <= R_DEADJ;
                            se0_cnt <= 6'd0;
                        end else begin
                            se0_cnt <= se0_cnt + 6'd1;
                        end
                    end else begin
                        se0_cnt <= 6'd0;
                        if (dead_cnt == (DEAD_TO - 14'd1)) begin
                            rx_st    <= R_IDLE;
                            rx_hold  <= RX_HOLD_N;
                            dead_cnt <= 14'd0;
                        end else dead_cnt <= dead_cnt + 14'd1;
                    end
                end

                R_DEADJ: begin
                    if (s_j) begin
                        rx_st    <= R_IDLE;
                        rx_hold  <= RX_HOLD_N;
                        dead_cnt <= 14'd0;
                    end else if (dead_cnt == (DEAD_TO - 14'd1)) begin
                        rx_st    <= R_IDLE;
                        rx_hold  <= RX_HOLD_N;
                        dead_cnt <= 14'd0;
                    end else dead_cnt <= dead_cnt + 14'd1;
                end

                default: begin
                    rx_st   <= R_IDLE;
                    rx_hold <= RX_HOLD_N;
                end
                endcase
            end
        end
    end

endmodule

`default_nettype wire
