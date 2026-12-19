`default_nettype none
//============================================================================
// usb_sie.v -- USB 1.1 host transaction engine on top of ulpi_link /
//              ser_fs_link.
//
// One transaction per command:
//   SETUP/OUT : TOKEN -> DATA packet -> wait ACK/NAK/STALL
//   IN        : TOKEN -> wait DATA -> ACK (or NAK/STALL)
//   SOF       : TOKEN only
//
// For a low-speed transaction (ls=1) the serial link prepends the FS PRE
// before every packet itself (token, data, ACK); this module never sends a
// separate PRE packet.  (For the ULPI path ls is always 0: the PHY inserts
// the preamble when needed.)
//
// ls contract: the host must drive ls correctly at transaction start (start
// pulse in S_IDLE) and when each packet TXCMD of the transaction is accepted
// by the link (token, DATA, ACK); SOF is always FS (ls=0).  usb_sie latches
// ls_q at start and uses it for the RX-wait timeout (FS 2047 / LS 16383), so
// ls may change after the token TX done without shortening the LS timeout.
// The serial link latches the packet speed per TXCMD and uses the last
// transmitted packet's speed to decode the device response, so ls may also
// change after tx_done without affecting link RX.
//
// The PHY does NRZI/bit stuffing and CRC checking; the link does not generate
// CRCs, so this module builds token CRC5 and data CRC16 itself.
// Packet bytes presented to the link: byte 0 = TXCMD 0x40|PID[3:0].
//============================================================================

module usb_sie (
    input  wire        clk,
    input  wire        rst,

    // ---- command ----
    input  wire        start,
    input  wire [1:0]  kind,          // 0=SETUP 1=OUT 2=IN 3=SOF
    input  wire [6:0]  dev_addr,
    input  wire [3:0]  ep,
    input  wire        data1,
    input  wire [10:0] frame,
    input  wire        ls,
    input  wire [63:0] out_buf,       // payload, byte 0 in [7:0]
    input  wire [3:0]  out_len,

    // ---- result ----
    output reg         busy,
    output reg         done,
    output reg  [1:0]  result,        // 0=ok 1=nak 2=stall 3=timeout/error
    output reg  [7:0]  rx_pid,
    output reg  [3:0]  rx_len,        // legacy: payload length saturated to 4 bits
    output reg  [6:0]  rx_len7,       // full payload length (0 for ZLP), valid on rx_end
    output wire        rx_stream_valid, // 1-clock pulse per byte after PID (payload+CRC)
    output wire [7:0]  rx_stream_data,  // rx_data in the same clock
    output reg  [63:0] in_buf,

    // ---- link transmit ----
    output wire [7:0]  tx_data,
    output wire        tx_valid,
    output wire        tx_last,
    input  wire        tx_ack,
    input  wire        tx_done,
    input  wire        tx_abort,

    // ---- link receive ----
    input  wire [7:0]  rx_data,
    input  wire        rx_valid,
    input  wire        rx_end,
    input  wire        rx_err,
    output wire [2:0]  st_dbg          // debug: current FSM state
);

    localparam [3:0] PN_SETUP = 4'hD,      // ULPI TXCMD 0x4D (SETUP), NOT 0x44
                     PN_OUT   = 4'h1,
                     PN_IN    = 4'h9,
                     PN_SOF   = 4'h5,
                     PN_DATA0 = 4'h3,
                     PN_DATA1 = 4'hB,
                     PN_ACK   = 4'h2,
                     PN_NAK   = 4'hA,
                     PN_STALL = 4'hE,
                     PN_PRE   = 4'hC;

    localparam [1:0] K_SETUP = 2'd0,
                     K_OUT   = 2'd1,
                     K_IN    = 2'd2,
                     K_SOF   = 2'd3;

    // ------------------------------------------------------------ CRC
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

    function [15:0] crc16fn;
        input [63:0] d;
        input [3:0]  len;
        integer i, b;
        reg [15:0] c;
        reg [7:0]  by;
        begin
            c = 16'hFFFF;
            for (i = 0; i < 8; i = i + 1) begin
                if (i < len) begin
                    by = d[8*i +: 8];
                    for (b = 0; b < 8; b = b + 1)
                        c = (c[0] ^ by[b]) ? ((c >> 1) ^ 16'hA001) : (c >> 1);
                end
            end
            crc16fn = ~c;
        end
    endfunction

    wire [10:0] tok_field = (kind == K_SOF) ? frame : {ep, dev_addr};
    wire [4:0]  tok_crc   = crc5fn(tok_field);
    wire [3:0]  tok_pn    = (kind == K_SOF)   ? PN_SOF   :
                            (kind == K_SETUP) ? PN_SETUP :
                            (kind == K_IN)    ? PN_IN    : PN_OUT;
    wire [15:0] d_crc     = crc16fn(out_buf, out_len);

    // ------------------------------------------------------------ packet buffer
    reg [7:0] pkt [0:10];
    reg [3:0] plen;
    reg [3:0] pidx;
    reg [7:0] pkt_byte;

    always @(*) begin
        case (pidx)
            4'd0: pkt_byte = pkt[0];
            4'd1: pkt_byte = pkt[1];
            4'd2: pkt_byte = pkt[2];
            4'd3: pkt_byte = pkt[3];
            4'd4: pkt_byte = pkt[4];
            4'd5: pkt_byte = pkt[5];
            4'd6: pkt_byte = pkt[6];
            4'd7: pkt_byte = pkt[7];
            4'd8: pkt_byte = pkt[8];
            4'd9: pkt_byte = pkt[9];
            4'd10: pkt_byte = pkt[10];
            default: pkt_byte = 8'h00;
        endcase
    end

    assign tx_data  = pkt_byte;
    assign tx_valid = busy & (pidx < plen);
    assign tx_last  = (pidx == (plen - 4'd1));

    // ------------------------------------------------------------ FSM
    localparam [2:0]
        S_IDLE  = 3'd0,
        S_PRE   = 3'd1,
        S_TOKEN = 3'd2,
        S_DATA  = 3'd3,
        S_ACKW  = 3'd4,
        S_RXW   = 3'd5,
        S_HSA   = 3'd6,
        S_FIN   = 3'd7;

    reg [2:0]  st;
    reg        ls_q;                   // transaction speed latched at start
    reg [13:0] to_cnt;                 // RX-wait timeout: FS 2047 / LS 16383
    // RX-wait timeout: S_RXW (DATA packet) uses the full 14-bit timeout
    // (16383 clocks) at both speeds: a 64-byte FS DATA packet with bit
    // stuffing is ~2900-3200 clocks and must not time out before EOP.
    // S_ACKW (handshake) keeps the FS 11-bit 2047-clock timeout (T9 late
    // ACK 3000 -> timeout) and uses 16383 for LS.
    wire       to_exp = ((st == S_RXW) || ls_q) ? (&to_cnt) : (&to_cnt[10:0]);
    reg [13:0] txto;                   // TX-phase watchdog (token/data packet)
    wire       txto_exp = (txto == 14'h3FFF);
    reg [13:0] hsato;                  // handshake watchdog: PHY may hold DIR
    wire       hsato_exp = (hsato == 14'h3FFF);

    assign st_dbg = st;

    reg [6:0]  rxcnt;                  // bytes after SYNC (PID + payload + CRC)
    wire [6:0] rx_plen = (rxcnt >= 7'd3) ? (rxcnt - 7'd3) : 7'd0;
    reg        rx_seen;                // rx_valid accepted in this wait state
    reg [7:0]  in_b [0:7];
    integer    k;

    // Byte stream after the PID (payload + CRC) for control-read buffers.
    // rx_valid/rx_data are registered in the link, so the combinational
    // outputs below are 1 clock per byte and aligned with the rcvcnt below.
    assign rx_stream_valid = rx_valid && (st == S_RXW) && (rxcnt != 7'd0);
    assign rx_stream_data  = rx_data;

    task load_pkt1;                   // one-byte packet from pkt[0]
        begin pidx <= 4'd0; plen <= 4'd1; end
    endtask

    task load_token;
        begin
            pkt[0] <= 8'h40 | {4'h0, tok_pn};
            pkt[1] <= tok_field[7:0];
            pkt[2] <= {tok_crc, tok_field[10:8]};
            plen   <= 4'd3;
            pidx   <= 4'd0;
        end
    endtask

    task load_data;
        begin
            pkt[0]  <= 8'h40 | {4'h0, data1 ? PN_DATA1 : PN_DATA0};
            pkt[1]  <= out_buf[7:0];
            pkt[2]  <= out_buf[15:8];
            pkt[3]  <= out_buf[23:16];
            pkt[4]  <= out_buf[31:24];
            pkt[5]  <= out_buf[39:32];
            pkt[6]  <= out_buf[47:40];
            pkt[7]  <= out_buf[55:48];
            pkt[8]  <= out_buf[63:56];
            // CRC goes right after the payload, not after the full 8-byte slot
            case (out_len)
            4'd0: begin pkt[1] <= d_crc[7:0]; pkt[2] <= d_crc[15:8]; end // ZLP: CRC16 of empty payload (0x0000)
            4'd1: begin pkt[2]  <= d_crc[7:0]; pkt[3]  <= d_crc[15:8]; end
            4'd2: begin pkt[3]  <= d_crc[7:0]; pkt[4]  <= d_crc[15:8]; end
            4'd3: begin pkt[4]  <= d_crc[7:0]; pkt[5]  <= d_crc[15:8]; end
            4'd4: begin pkt[5]  <= d_crc[7:0]; pkt[6]  <= d_crc[15:8]; end
            4'd5: begin pkt[6]  <= d_crc[7:0]; pkt[7]  <= d_crc[15:8]; end
            4'd6: begin pkt[7]  <= d_crc[7:0]; pkt[8]  <= d_crc[15:8]; end
            4'd7: begin pkt[8]  <= d_crc[7:0]; pkt[9]  <= d_crc[15:8]; end
            4'd8: begin pkt[9]  <= d_crc[7:0]; pkt[10] <= d_crc[15:8]; end
            default: begin pkt[9] <= d_crc[7:0]; pkt[10] <= d_crc[15:8]; end
            endcase
            plen    <= out_len + 4'd3;
            pidx    <= 4'd0;
        end
    endtask

    always @(*) begin
        // mask bytes beyond the received payload length: the byte at rxcnt=8
        // can be the first CRC byte of a 7-byte payload, and in_b[] keeps
        // stale data between transactions.  in_buf must be zero past rx_len.
        in_buf = 64'd0;
        if (rx_len > 4'd0) in_buf[7:0]   = in_b[0];
        if (rx_len > 4'd1) in_buf[15:8]  = in_b[1];
        if (rx_len > 4'd2) in_buf[23:16] = in_b[2];
        if (rx_len > 4'd3) in_buf[31:24] = in_b[3];
        if (rx_len > 4'd4) in_buf[39:32] = in_b[4];
        if (rx_len > 4'd5) in_buf[47:40] = in_b[5];
        if (rx_len > 4'd6) in_buf[55:48] = in_b[6];
        if (rx_len > 4'd7) in_buf[63:56] = in_b[7];
    end

    always @(posedge clk) begin
        if (rst) begin
            st     <= S_IDLE;
            busy   <= 1'b0;
            done   <= 1'b0;
            result <= 2'd3;
            rx_pid <= 8'h00;
            rx_len <= 4'd0;
            rx_len7 <= 7'd0;
            plen   <= 4'd0;
            pidx   <= 4'd0;
            rxcnt  <= 7'd0;
            rx_seen<= 1'b0;
            ls_q   <= 1'b0;
            to_cnt <= 14'd0;
            txto   <= 14'd0;
            hsato  <= 14'd0;
            for (k = 0; k < 8; k = k + 1) in_b[k] <= 8'h00;
        end else begin
            done <= 1'b0;

            if (tx_ack && tx_valid)
                pidx <= pidx + 4'd1;

            // Only accept bytes while waiting for a response (DATA in S_RXW,
            // ACK/NAK/STALL in S_ACKW).  Bytes of a late handshake from the
            // previous transaction that arrive while the next token/data is
            // still being transmitted must not corrupt rx_pid/rxcnt.
            if (rx_valid && ((st == S_RXW) || (st == S_ACKW))) begin
                if (rxcnt == 7'd0)
                    rx_pid <= rx_data;
                else if (rxcnt <= 7'd8)   // payload bytes 1..8 -> in_b[0..7]; rest is CRC
                    in_b[rxcnt[3:0] - 4'd1] <= rx_data;
                if (rxcnt != 7'd127)
                    rxcnt <= rxcnt + 7'd1;
                rx_seen <= 1'b1;
            end

            if ((st == S_ACKW) || (st == S_RXW)) begin
                if (!to_exp) to_cnt <= to_cnt + 14'd1;
            end else
                to_cnt <= 14'd0;

            if ((st == S_TOKEN) || (st == S_DATA)) begin
                if (!txto_exp) txto <= txto + 14'd1;
            end else
                txto <= 14'd0;

            case (st)
            S_IDLE: begin
                busy <= 1'b0;
                if (start) begin
                    busy  <= 1'b1;
                    ls_q  <= ls;          // latch transaction speed for timeout
                    rxcnt <= 7'd0;
                    rx_pid <= 8'h00;
                    rx_seen <= 1'b0;
                    // The link prepends PRE itself for every packet of an LS
                    // transaction (token, DATA, ACK); never send PRE here.
                    // SOF is always FS: the host drives link ls=0 for SOF.
                    load_token;
                    st <= S_TOKEN;
                end
            end

            S_PRE: begin
                // legacy unreachable state (kept for state encoding)
                load_token;
                st <= S_TOKEN;
            end

            S_TOKEN: if (tx_done || tx_abort) begin
                if (tx_abort) begin
                    result <= 2'd3;
                    st     <= S_FIN;
                end else if (kind == K_IN) begin
                    rxcnt   <= 7'd0;       // only bytes of the new response
                    rx_pid  <= 8'h00;
                    rx_seen <= 1'b0;
                    st <= S_RXW;
                end else if (kind == K_SOF) begin
                    result <= 2'd0;
                    st     <= S_FIN;
                end else begin
                    load_data;
                    st <= S_DATA;
                end
            end else if (txto_exp) begin
                result <= 2'd3;
                st     <= S_FIN;
            end

            S_DATA: if (tx_done || tx_abort) begin
                if (tx_abort) begin
                    result <= 2'd3;
                    st     <= S_FIN;
                end else begin
                    rxcnt   <= 7'd0;       // only bytes of the new handshake
                    rx_pid  <= 8'h00;
                    rx_seen <= 1'b0;
                    st <= S_ACKW;
                end
            end else if (txto_exp) begin
                result <= 2'd3;
                st     <= S_FIN;
            end

            S_ACKW: if (rx_end && rx_seen) begin
                case (rx_pid[3:0])
                    PN_ACK:   result <= rx_err ? 2'd3 : 2'd0;
                    PN_NAK:   result <= rx_err ? 2'd3 : 2'd1;
                    PN_STALL: result <= rx_err ? 2'd3 : 2'd2;
                    default:  result <= 2'd3;
                endcase
                st <= S_FIN;
            end else if (to_exp) begin
                result <= 2'd3;
                st     <= S_FIN;
            end

            S_RXW: if (rx_end && rx_seen) begin
                case (rx_pid[3:0])
                    PN_DATA0, PN_DATA1: begin
                        if (rx_err) begin
                            result <= 2'd3;
                            st     <= S_FIN;
                        end else begin
                            rx_len7 <= rx_plen;
                            rx_len  <= (rx_plen > 7'd15) ? 4'hF : rx_plen[3:0];
                            pkt[0] <= 8'h40 | {4'h0, PN_ACK};
                            load_pkt1;
                            hsato  <= 14'd0;
                            st <= S_HSA;
                        end
                    end
                    PN_NAK: begin
                        result <= rx_err ? 2'd3 : 2'd1;
                        st     <= S_FIN;
                    end
                    PN_STALL: begin
                        result <= rx_err ? 2'd3 : 2'd2;
                        st     <= S_FIN;
                    end
                    default: begin
                        result <= 2'd3;
                        st     <= S_FIN;
                    end
                endcase
            end else if (to_exp) begin
                result <= 2'd3;
                st     <= S_FIN;
            end

            S_HSA: begin
                // The PHY can hold DIR and never start the ACK: without this
                // watchdog neither tx_done nor tx_abort ever arrives and the
                // sequencer would wait forever for ctl_err.
                if (!hsato_exp) hsato <= hsato + 14'd1;
                if (tx_done || tx_abort) begin
                    result <= tx_abort ? 2'd3 : 2'd0;
                    st     <= S_FIN;
                end else if (hsato_exp) begin
                    result <= 2'd3;
                    st     <= S_FIN;
                end
            end

            S_FIN: begin
                done <= 1'b1;
                busy <= 1'b0;
                st   <= S_IDLE;
            end

            default: st <= S_IDLE;
            endcase
        end
    end

endmodule

`default_nettype wire

