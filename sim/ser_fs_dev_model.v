`timescale 1ns/1ps
`default_nettype none
//============================================================================
// ser_fs_dev_model.v -- bit-level Full-Speed HID boot keyboard device model
//                       for usb_host_ser + ser_fs_link (simulation only).
//
// Independent encoder/decoder written for this bench (not derived from
// ser_fs_link / ser_fs_phy_model): NRZI, SYNC, bit stuffing, EOP, CRC5 and
// CRC16 are implemented here from the USB 2.0 spec.
//
// Inputs  : host side levels (host_tx_en / host_tx_dp / host_tx_dm), one
//           bit = 5 clocks at 60 MHz.  Decoder is blanked while the host is
//           not driving; EOP is SE0 on the host lines, a long SE0 (>64
//           clocks) is a bus reset.
// Outputs : dev_tx_en / dev_tx_dp / dev_tx_dm.  The bench resolves the bus:
//           host_tx_en -> host levels, else dev_tx_en -> device levels,
//           else idle J (DP=1, DM=0).
//
// Behaviour:
//   SETUP + 8-byte DATA0 -> ACK, parses bmRequestType/bRequest/wValue/
//       wIndex/wLength (kept in last_setup and setup_log[])
//   IN EP0               -> DATA1 ZLP (0x4B + CRC 00 00); pending
//       SET_ADDRESS is applied when the status ZLP is sent
//   OUT EP0 (SET_REPORT, 1 byte) -> ACK, stores the LED byte
//   IN EP1               -> queued 8-byte report (DATA0/DATA1 toggle) when
//       available, NAK when empty; retransmits until the host ACKs, the ACK
//       commits (pops) the report and flips the toggle.  skip_next_in makes
//       the device ignore one EP1 IN (no response at all).
//   SOF                  -> ignored
// Responses start >= 10 clocks after the host EOP and never while the host
// is driving.
//============================================================================

module ser_fs_dev_model (
    input  wire clk,
    input  wire host_tx_en,
    input  wire host_tx_dp,
    input  wire host_tx_dm,
    output reg  dev_tx_en,
    output reg  dev_tx_dp,
    output reg  dev_tx_dm
);

    // ------------------------------------------------------------ CRC (own)
    function [4:0] crc5_of;
        input [10:0] v;
        integer n;
        reg [4:0] r;
        reg fb;
        begin
            r = 5'b11111;
            for (n = 0; n < 11; n = n + 1) begin
                fb = r[0] ^ v[n];
                r  = {1'b0, r[4:1]};
                if (fb) r = r ^ 5'b10100;
            end
            crc5_of = ~r;
        end
    endfunction

    function [15:0] crc16_of;
        input [127:0] data;
        input [7:0]   nbytes;
        integer n, k;
        reg [15:0] r;
        reg [7:0]  by;
        begin
            r = 16'hFFFF;
            for (n = 0; n < 16; n = n + 1) begin
                if (n < nbytes) begin
                    by = data[8*n +: 8];
                    for (k = 0; k < 8; k = k + 1) begin
                        if (r[0] ^ by[k])
                            r = {1'b0, r[15:1]} ^ 16'hA001;
                        else
                            r = {1'b0, r[15:1]};
                    end
                end
            end
            crc16_of = ~r;
        end
    endfunction

    // ------------------------------------------------------------ device state
    reg [6:0]  addr;
    reg        configured;
    reg [7:0]  proto;
    reg [7:0]  led;
    reg [63:0] last_setup;
    integer    reports_sent;
    integer    bad_pkts;
    // extra observability for the bench
    reg [63:0] setup_log [0:15];
    integer    setups;
    integer    ep1_polls;
    integer    ep1_naks;
    reg        proto_seen;
    reg        led_seen;
    reg        cfg_on;
    reg        skip_next_in;
    // SOF logging
    integer    sof_count;
    reg [10:0] last_sof_frame;
    reg [10:0] sof_frames [0:15];

    // report queue (with per-report length for rx_len tests)
    reg [63:0] q_data [0:7];
    reg [3:0]  q_len  [0:7];
    integer    q_head, q_tail, q_cnt;

    // control-transfer bookkeeping
    reg        addr_pend_v;
    reg [6:0]  addr_pend;
    reg        expect_out;
    reg        zlp_await_ack;

    // token state
    reg        tok_vld;
    reg [3:0]  tok_pid;
    reg [6:0]  tok_addr;
    reg [3:0]  tok_ep;

    // EP1 toggle / pending report
    reg        ep_tog;
    reg        await_ack;
    reg [63:0] pending_rep;
    reg [3:0]  pending_len;

    task queue_report_len;
        input [63:0] rep;
        input [3:0]  len;
        begin
            if (q_cnt < 8) begin
                q_data[q_tail] = rep;
                q_len[q_tail]  = len;
                q_tail = (q_tail + 1) & 7;
                q_cnt  = q_cnt + 1;
            end
        end
    endtask

    task queue_report;
        input [63:0] rep;
        begin
            queue_report_len(rep, 4'd8);
        end
    endtask

    // ------------------------------------------------------------ decoder
    reg        rx_active;
    reg        rx_eop_wait;
    reg [4:0]  eop_len;
    reg        prev_j;
    reg [2:0]  dec_phase;
    reg        prev_samp_k;
    reg [3:0]  sync_i;
    reg [2:0]  rx_ones;
    reg [7:0]  rx_shift;
    reg [2:0]  rx_bitpos;
    reg [7:0]  rx_buf [0:15];
    reg [4:0]  rx_byte_cnt;
    reg        rx_err_f;
    reg [15:0] se0_cnt;
    reg        se0_rst_sent;

    reg [3:0]  pkt_seq;
    reg [7:0]  rx_pkt_n;
    reg        rx_pkt_err;
    reg [3:0]  rst_seq;

    wire lv_j   =  host_tx_dp & ~host_tx_dm;
    wire lv_k   = ~host_tx_dp &  host_tx_dm;
    wire lv_se0 = ~host_tx_dp & ~host_tx_dm;
    wire rawbit = (lv_k == prev_samp_k);

    integer di;

    always @(posedge clk) begin
        if (!host_tx_en) begin
            // host stopped driving mid-packet -> bad packet
            if (rx_active || rx_eop_wait) begin
                rx_pkt_n   <= {3'd0, rx_byte_cnt};
                rx_pkt_err <= 1'b1;
                pkt_seq    <= pkt_seq + 4'd1;
            end
            rx_active    <= 1'b0;
            rx_eop_wait  <= 1'b0;
            prev_j       <= 1'b1;
            se0_cnt      <= 16'd0;
            se0_rst_sent <= 1'b0;
        end else begin
            // long SE0 = bus reset (150 clocks = 2.5 us @60 MHz)
            if (lv_se0) begin
                if (se0_cnt != 16'hFFFF) se0_cnt <= se0_cnt + 16'd1;
                if (se0_cnt == 16'd149 && !se0_rst_sent) begin
                    se0_rst_sent <= 1'b1;
                    rst_seq      <= rst_seq + 4'd1;
                end
            end else begin
                se0_cnt <= 16'd0;
            end

            if (rx_eop_wait) begin
                if (lv_se0) begin
                    if (eop_len != 5'd31) eop_len <= eop_len + 5'd1;
                end else begin
                    // valid EOP = SE0 >= 4 clocks, ending in J
                    rx_pkt_n    <= {3'd0, rx_byte_cnt};
                    rx_pkt_err  <= ((eop_len < 5'd4) || !lv_j) ? 1'b1 :
                                   (rx_err_f | (rx_bitpos != 3'd0));
                    pkt_seq     <= pkt_seq + 4'd1;
                    rx_eop_wait <= 1'b0;
                    prev_j      <= lv_j;
                end
            end else if (rx_active) begin
                if (lv_se0) begin
                    // start of host EOP: verify width and J terminator
                    rx_active   <= 1'b0;
                    rx_eop_wait <= 1'b1;
                    eop_len     <= 5'd1;       // this clock is the first SE0
                end else if (dec_phase == 3'd0) begin
                    dec_phase   <= 3'd4;
                    prev_samp_k <= lv_k;
                    if (sync_i < 4'd8) begin
                        if (rawbit != (sync_i == 4'd7))
                            rx_err_f <= 1'b1;
                        sync_i <= sync_i + 4'd1;
                    end else if (rx_ones == 3'd6) begin
                        // stuffed bit must be a 0 (transition)
                        if (rawbit != 1'b0) rx_err_f <= 1'b1;
                        rx_ones <= 3'd0;
                    end else begin
                        rx_ones <= rawbit ? (rx_ones + 3'd1) : 3'd0;
                        if (rx_bitpos == 3'd7) begin
                            rx_bitpos <= 3'd0;
                            if (rx_byte_cnt < 5'd16) begin
                                rx_buf[rx_byte_cnt] <= {rawbit, rx_shift[7:1]};
                                rx_byte_cnt <= rx_byte_cnt + 5'd1;
                            end else begin
                                rx_err_f <= 1'b1;
                            end
                            rx_shift <= 8'h00;
                        end else begin
                            rx_shift  <= {rawbit, rx_shift[7:1]};
                            rx_bitpos <= rx_bitpos + 3'd1;
                        end
                    end
                end else begin
                    dec_phase <= dec_phase - 3'd1;
                end
            end else begin
                if (lv_k && prev_j) begin
                    // J -> K: start of SYNC bit 0
                    rx_active   <= 1'b1;
                    prev_j      <= 1'b0;
                    prev_samp_k <= 1'b0;        // idle J
                    dec_phase   <= 3'd1;
                    sync_i      <= 4'd0;
                    rx_ones     <= 3'd0;
                    rx_shift    <= 8'h00;
                    rx_bitpos   <= 3'd0;
                    rx_byte_cnt <= 5'd0;
                    rx_err_f    <= 1'b0;
                end else if (lv_j) begin
                    prev_j <= 1'b1;
                end else if (lv_k) begin
                    prev_j <= 1'b0;
                end
            end
        end
    end

    // ------------------------------------------------------------ TX buffers
    reg        tx_req;
    reg        tx_done_tgl;
    reg [7:0]  tx_pkt_bytes [0:15];
    reg [7:0]  tx_bits [0:255];
    reg [7:0]  tx_nbits;

    // Build the wire bit stream (SYNC + PID/payload with bit stuffing).
    task build_bits;
        input [7:0] nbytes;
        integer bi, bb, ones, nb;
        reg [7:0] by;
        reg raw;
        begin
            nb   = 0;
            ones = 0;
            // SYNC 0x80 LSB first: seven 0s, then a 1
            for (bi = 0; bi < 8; bi = bi + 1)
                tx_bits[nb + bi] = (bi == 7) ? 1'b1 : 1'b0;
            nb = 8;
            for (bi = 0; bi < nbytes; bi = bi + 1) begin
                by = tx_pkt_bytes[bi];
                for (bb = 0; bb < 8; bb = bb + 1) begin
                    raw = by[bb];
                    if (ones == 6) begin
                        tx_bits[nb] = 1'b0;         // stuffed zero
                        nb   = nb + 1;
                        ones = 0;
                    end
                    tx_bits[nb] = raw;
                    nb = nb + 1;
                    ones = raw ? (ones + 1) : 0;
                end
            end
            if (ones == 6) begin
                tx_bits[nb] = 1'b0;                 // trailing stuff before EOP
                nb = nb + 1;
            end
            tx_nbits = nb[7:0];
        end
    endtask

    // handshake packet (PID only)
    task tx_handshake;
        input [3:0] pid;
        begin
            tx_pkt_bytes[0] = {~pid, pid};
            build_bits(8'd1);
            tx_req <= 1'b1;
        end
    endtask

    // DATA packet: 8-byte payload + CRC16
    task tx_data8;
        input [3:0]   pid;
        input [127:0] payload;
        input [7:0]   plen;
        reg [15:0] c16;
        integer i;
        begin
            tx_pkt_bytes[0] = {~pid, pid};
            for (i = 0; i < 8; i = i + 1)
                if (i < plen)
                    tx_pkt_bytes[1 + i] = payload[8*i +: 8];
            c16 = crc16_of(payload, plen);
            tx_pkt_bytes[1 + plen] = c16[7:0];
            tx_pkt_bytes[2 + plen] = c16[15:8];
            build_bits(plen + 8'd3);
            tx_req <= 1'b1;
        end
    endtask

    // ZLP status: DATA1, PID 0x4B, CRC 00 00
    task tx_zlp_status;
        begin
            tx_pkt_bytes[0] = 8'h4B;
            tx_pkt_bytes[1] = 8'h00;
            tx_pkt_bytes[2] = 8'h00;
            build_bits(8'd3);
            tx_req <= 1'b1;
        end
    endtask

    // ------------------------------------------------------------ packet handler
    reg [3:0]  seen_seq;
    reg [3:0]  seen_rst;
    reg        seen_txd;

    task dev_reset_state;
        begin
            addr        <= 7'd0;
            configured  <= 1'b0;
            cfg_on      <= 1'b0;
            proto       <= 8'd0;
            proto_seen  <= 1'b0;
            led         <= 8'd0;
            led_seen    <= 1'b0;
            last_setup  <= 64'd0;
            setups      <= 0;
            sof_count   <= 0;
            last_sof_frame <= 11'd0;
            addr_pend_v <= 1'b0;
            expect_out  <= 1'b0;
            zlp_await_ack <= 1'b0;
            tok_vld     <= 1'b0;
            ep_tog      <= 1'b0;
            await_ack   <= 1'b0;
            pending_rep <= 64'd0;
            pending_len <= 4'd0;
            skip_next_in<= 1'b0;
            ep1_polls   <= 0;
            ep1_naks    <= 0;
            q_head      <= 0;
            q_tail      <= 0;
            q_cnt       <= 0;
        end
    endtask

    task do_setup;
        input [127:0] pay;
        input [7:0]   plen;
        reg [7:0] bm, rq;
        reg [15:0] wval, widx, wlen;
        begin
            if (plen != 8'd8) begin
                bad_pkts <= bad_pkts + 1;
            end else begin
                last_setup <= pay[63:0];
                if (setups < 16) setup_log[setups] <= pay[63:0];
                setups <= setups + 1;
                bm   = pay[7:0];
                rq   = pay[15:8];
                wval = pay[31:16];
                widx = pay[47:32];
                wlen = pay[63:48];
                expect_out <= 1'b0;
                // a new SETUP cancels any SET_ADDRESS whose status stage was
                // never acknowledged
                addr_pend_v <= 1'b0;
                if (bm == 8'h00 && rq == 8'h05) begin
                    addr_pend   <= wval[6:0];
                    addr_pend_v <= 1'b1;
                end else if (bm == 8'h00 && rq == 8'h09) begin
                    cfg_on     <= (wval[7:0] != 8'd0);
                    configured <= (wval[7:0] != 8'd0);
                end else if (bm == 8'h21 && rq == 8'h0B) begin
                    proto      <= wval[7:0];
                    proto_seen <= 1'b1;
                end else if (bm == 8'h21 && rq == 8'h09 && wval == 16'h0200
                             && wlen >= 16'd1) begin
                    expect_out <= 1'b1;
                end
            end
            tx_handshake(4'h2);                 // ACK
        end
    endtask

    task do_out_data;
        input [127:0] pay;
        input [7:0]   plen;
        begin
            if (expect_out && plen >= 8'd1) begin
                led        <= pay[7:0];
                led_seen   <= 1'b1;
                expect_out <= 1'b0;
            end
            tx_handshake(4'h2);                 // ACK
        end
    endtask

    task do_in;
        input [3:0] ep;
        reg [127:0] pay;
        begin
            if (ep == 4'd0) begin
                // status stage: DATA1 ZLP; the new address takes effect only
                // after the host ACKs this status packet (see do_ack)
                tx_zlp_status;
                zlp_await_ack <= 1'b1;
            end else if (ep == 4'd1) begin
                ep1_polls <= ep1_polls + 1;
                if (await_ack) begin
                    // host did not ACK the previous report: retransmit it
                    pay = {64'd0, pending_rep};
                    tx_data8(ep_tog ? 4'hB : 4'h3, pay,
                             {4'd0, pending_len});
                end else if (skip_next_in) begin
                    // silently ignore this poll (no handshake at all)
                    skip_next_in <= 1'b0;
                end else if (q_cnt > 0) begin
                    pending_rep <= q_data[q_head];
                    pending_len <= q_len[q_head];
                    pay = {64'd0, q_data[q_head]};
                    tx_data8(ep_tog ? 4'hB : 4'h3, pay,
                             {4'd0, q_len[q_head]});
                    await_ack <= 1'b1;
                end else begin
                    ep1_naks <= ep1_naks + 1;
                    tx_handshake(4'hA);         // NAK
                end
            end else begin
                tx_handshake(4'hE);             // STALL
            end
            tok_vld <= 1'b0;
        end
    endtask

    task do_ack;
        begin
            if (await_ack) begin
                await_ack    <= 1'b0;
                ep_tog       <= ~ep_tog;
                q_head       <= (q_head + 1) & 7;
                q_cnt        <= q_cnt - 1;
                reports_sent <= reports_sent + 1;
            end
            if (zlp_await_ack) begin
                zlp_await_ack <= 1'b0;
                if (addr_pend_v) begin
                    addr        <= addr_pend;
                    addr_pend_v <= 1'b0;
                end
            end
        end
    endtask

    task process_pkt;
        reg [3:0]  pid;
        reg [7:0]  b0;
        reg [10:0] fld;
        reg        crc_ok;
        reg [127:0] pay;
        reg [7:0]  plen;
        reg [15:0] c16;
        integer i;
        begin
            if (rx_pkt_err || rx_pkt_n < 8'd1) begin
                bad_pkts <= bad_pkts + 1;
            end else begin
                b0  = rx_buf[0];
                pid = b0[3:0];
                if (b0[7:4] !== ~b0[3:0]) begin
                    bad_pkts <= bad_pkts + 1;
                end else begin
                    case (pid)
                    4'hD, 4'h1, 4'h9, 4'h5: begin    // SETUP/OUT/IN/SOF
                        // a new token closes the status-ZLP ACK window: an ACK
                        // arriving after a later token must never apply a
                        // pending SET_ADDRESS (an IN EP0 below re-arms it)
                        zlp_await_ack <= 1'b0;
                        if (rx_pkt_n != 8'd3) begin
                            bad_pkts <= bad_pkts + 1;
                        end else begin
                            fld = {rx_buf[2][2:0], rx_buf[1]};
                            if (crc5_of(fld) !== rx_buf[2][7:3]) begin
                                bad_pkts <= bad_pkts + 1;
                            end else if (pid == 4'h5) begin
                                // SOF: log frame number (CRC5 checked above)
                                sof_frames[sof_count & 15] <= fld;
                                sof_count      <= sof_count + 1;
                                last_sof_frame <= fld;
                            end else begin
                                tok_pid  <= pid;
                                tok_addr <= fld[6:0];
                                tok_ep   <= {rx_buf[2][2:0], rx_buf[1][7]};
                                tok_vld  <= 1'b1;
                                if (pid == 4'h9 && fld[6:0] == addr) begin
                                    do_in({rx_buf[2][2:0], rx_buf[1][7]});
                                end
                            end
                        end
                    end
                    4'h3, 4'hB: begin                // DATA0/DATA1
                        if (rx_pkt_n < 8'd3) begin
                            bad_pkts <= bad_pkts + 1;
                        end else begin
                            plen = rx_pkt_n - 8'd3;
                            pay  = 128'd0;
                            for (i = 0; i < 16; i = i + 1)
                                if (i < plen)
                                    pay[8*i +: 8] = rx_buf[1 + i];
                            c16 = crc16_of(pay, plen);
                            crc_ok = (c16[7:0] == rx_buf[1 + plen]) &&
                                     (c16[15:8] == rx_buf[2 + plen]);
                            if (!crc_ok) begin
                                bad_pkts <= bad_pkts + 1;
                                tok_vld  <= 1'b0;
                            end else if (tok_vld && tok_addr == addr &&
                                         tok_ep == 4'd0) begin
                                // SETUP carries DATA0 (0xC3), LED OUT DATA1 (0x4B)
                                if (tok_pid == 4'hD && pid == 4'h3)
                                    do_setup(pay, plen);
                                else if (tok_pid == 4'h1 && pid == 4'hB)
                                    do_out_data(pay, plen);
                                else
                                    bad_pkts <= bad_pkts + 1; // wrong DATA PID
                                tok_vld <= 1'b0;
                            end else begin
                                tok_vld <= 1'b0;
                            end
                        end
                    end
                    4'h2: begin                      // ACK from host
                        if (rx_pkt_n != 8'd1) bad_pkts <= bad_pkts + 1;
                        else                  do_ack;
                    end
                    4'hA, 4'hE: ;                    // NAK/STALL from host
                    default: bad_pkts <= bad_pkts + 1;
                    endcase
                end
            end
        end
    endtask

    always @(posedge clk) begin
        if (seen_txd != tx_done_tgl) begin
            seen_txd <= tx_done_tgl;
            tx_req   <= 1'b0;
        end
        if (seen_rst != rst_seq) begin
            seen_rst <= rst_seq;
            dev_reset_state;
        end else if (seen_seq != pkt_seq) begin
            seen_seq <= pkt_seq;
            process_pkt;
        end
    end

    // ------------------------------------------------------------ TX engine
    localparam [2:0]
        TX_IDLE = 3'd0, TX_PRE = 3'd1, TX_BITS = 3'd2,
        TX_SE0  = 3'd3, TX_EOPJ = 3'd4, TX_REL = 3'd5;

    reg [2:0]  tx_state;
    reg [3:0]  tx_cell;
    reg [7:0]  tx_bit_idx;
    reg        tx_line_k;
    reg [7:0]  gap_cnt;

    always @(posedge clk) begin
        if (host_tx_en)
            gap_cnt <= 8'd16;
        else if (gap_cnt != 8'd0)
            gap_cnt <= gap_cnt - 8'd1;

        case (tx_state)
        TX_IDLE: begin
            dev_tx_en <= 1'b0;
            if (tx_req && !host_tx_en && gap_cnt == 8'd0) begin
                dev_tx_en <= 1'b1;
                dev_tx_dp <= 1'b1;
                dev_tx_dm <= 1'b0;
                tx_line_k <= 1'b0;
                tx_cell   <= 4'd0;
                tx_state  <= TX_PRE;
            end
        end

        TX_PRE: begin
            if (tx_cell == 4'd1) begin
                tx_cell    <= 4'd0;
                tx_bit_idx <= 8'd0;
                tx_state   <= TX_BITS;
            end else begin
                tx_cell <= tx_cell + 4'd1;
            end
        end

        TX_BITS: begin
            if (tx_cell == 4'd0) begin
                if (tx_bit_idx < tx_nbits) begin
                    if (tx_bits[tx_bit_idx]) begin
                        dev_tx_dp <= ~tx_line_k;
                        dev_tx_dm <=  tx_line_k;
                    end else begin
                        tx_line_k <= ~tx_line_k;
                        dev_tx_dp <=  tx_line_k;
                        dev_tx_dm <= ~tx_line_k;
                    end
                    tx_bit_idx <= tx_bit_idx + 8'd1;
                    tx_cell    <= 4'd1;
                end else begin
                    dev_tx_dp <= 1'b0;
                    dev_tx_dm <= 1'b0;
                    tx_cell   <= 4'd0;
                    tx_state  <= TX_SE0;
                end
            end else if (tx_cell == 4'd4) begin
                tx_cell <= 4'd0;
            end else begin
                tx_cell <= tx_cell + 4'd1;
            end
        end

        TX_SE0: begin
            if (tx_cell == 4'd9) begin
                dev_tx_dp <= 1'b1;
                dev_tx_dm <= 1'b0;
                tx_cell   <= 4'd0;
                tx_state  <= TX_EOPJ;
            end else begin
                tx_cell <= tx_cell + 4'd1;
            end
        end

        TX_EOPJ: begin
            if (tx_cell == 4'd4) begin
                dev_tx_en   <= 1'b0;
                dev_tx_dp   <= 1'b0;
                dev_tx_dm   <= 1'b0;
                tx_cell     <= 4'd0;
                tx_done_tgl <= ~tx_done_tgl;
                tx_state    <= TX_REL;
            end else begin
                tx_cell <= tx_cell + 4'd1;
            end
        end

        TX_REL: begin
            dev_tx_en <= 1'b0;
            if (!tx_req) tx_state <= TX_IDLE;
        end

        default: tx_state <= TX_IDLE;
        endcase
    end

    // ------------------------------------------------------------ initial
    integer ii;
    initial begin
        dev_tx_en = 1'b0;
        dev_tx_dp = 1'b0;
        dev_tx_dm = 1'b0;

        addr = 7'd0; configured = 1'b0; cfg_on = 1'b0;
        proto = 8'd0; proto_seen = 1'b0;
        led = 8'd0; led_seen = 1'b0;
        last_setup = 64'd0;
        reports_sent = 0; bad_pkts = 0; setups = 0;
        ep1_polls = 0; ep1_naks = 0;
        sof_count = 0; last_sof_frame = 11'd0;
        skip_next_in = 1'b0;
        proto_seen = 1'b0; led_seen = 1'b0;
        addr_pend_v = 1'b0; addr_pend = 7'd0; expect_out = 1'b0;
        zlp_await_ack = 1'b0;
        tok_vld = 1'b0; tok_pid = 4'd0; tok_addr = 7'd0; tok_ep = 4'd0;
        ep_tog = 1'b0; await_ack = 1'b0; pending_rep = 64'd0;
        pending_len = 4'd0;
        q_head = 0; q_tail = 0; q_cnt = 0;
        for (ii = 0; ii < 8; ii = ii + 1) begin
            q_data[ii] = 64'd0;
            q_len[ii]  = 4'd0;
        end
        for (ii = 0; ii < 16; ii = ii + 1) begin
            setup_log[ii] = 64'd0;
            sof_frames[ii] = 11'd0;
            rx_buf[ii] = 8'd0;
            tx_pkt_bytes[ii] = 8'd0;
        end
        for (ii = 0; ii < 256; ii = ii + 1) tx_bits[ii] = 8'd0;

        rx_active = 1'b0; rx_eop_wait = 1'b0; eop_len = 5'd0;
        prev_j = 1'b1; dec_phase = 3'd0;
        prev_samp_k = 1'b0; sync_i = 4'd0; rx_ones = 3'd0;
        rx_shift = 8'd0; rx_bitpos = 3'd0; rx_byte_cnt = 4'd0;
        rx_err_f = 1'b0; se0_cnt = 16'd0; se0_rst_sent = 1'b0;
        pkt_seq = 4'd0; rx_pkt_n = 8'd0; rx_pkt_err = 1'b0;
        rst_seq = 4'd0; seen_seq = 4'd0; seen_rst = 4'd0;
        seen_txd = 1'b0;

        tx_req = 1'b0; tx_done_tgl = 1'b0; tx_nbits = 8'd0;
        tx_state = TX_IDLE; tx_cell = 4'd0; tx_bit_idx = 8'd0;
        tx_line_k = 1'b0; gap_cnt = 8'd0;
    end

endmodule

`default_nettype wire
