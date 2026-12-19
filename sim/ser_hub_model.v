`timescale 1ns/1ps
`default_nettype none
//============================================================================
// ser_hub_model.v -- independent bit-level USB 1.1 hub + downstream HID
//                    device model for usb_host_hub (simulation only).
//
// Not derived from ser_fs_link / usb_sie: NRZI, SYNC, bit stuffing, EOP,
// PRE, CRC5/CRC16 and the packet timing are implemented here from the spec.
//
// Upstream (host side): raw DP/DM levels, bit time 5 clocks (FS) or 40 clocks
// (LS).  The model decodes the host packets:
//   * FS packet (no PRE)             -> root device context 0
//   * PRE (FS SYNC + PID 0x3C, J=20) followed by LS SYNC/PID/... -> child
//     context 1 (port 1 downstream LS device)
//   * LS device responses are sent upstream at LS speed WITHOUT PRE; FS
//     (hub/root) responses are sent at FS speed.  Host ACKs are checked
//     against the speed of the last response.
//
// Root context (ctx0): USB hub (class 9) with 2 ports:
//   device 18 B, config 25 B (interface class 9), hub descriptor 9 B
//   (bNbrPorts=2, bPwrOn2PwrGood=1), GET_STATUS, GET_PORT_STATUS,
//   SET/CLEAR_FEATURE (PORT_POWER=8, PORT_RESET=4, C_PORT_CONNECTION=16,
//   C_PORT_ENABLE=17, C_PORT_RESET=20, PORT_ENABLE=1), SET_ADDRESS,
//   SET_CONFIGURATION.
//   root_kbd_mode=1 makes ctx0 a direct FS boot keyboard instead (device
//   class 0, interface class 3 subclass 1 protocol 1), for the direct-FS
//   tests.
//   Port 1 has a downstream keyboard whose connection is controlled by the
//   port1_connected input (powered -> CONNECTION/C_PORT_CONNECTION; port
//   reset completes quickly -> ENABLE, C_PORT_RESET, LOW_SPEED=DOWNSTREAM_LS).
//   Port 2 is always disconnected.
//
// Child context (ctx1): LS (or FS if DOWNSTREAM_LS=0) boot keyboard:
//   device 18 B, config 25 B (interface 3/1/1, EP1 IN interrupt 8 B),
//   SET_ADDRESS, SET_CONFIGURATION, SET_PROTOCOL, SET_REPORT LED (optional
//   STALL via stall_led[1]), EP1 IN report queue with toggle/NAK,
//   skip_next_in and inject_dup (retransmit last report with old toggle).
//
// Runtime inputs: port1_connected, root_kbd_mode.
// TB hooks (tasks): queue_child(rep), queue_child_len(rep,len),
//   queue_root(rep), queue_root_len(rep,len).
// Observability: d_addr[0:1], port_powered/enable/reset/low_speed/change_*,
//   root_setups/child_setups + logs, root_setup_log/child_setup_log,
//   ep1_polls/ep1_naks/reports_sent, pre_pkts, fs_pkts, hub_pkts,
//   child_pkts, pre_to_hub, pre_sof_err, ack_speed_err, bad_pkts,
//   sof_count, last_sof_frame, setups, proto_seen, led_seen, cfg_on,
//   skip_next_in[0:1], inject_dup[0:1], stall_led[0:1].
//============================================================================

module ser_hub_model #(
    parameter integer DOWNSTREAM_LS = 1
) (
    input  wire clk,
    input  wire host_tx_en,
    input  wire host_tx_dp,
    input  wire host_tx_dm,
    output reg  dev_tx_en,
    output reg  dev_tx_dp,
    output reg  dev_tx_dm,
    input  wire port1_connected,
    input  wire root_kbd_mode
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

    // ------------------------------------------------------------ device contexts
    // G2.3: ctx0 = root (hub or direct HID), ctx1..3 = device on downstream
    // port 1..3 (hid type dev_kind[], speed dev_ls[]).
    reg [6:0]  d_addr [0:3];
    reg [3:0]  d_cfg, d_cfg_on;
    reg [7:0]  d_proto [0:3], d_led [0:3];
    reg [3:0]  d_proto_seen, d_led_seen;
    reg [3:0]  d_addr_pend_v;
    reg [6:0]  d_addr_pend [0:3];
    reg [1:0]  dev_kind [0:3];        // 1 kbd, 2 mouse, 3 gamepad
    reg        dev_ls [0:3];          // 1 = downstream LS device
    reg [1:0]  root_kind;

    localparam [2:0]
        CS_IDLE = 3'd0,
        CS_DIN  = 3'd1,
        CS_DOUT = 3'd2,
        CS_SIN  = 3'd3,
        CS_SOUT = 3'd4;
    reg [2:0]  d_cstage [0:3];
    reg [7:0]  d_resp_len [0:3], d_resp_off [0:3];
    reg [3:0]  d_resp_tog;
    reg [3:0]  d_ep0_await;
    reg [7:0]  d_ep0_txlen [0:3];
    reg [3:0]  d_out_stall;
    reg [3:0]  d_out_is_led;
    reg [3:0]  d_status_stall;

    // response buffer: 128 bytes per context
    reg [7:0]  resp_mem [0:511];

    // EP1 report queue: 8 entries per context
    reg [63:0] q_data [0:31];
    reg [3:0]  q_len  [0:31];
    reg [2:0]  q_head [0:3], q_tail [0:3];
    reg [3:0]  q_cnt  [0:3];
    reg [3:0]  ep_tog, ep_await, dup_await;
    reg [63:0] pending_rep [0:3];
    reg [3:0]  pending_len [0:3];
    reg [63:0] last_rep [0:3];
    reg [3:0]  last_len [0:3];
    reg [3:0]  skip_next_in, inject_dup, stall_led, stall_ep1;
    reg        last_tx_valid, last_tx_ls;
    reg [1:0]  last_tx_ctx;
    reg [7:0]  status_nak_left [0:3];
    integer    status_naks [0:3];
    integer    max_ep0_len [0:3];
    integer    fs_to_ls_err;
    integer    port_reset_cmds [1:4];
    integer    port_status_polls [1:4];
    integer    clear_feat4_cmds;
    // TB-configurable test hooks
    reg [7:0]  root_mps_cfg, root_cfg_len, cfg_binterval;
    reg [2:0]  cfg_scenario;
    reg        cfg_media_first;    // HID config: generic iface+EP3 before boot kbd
    reg        cfg_mouse_first;    // HID config: boot mouse iface before boot kbd
    reg        cfg_two_generic;    // generic config: 2 alt0 generic ifaces/EPs
    reg [2:0]  rep_mode [0:3];     // generic HID report descriptor:
                                   // 0 gamepad 05, 1 consumer, 2 joystick 04,
                                   // 3 short 2B, 4 STALL request
    reg [2:0]  hub_nports_cfg;
    reg [15:0] reset_delay_cycles;
    reg        force_reset_stuck, hub_stall;
    reg        port2_connected;
    reg        getstat_stall;
    reg        child_mute;
    reg [3:0]  mute_ctx;
    reg [3:0]  ctl_stall_ctx;      // STALL all control requests for a ctx
    reg        port3_connected;
    reg        port1_en_hold, port2_en_hold;
    reg        force_reset_stuck_p2;
    reg [7:0]  status_resp_len;    // GET_PORT_STATUS response length hook
    reg [7:0]  status_short_left;  // next N GET_PORT_STATUS are short
    reg [7:0]  status_short_len;
    reg [4:1]  status_reset_hold;  // force RESET bit in port status (after SE0)
    reg [4:1]  status_enable_hold; // force ENABLE bit in port status (sticky)
    reg [7:0]  root_dev8_fail_left;// STALL next N root GET_DESCRIPTOR(Device,8)
    reg [7:0]  root_dev8_short_left;// short-7B next N root GET_DESCRIPTOR(Device,8)

    // observation counters
    integer    ep1_polls [0:3];
    integer    ep2_polls [0:3];
    integer    ep1_naks [0:3];
    integer    reports_sent [0:3];
    integer    ctx_pkts [0:3];
    integer    ctx_setups [0:3];
    reg [63:0] ctx_setup_log [0:255];
    integer    root_setups, child_setups;
    reg [63:0] root_setup_log [0:63];
    reg [63:0] child_setup_log [0:63];
    integer    bad_pkts;
    integer    pre_pkts, fs_pkts, hub_pkts, child_pkts;
    integer    pre_to_hub, pre_sof_err, ack_speed_err, bad_speed_pkts;
    integer    sof_count;
    reg [10:0] last_sof_frame;
    reg [10:0] sof_frames [0:15];
    integer    cyc_now;

    // hub ports (1-based: 1..4)
    reg port_powered  [1:4];
    reg port_enable   [1:4];
    reg port_reset    [1:4];
    reg port_low_speed[1:4];
    reg change_conn   [1:4];
    reg change_enable [1:4];
    reg change_reset  [1:4];
    reg conn_prev     [1:4];
    reg [15:0] port_reset_cnt [1:4];

    function integer hid_ctx_f;
        input integer c;
        begin
            hid_ctx_f = (c == 0) ? root_kbd_mode : ((c >= 1 && c <= 3) ? 1 : 0);
        end
    endfunction

    function [1:0] kind_f;
        input integer c;
        begin
            if (!hid_ctx_f(c)) kind_f = 2'd0;
            else if (c == 0)   kind_f = root_kind;
            else               kind_f = dev_kind[c];
        end
    endfunction

    function integer ctx_ls_f;
        input integer c;
        begin
            ctx_ls_f = (c >= 1 && c <= 3) ? dev_ls[c] : 1'b0;
        end
    endfunction

    function integer port_conn_f;
        input integer p;
        begin
            if (p == 1) port_conn_f = port1_connected;
            else if (p == 2) port_conn_f = port2_connected;
            else if (p == 3) port_conn_f = port3_connected;
            else port_conn_f = 0;
        end
    endfunction

    function integer port_live_f;
        input integer p;
        begin
            port_live_f = (p >= 1 && p <= 3) && port_powered[p] &&
                          port_enable[p] && !port_reset[p] && port_conn_f(p);
        end
    endfunction

    function [15:0] port_status_f;
        input integer p;
        begin
            port_status_f = 16'd0;
            if (p >= 1 && p <= 4) begin
                port_status_f[0] = ((p == 1) && port_powered[1] && port1_connected) ||
                                   ((p == 2) && port_powered[2] && port2_connected) ||
                                   ((p == 3) && port_powered[3] && port3_connected);
                port_status_f[1] = port_enable[p] | status_enable_hold[p];
                port_status_f[4] = port_reset[p] | status_reset_hold[p];
                port_status_f[8] = port_powered[p];
                port_status_f[9] = port_low_speed[p];
            end
        end
    endfunction

    function [15:0] port_change_f;
        input integer p;
        begin
            port_change_f = 16'd0;
            if (p >= 1 && p <= 4) begin
                port_change_f[0] = change_conn[p];
                port_change_f[1] = change_enable[p];
                port_change_f[4] = change_reset[p];
            end
        end
    endfunction

    function [7:0] cfg_len_f;
        input integer c;
        reg kb;
        reg [1:0] kd;
        reg [7:0] total;
        begin
            kd = kind_f(c);
            kb = (kd == 2'd1);
            if ((c == 0) && !root_kbd_mode) begin
                total = root_cfg_len;
                if (total < 8'd25) total = 8'd25;
                if (total > 8'd128) total = 8'd128;
            end else if (kd != 2'd1) begin
                if (cfg_two_generic && kd == 2'd3)
                    total = 8'd41;
                else
                    total = 8'd25;
            end else if (cfg_media_first || cfg_mouse_first) begin
                total = 8'd41;
            end else if (cfg_scenario == 3'd2) begin
                total = 8'd140;
            end else if (cfg_scenario == 3'd3) begin
                total = 8'd25;
            end else if (cfg_scenario == 3'd4) begin
                total = 8'd34;
            end else if (cfg_scenario == 3'd5) begin
                total = 8'd41;
            end else if (cfg_scenario == 3'd6) begin
                total = 8'd128;
            end else if (cfg_scenario == 3'd7) begin
                total = 8'd140;
            end else if (cfg_scenario == 3'd1) begin
                total = 8'd41;
            end else begin
                total = 8'd25;
            end
            cfg_len_f = total;
        end
    endfunction

    // ------------------------------------------------------------ packet queues (TB hooks)
    task queue_report_ctx;
        input integer c;
        input [63:0] rep;
        input [3:0]  len;
        begin
            if (q_cnt[c] < 8) begin
                q_data[c*8 + q_tail[c]] = rep;
                q_len [c*8 + q_tail[c]] = len;
                q_tail[c] = (q_tail[c] + 1) & 7;
                q_cnt[c]  = q_cnt[c] + 1;
            end
        end
    endtask

    task queue_child;
        input [63:0] rep;
        begin queue_report_ctx(1, rep, 4'd8); end
    endtask

    task queue_child_len;
        input [63:0] rep;
        input [3:0]  len;
        begin queue_report_ctx(1, rep, len); end
    endtask

    task queue_root;
        input [63:0] rep;
        begin queue_report_ctx(0, rep, 4'd8); end
    endtask

    task queue_ctx;
        input integer c;
        input [63:0]  rep;
        input [3:0]   len;
        begin queue_report_ctx(c, rep, len); end
    endtask

    // ------------------------------------------------------------ decoder
    reg        rx_active, rx_eop_wait, rx_pre_wait;
    reg [7:0]  eop_len;
    reg        prev_j;
    reg [5:0]  dec_phase;
    reg [5:0]  dec_last;
    reg        prev_samp_k;
    reg [3:0]  sync_i;
    reg [2:0]  rx_ones;
    reg [7:0]  rx_shift;
    reg [2:0]  rx_bitpos;
    reg [7:0]  rx_buf [0:31];
    reg [5:0]  rx_bcnt;
    reg        rx_err_f;
    reg        rx_ls_pkt, rx_pre_pkt;
    reg        pre_j_seen;
    reg [11:0] pre_to_cnt;
    reg [15:0] se0_cnt;
    reg        se0_rst_sent;
    reg        in_pkt_dummy;

    reg [3:0]  pkt_seq;
    reg [7:0]  rx_pkt_n;
    reg        rx_pkt_err;
    reg        rx_pkt_ls, rx_pkt_pre;
    reg [3:0]  rst_seq;

    wire lv_j   =  host_tx_dp & ~host_tx_dm;
    wire lv_k   = ~host_tx_dp &  host_tx_dm;
    wire lv_se0 = ~host_tx_dp & ~host_tx_dm;
    wire rawbit = (lv_k == prev_samp_k);

    integer di;
    reg [7:0] rx_byte_tmp;

    always @(posedge clk) begin
        if (!host_tx_en) begin
            if (rx_active || rx_eop_wait || rx_pre_wait) begin
                rx_pkt_n   <= {2'd0, rx_bcnt};
                rx_pkt_err <= 1'b1;
                rx_pkt_ls  <= rx_ls_pkt;
                rx_pkt_pre <= rx_pre_pkt;
                pkt_seq    <= pkt_seq + 4'd1;
            end
            rx_active    <= 1'b0;
            rx_eop_wait  <= 1'b0;
            rx_pre_wait  <= 1'b0;
            prev_j       <= 1'b1;
            se0_cnt      <= 16'd0;
            se0_rst_sent <= 1'b0;
            pre_j_seen   <= 1'b0;
            pre_to_cnt   <= 12'd0;
        end else begin
            // long SE0 = bus reset (150 clocks)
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
                    if (eop_len != 8'hFF) eop_len <= eop_len + 8'd1;
                end else begin
                    rx_pkt_n    <= {2'd0, rx_bcnt};
                    rx_pkt_err  <= (((rx_ls_pkt ? 8'd32 : 8'd4) > eop_len) ||
                                    !lv_j ||
                                    (rx_err_f || (rx_bitpos != 3'd0) ||
                                     (rx_bcnt == 6'd0))) ? 1'b1 : 1'b0;
                    rx_pkt_ls   <= rx_ls_pkt;
                    rx_pkt_pre  <= rx_pre_pkt;
                    pkt_seq     <= pkt_seq + 4'd1;
                    rx_eop_wait <= 1'b0;
                    prev_j      <= lv_j;
                end
            end else if (rx_pre_wait) begin
                if (pre_to_cnt != 12'hFFF) pre_to_cnt <= pre_to_cnt + 12'd1;
                if (lv_j) pre_j_seen <= 1'b1;
                if (lv_k && pre_j_seen) begin
                    // start of LS SYNC after PRE
                    rx_pre_wait <= 1'b0;
                    rx_active   <= 1'b1;
                    rx_ls_pkt   <= 1'b1;
                    rx_pre_pkt  <= 1'b1;
                    rx_eop_wait <= 1'b0;
                    dec_last    <= 6'd39;
                    dec_phase   <= 6'd19;
                    prev_samp_k <= 1'b0;      // idle J
                    sync_i      <= 4'd0;
                    rx_ones     <= 3'd0;
                    rx_shift    <= 8'h00;
                    rx_bitpos   <= 3'd0;
                    rx_bcnt     <= 6'd0;
                    rx_err_f    <= 1'b0;
                    pre_to_cnt  <= 12'd0;
                end else if (pre_to_cnt == 12'hFFF) begin
                    rx_pre_wait <= 1'b0;
                    prev_j      <= lv_j;
                end
            end else if (rx_active) begin
                if (lv_se0) begin
                    rx_active   <= 1'b0;
                    rx_eop_wait <= 1'b1;
                    eop_len     <= 8'd1;
                end else if (dec_phase == 6'd0) begin
                    dec_phase   <= dec_last;
                    prev_samp_k <= lv_k;
                    if (sync_i < 4'd8) begin
                        if (rawbit !== (sync_i == 4'd7)) rx_err_f <= 1'b1;
                        if (sync_i == 4'd7) begin
                            sync_i    <= 4'd8;
                            rx_shift  <= 8'h00;
                            rx_bitpos <= 3'd0;
                            rx_ones   <= 3'd0;
                        end else begin
                            sync_i <= sync_i + 4'd1;
                        end
                    end else if (rx_ones == 3'd6) begin
                        if (rawbit != 1'b0) rx_err_f <= 1'b1;
                        rx_ones <= 3'd0;
                    end else begin
                        rx_ones <= rawbit ? (rx_ones + 3'd1) : 3'd0;
                        if (rx_bitpos == 3'd7) begin
                            rx_bitpos <= 3'd0;
                            rx_byte_tmp = {rawbit, rx_shift[7:1]};
                            if (rx_bcnt < 6'd31) begin
                                rx_buf[rx_bcnt] <= rx_byte_tmp;
                                rx_bcnt <= rx_bcnt + 6'd1;
                            end else begin
                                rx_err_f <= 1'b1;
                            end
                            rx_shift <= 8'h00;
                            if (rx_bcnt == 6'd0 && rx_byte_tmp == 8'h3C &&
                                !rx_ls_pkt) begin
                                // FS PRE: wait for J then LS SYNC
                                rx_active   <= 1'b0;
                                rx_pre_wait <= 1'b1;
                                pre_j_seen  <= 1'b0;
                                pre_to_cnt  <= 12'd0;
                                rx_bcnt     <= 6'd0;
                                rx_bitpos   <= 3'd0;
                                rx_ones     <= 3'd0;
                                rx_shift    <= 8'h00;
                                rx_err_f    <= 1'b0;
                            end
                        end else begin
                            rx_shift  <= {rawbit, rx_shift[7:1]};
                            rx_bitpos <= rx_bitpos + 3'd1;
                        end
                    end
                end else begin
                    dec_phase <= dec_phase - 6'd1;
                end
            end else begin
                if (lv_k && prev_j) begin
                    // FS SYNC start
                    rx_active   <= 1'b1;
                    rx_ls_pkt   <= 1'b0;
                    rx_pre_pkt  <= 1'b0;
                    prev_j      <= 1'b0;
                    prev_samp_k <= 1'b0;
                    dec_last    <= 6'd4;
                    dec_phase   <= 6'd1;
                    sync_i      <= 4'd0;
                    rx_ones     <= 3'd0;
                    rx_shift    <= 8'h00;
                    rx_bitpos   <= 3'd0;
                    rx_bcnt     <= 6'd0;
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
    reg [7:0]  tx_pkt_bytes [0:79];
    reg [7:0]  tx_bits [0:1023];
    reg [10:0] tx_nbits;
    reg        tx_ls_q;
    reg [3:0]  last_tx_ctx_r;

    task build_bits;
        input [7:0] nbytes;
        integer bi, bb, ones, nb;
        reg [7:0] by;
        reg raw;
        begin
            nb   = 0;
            ones = 0;
            for (bi = 0; bi < 8; bi = bi + 1)
                tx_bits[nb + bi] = (bi == 7) ? 1'b1 : 1'b0;
            nb = 8;
            for (bi = 0; bi < nbytes; bi = bi + 1) begin
                by = tx_pkt_bytes[bi];
                for (bb = 0; bb < 8; bb = bb + 1) begin
                    raw = by[bb];
                    if (ones == 6) begin
                        tx_bits[nb] = 1'b0;
                        nb   = nb + 1;
                        ones = 0;
                    end
                    tx_bits[nb] = raw;
                    nb = nb + 1;
                    ones = raw ? (ones + 1) : 0;
                end
            end
            if (ones == 6) begin
                tx_bits[nb] = 1'b0;
                nb = nb + 1;
            end
            tx_nbits = nb[10:0];
        end
    endtask

    task tx_handshake_c;
        input [3:0] pid;
        input integer c;
        begin
            tx_pkt_bytes[0] = {~pid, pid};
            tx_ls_q <= ctx_ls_f(c);
            build_bits(8'd1);
            tx_req <= 1'b1;
        end
    endtask

    function [15:0] crc16_byte_f;
        input [15:0] c;
        input [7:0]  by;
        integer b;
        reg [15:0] r;
        begin
            r = c;
            for (b = 0; b < 8; b = b + 1)
                r = (r[0] ^ by[b]) ? ((r >> 1) ^ 16'hA001) : (r >> 1);
            crc16_byte_f = r;
        end
    endfunction

    task tx_data_c;
        input [3:0]   pid;
        input [63:0]  payload;
        input [7:0]   plen;
        input integer c;
        reg [15:0] c16;
        integer i;
        begin
            tx_pkt_bytes[0] = {~pid, pid};
            for (i = 0; i < 8; i = i + 1)
                if (i < plen)
                    tx_pkt_bytes[1 + i] = payload[8*i +: 8];
            c16 = crc16_of({64'd0, payload}, plen);
            tx_pkt_bytes[1 + plen] = c16[7:0];
            tx_pkt_bytes[2 + plen] = c16[15:8];
            tx_ls_q <= ctx_ls_f(c);
            build_bits(plen + 8'd3);
            tx_req <= 1'b1;
            last_tx_ctx_r <= c[3:0];
            last_tx_ctx   <= c;
            last_tx_ls    <= ctx_ls_f(c) ? 1'b1 : 1'b0;
            last_tx_valid <= 1'b1;
        end
    endtask

    // EP0 data packet from resp_mem (up to 64 bytes payload)
    task tx_data_resp;
        input [3:0]   pid;
        input integer c;
        input [7:0]   off;
        input [7:0]   len;
        reg [15:0] c16;
        reg [7:0]  by;
        integer i;
        begin
            tx_pkt_bytes[0] = {~pid, pid};
            c16 = 16'hFFFF;
            for (i = 0; i < len; i = i + 1) begin
                by = resp_mem[c*128 + off + i];
                tx_pkt_bytes[1 + i] = by;
                c16 = crc16_byte_f(c16, by);
            end
            c16 = ~c16;
            tx_pkt_bytes[1 + len] = c16[7:0];
            tx_pkt_bytes[2 + len] = c16[15:8];
            tx_ls_q <= ctx_ls_f(c);
            build_bits(len + 8'd3);
            tx_req <= 1'b1;
            last_tx_ctx_r <= c[3:0];
            last_tx_ctx   <= c;
            last_tx_ls    <= ctx_ls_f(c) ? 1'b1 : 1'b0;
            last_tx_valid <= 1'b1;
        end
    endtask

    // ------------------------------------------------------------ response builders
    task put_dev_desc;
        input integer c;
        integer b;
        reg [7:0] mps;
        begin
            b = c * 128;
            mps = (c == 0) ? root_mps_cfg : 8'd8;
            if (mps == 8'd0) mps = 8'd8;
            resp_mem[b+0]  = 8'd18;
            resp_mem[b+1]  = 8'h01;
            resp_mem[b+2]  = 8'h00;
            resp_mem[b+3]  = 8'h02;
            if (c == 0 && !root_kbd_mode) begin
                resp_mem[b+4] = 8'd9;        // bDeviceClass = hub
                resp_mem[b+5] = 8'd0;
                resp_mem[b+6] = 8'd0;
            end else begin
                resp_mem[b+4] = 8'd0;        // class defined by interface
                resp_mem[b+5] = 8'd0;
                resp_mem[b+6] = 8'd0;
            end
            resp_mem[b+7]  = mps;            // bMaxPacketSize0
            resp_mem[b+8]  = 8'h34;
            resp_mem[b+9]  = 8'h12;
            resp_mem[b+10] = 8'h01;
            resp_mem[b+11] = 8'h00;
            resp_mem[b+12] = 8'h00;
            resp_mem[b+13] = 8'h01;
            resp_mem[b+14] = 8'd0;
            resp_mem[b+15] = 8'd0;
            resp_mem[b+16] = 8'd0;
            resp_mem[b+17] = 8'd1;
        end
    endtask

    task put_cfg_desc;
        input integer c;
        integer b, i;
        reg [7:0] total, pad;
        reg kb, hub;
        reg [1:0] kd;
        begin
            b = c * 128;
            hub = (c == 0) && !root_kbd_mode;
            kd  = kind_f(c);
            kb  = (kd == 2'd1);
            // configuration descriptor (filled fully below)
            resp_mem[b+0]  = 8'd9;
            resp_mem[b+1]  = 8'h02;
            resp_mem[b+2]  = 8'd25;
            resp_mem[b+3]  = 8'd0;
            resp_mem[b+4]  = 8'd1;           // bNumInterfaces
            resp_mem[b+5]  = 8'd1;           // bConfigurationValue
            resp_mem[b+6]  = 8'd0;
            resp_mem[b+7]  = 8'h80;
            resp_mem[b+8]  = 8'h32;
            // interface descriptor
            resp_mem[b+9]  = 8'd9;
            resp_mem[b+10] = 8'h04;
            resp_mem[b+11] = 8'd0;           // bInterfaceNumber
            resp_mem[b+12] = 8'd0;           // bAlternateSetting = 0
            resp_mem[b+13] = 8'd1;           // bNumEndpoints
            if (hub) begin
                resp_mem[b+14] = 8'd9;       // hub class
                resp_mem[b+15] = 8'd0;
                resp_mem[b+16] = 8'd0;
            end else begin
                resp_mem[b+14] = 8'd3;       // HID
                if (kd == 2'd1) begin
                    resp_mem[b+15] = 8'd1;   // boot
                    resp_mem[b+16] = 8'd1;   // keyboard
                end else if (kd == 2'd2) begin
                    resp_mem[b+15] = 8'd1;   // boot
                    resp_mem[b+16] = 8'd2;   // mouse
                end else begin
                    resp_mem[b+15] = 8'd0;   // vendor / generic HID gamepad
                    resp_mem[b+16] = 8'd0;
                end
            end
            resp_mem[b+17] = 8'd0;

            if (hub) begin
                total = root_cfg_len;
                if (total < 8'd25) total = 8'd25;
                if (total > 8'd128) total = 8'd128;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                // endpoint descriptor (hub status change, not used)
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81;
                resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = 8'd1;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = 8'd255;
                pad = total - 8'd25;
                for (i = 25; i < total; i = i + 1) resp_mem[b+i] = 8'd0;
                if (pad != 8'd0) begin
                    resp_mem[b+25] = pad;       // vendor descriptor padding
                    if (pad > 8'd1) resp_mem[b+26] = 8'hFF;
                end
            end else if (!kb && cfg_two_generic && kd == 2'd3) begin
                // composite generic HID: iface0 (EP1), iface1 (EP2)
                total = 8'd41;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+4] = 8'd2;        // bNumInterfaces
                // iface 0: generic HID, EP1 IN
                resp_mem[b+9]  = 8'd9;  resp_mem[b+10] = 8'h04;
                resp_mem[b+11] = 8'd0;  resp_mem[b+12] = 8'd0;
                resp_mem[b+13] = 8'd1;  resp_mem[b+14] = 8'd3;
                resp_mem[b+15] = 8'd0;  resp_mem[b+16] = 8'd0;
                resp_mem[b+17] = 8'd0;
                resp_mem[b+18] = 8'd7;  resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81; resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = 8'd8;  resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                // iface 1: generic HID, EP2 IN
                resp_mem[b+25] = 8'd9;  resp_mem[b+26] = 8'h04;
                resp_mem[b+27] = 8'd1;  resp_mem[b+28] = 8'd0;
                resp_mem[b+29] = 8'd1;  resp_mem[b+30] = 8'd3;
                resp_mem[b+31] = 8'd0;  resp_mem[b+32] = 8'd0;
                resp_mem[b+33] = 8'd0;
                resp_mem[b+34] = 8'd7;  resp_mem[b+35] = 8'h05;
                resp_mem[b+36] = 8'h82; resp_mem[b+37] = 8'h03;
                resp_mem[b+38] = 8'd8;  resp_mem[b+39] = 8'd0;
                resp_mem[b+40] = cfg_binterval;
            end else if (!kb) begin
                // boot mouse (kind 2) / generic HID gamepad (kind 3): EP1 IN
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81;
                resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = (kd == 2'd2) ? 8'd4 : 8'd8;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                total = 8'd25;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
            end else if (cfg_media_first || cfg_mouse_first) begin
                // non-keyboard HID interface BEFORE the boot keyboard
                // (class 3/1/1, EP1): generic (3/0/0, EP3) or boot mouse
                // (3/1/2, EP3); the boot keyboard must win
                total = 8'd41;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+4] = 8'd2;        // bNumInterfaces
                // iface 0: generic HID or boot mouse, EP3 IN
                resp_mem[b+9]  = 8'd9;  resp_mem[b+10] = 8'h04;
                resp_mem[b+11] = 8'd0;  resp_mem[b+12] = 8'd0;
                resp_mem[b+13] = 8'd1;  resp_mem[b+14] = 8'd3;
                resp_mem[b+15] = cfg_mouse_first ? 8'd1 : 8'd0;
                resp_mem[b+16] = cfg_mouse_first ? 8'd2 : 8'd0;
                resp_mem[b+17] = 8'd0;
                resp_mem[b+18] = 8'd7;  resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h83; resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = 8'd8;  resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                // iface 1: boot keyboard, EP1 IN
                resp_mem[b+25] = 8'd9;  resp_mem[b+26] = 8'h04;
                resp_mem[b+27] = 8'd1;  resp_mem[b+28] = 8'd0;
                resp_mem[b+29] = 8'd1;  resp_mem[b+30] = 8'd3;
                resp_mem[b+31] = 8'd1;  resp_mem[b+32] = 8'd1;
                resp_mem[b+33] = 8'd0;
                resp_mem[b+34] = 8'd7;  resp_mem[b+35] = 8'h05;
                resp_mem[b+36] = 8'h81; resp_mem[b+37] = 8'h03;
                resp_mem[b+38] = 8'd8;  resp_mem[b+39] = 8'd0;
                resp_mem[b+40] = cfg_binterval;
            end else if (cfg_scenario == 3'd2) begin
                // boot interface in first 128 bytes, endpoint beyond 128
                total = 8'd140;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                for (i = 18; i < 128; i = i + 1) resp_mem[b+i] = 8'd0;
                resp_mem[b+18] = 8'd110;    // vendor descriptor 18..127
                resp_mem[b+19] = 8'hFF;
            end else if (cfg_scenario == 3'd3) begin
                // interface boot class3/1/1 but no endpoint descriptor (total 25)
                total = 8'd25;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'hFF;   // vendor descriptor, not endpoint
                resp_mem[b+20] = 8'd0;
                resp_mem[b+21] = 8'd0;
                resp_mem[b+22] = 8'd0;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = 8'd0;
            end else if (cfg_scenario == 3'd6) begin
                // boot interface/endpoint only in the second 64B packet
                // (offsets 64..79), total 128 bytes
                total = 8'd128;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                for (i = 9; i < 128; i = i + 1) resp_mem[b+i] = 8'd0;
                resp_mem[b+9]  = 8'd55;      // vendor 9..63
                resp_mem[b+10] = 8'hFF;
                resp_mem[b+64] = 8'd9;       // interface alt0 class3/1/1
                resp_mem[b+65] = 8'h04;
                resp_mem[b+66] = 8'd0;
                resp_mem[b+67] = 8'd0;
                resp_mem[b+68] = 8'd1;
                resp_mem[b+69] = 8'd3;
                resp_mem[b+70] = 8'd1;
                resp_mem[b+71] = 8'd1;
                resp_mem[b+72] = 8'd0;
                resp_mem[b+73] = 8'd7;       // EP1 IN interrupt
                resp_mem[b+74] = 8'h05;
                resp_mem[b+75] = 8'h81;
                resp_mem[b+76] = 8'h03;
                resp_mem[b+77] = 8'd8;
                resp_mem[b+78] = 8'd0;
                resp_mem[b+79] = cfg_binterval;
                resp_mem[b+80] = 8'd48;      // vendor 80..127
                resp_mem[b+81] = 8'hFF;
            end else if (cfg_scenario == 3'd4) begin
                // two boot alt0 interfaces: iface0+EP1, iface1 without endpoint
                total = 8'd34;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+4] = 8'd2;        // bNumInterfaces
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81;
                resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = 8'd8;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                resp_mem[b+25] = 8'd9;       // interface 1, alt0, boot, no EP
                resp_mem[b+26] = 8'h04;
                resp_mem[b+27] = 8'd1;
                resp_mem[b+28] = 8'd0;
                resp_mem[b+29] = 8'd1;
                resp_mem[b+30] = 8'd3;
                resp_mem[b+31] = 8'd1;
                resp_mem[b+32] = 8'd1;
                resp_mem[b+33] = 8'd0;
            end else if (cfg_scenario == 3'd7) begin
                // composite keyboard total 140: boot interface + EP1 in
                // first 128 bytes, vendor descriptor continues to 128+
                total = 8'd140;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81;      // EP1 IN
                resp_mem[b+21] = 8'h03;      // interrupt
                resp_mem[b+22] = 8'd8;       // wMaxPacketSize
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                for (i = 25; i < 128; i = i + 1) resp_mem[b+i] = 8'd0;
                resp_mem[b+25] = 8'd103;     // vendor desc 25..127
                resp_mem[b+26] = 8'hFF;
            end else if (cfg_scenario == 3'd5) begin
                // iface0 boot alt0 without endpoint; iface1 boot alt0 with EP1
                total = 8'd41;
                resp_mem[b+2] = total;
                resp_mem[b+3] = 8'd0;
                resp_mem[b+4] = 8'd2;
                resp_mem[b+18] = 8'd7;       // vendor, no endpoint for iface0
                resp_mem[b+19] = 8'hFF;
                resp_mem[b+20] = 8'd0;
                resp_mem[b+21] = 8'd0;
                resp_mem[b+22] = 8'd0;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = 8'd0;
                resp_mem[b+25] = 8'd9;       // interface 1 alt0 boot
                resp_mem[b+26] = 8'h04;
                resp_mem[b+27] = 8'd1;
                resp_mem[b+28] = 8'd0;
                resp_mem[b+29] = 8'd1;
                resp_mem[b+30] = 8'd3;
                resp_mem[b+31] = 8'd1;
                resp_mem[b+32] = 8'd1;
                resp_mem[b+33] = 8'd0;
                resp_mem[b+34] = 8'd7;       // EP1 IN interrupt
                resp_mem[b+35] = 8'h05;
                resp_mem[b+36] = 8'h81;
                resp_mem[b+37] = 8'h03;
                resp_mem[b+38] = 8'd8;
                resp_mem[b+39] = 8'd0;
                resp_mem[b+40] = cfg_binterval;
            end else begin
                // normal keyboard configuration (EP1 IN, bInterval cfg)
                resp_mem[b+18] = 8'd7;
                resp_mem[b+19] = 8'h05;
                resp_mem[b+20] = 8'h81;
                resp_mem[b+21] = 8'h03;
                resp_mem[b+22] = 8'd8;
                resp_mem[b+23] = 8'd0;
                resp_mem[b+24] = cfg_binterval;
                if (cfg_scenario == 3'd1) begin
                    // append alt setting 1 with a different endpoint (EP2)
                    total = 8'd41;
                    resp_mem[b+2] = total;
                    resp_mem[b+3] = 8'd0;
                    resp_mem[b+25] = 8'd9;
                    resp_mem[b+26] = 8'h04;
                    resp_mem[b+27] = 8'd0;       // bInterfaceNumber
                    resp_mem[b+28] = 8'd1;       // bAlternateSetting = 1
                    resp_mem[b+29] = 8'd1;       // bNumEndpoints
                    resp_mem[b+30] = 8'd3;
                    resp_mem[b+31] = 8'd1;
                    resp_mem[b+32] = 8'd1;
                    resp_mem[b+33] = 8'd0;
                    resp_mem[b+34] = 8'd7;
                    resp_mem[b+35] = 8'h05;
                    resp_mem[b+36] = 8'h82;      // EP2 IN (alt 1)
                    resp_mem[b+37] = 8'h03;
                    resp_mem[b+38] = 8'd8;
                    resp_mem[b+39] = 8'd0;
                    resp_mem[b+40] = cfg_binterval;
                end else begin
                    total = 8'd25;
                    resp_mem[b+2] = total;
                    resp_mem[b+3] = 8'd0;
                end
            end
        end
    endtask

    task put_hub_desc;
        input integer c;
        integer b;
        reg [7:0] np;
        begin
            b = c * 128;
            if (hub_nports_cfg < 3'd1) np = 8'd1;
            else if (hub_nports_cfg > 3'd4) np = 8'd4;
            else np = {5'd0, hub_nports_cfg};
            resp_mem[b+0] = 8'd9;
            resp_mem[b+1] = 8'h29;
            resp_mem[b+2] = np;              // bNbrPorts
            resp_mem[b+3] = 8'h00;
            resp_mem[b+4] = 8'h00;
            resp_mem[b+5] = 8'd1;            // bPwrOn2PwrGood = 1 ms
            resp_mem[b+6] = 8'd0;
            resp_mem[b+7] = 8'd0;
            resp_mem[b+8] = 8'd0;
        end
    endtask

    task setup_read_resp;
        input integer c;
        input [7:0] dlen;
        input [15:0] wlen;
        reg [7:0] n;
        begin
            n = (wlen > {8'd0, dlen}) ? dlen : wlen[7:0];
            if (n > 8'd128) n = 8'd128;
            d_resp_len[c] <= n;
            d_resp_off[c] <= 8'd0;
            d_resp_tog[c] <= 1'b1;           // first data packet is DATA1
            d_cstage[c]   <= CS_DIN;
        end
    endtask

    // ------------------------------------------------------------ packet handlers
    reg        tok_vld;
    reg [1:0]  tok_ctx;
    reg [3:0]  tok_pid;
    reg [6:0]  tok_addr;
    reg [3:0]  tok_ep;
    reg [3:0]  seen_seq;
    reg [3:0]  seen_rst;
    reg        seen_txd;

    task reset_ctx;
        input integer c;
        begin
            d_addr[c]       <= 7'd0;
            d_cfg[c]        <= 1'b0;
            d_cfg_on[c]     <= 1'b0;
            d_proto[c]      <= 8'd0;
            d_proto_seen[c] <= 1'b0;
            d_led[c]        <= 8'd0;
            d_led_seen[c]   <= 1'b0;
            d_addr_pend_v[c]<= 1'b0;
            d_addr_pend[c]  <= 7'd0;
            d_cstage[c]     <= CS_IDLE;
            d_resp_len[c]   <= 8'd0;
            d_resp_off[c]   <= 8'd0;
            d_resp_tog[c]   <= 1'b1;
            d_ep0_await[c]  <= 1'b0;
            d_ep0_txlen[c]  <= 8'd0;
            d_out_stall[c]  <= 1'b0;
            d_out_is_led[c] <= 1'b0;
            d_status_stall[c] <= 1'b0;
            q_head[c]       <= 3'd0;
            q_tail[c]       <= 3'd0;
            q_cnt[c]        <= 4'd0;
            ep_tog[c]       <= 1'b0;
            ep_await[c]     <= 1'b0;
            dup_await[c]    <= 1'b0;
            pending_rep[c]  <= 64'd0;
            pending_len[c]  <= 4'd0;
            last_rep[c]     <= 64'd0;
            last_len[c]     <= 4'd0;
            max_ep0_len[c]  <= 0;
            status_naks[c]  <= 0;
        end
    endtask

    task dev_reset_state;
        begin
            for (di = 0; di < 4; di = di + 1) begin
                reset_ctx(di);
                ep1_polls[di] <= 0;
                ep2_polls[di] <= 0;
                ep1_naks[di]  <= 0;
                reports_sent[di] <= 0;
                ctx_pkts[di]  <= 0;
                ctx_setups[di] <= 0;
            end
            skip_next_in <= 4'b0000;
            inject_dup   <= 4'b0000;
            stall_led    <= 4'b0000;
            stall_ep1    <= 4'b0000;
            tok_vld <= 1'b0;
            tok_ctx <= 2'd0;
            tok_pid <= 4'd0;
            tok_addr<= 7'd0;
            tok_ep  <= 4'd0;
            last_tx_valid <= 1'b0;
            last_tx_ls <= 1'b0;
            last_tx_ctx <= 2'd0;
            root_setups <= 0;
            child_setups <= 0;
            bad_pkts <= 0;
            pre_pkts <= 0; fs_pkts <= 0;
            hub_pkts <= 0; child_pkts <= 0;
            pre_to_hub <= 0; pre_sof_err <= 0;
            ack_speed_err <= 0; bad_speed_pkts <= 0;
            sof_count <= 0;
            last_sof_frame <= 11'd0;
            for (di = 0; di < 64; di = di + 1) begin
                root_setup_log[di]  <= 64'd0;
                child_setup_log[di] <= 64'd0;
            end
            for (di = 0; di < 128; di = di + 1)
                ctx_setup_log[di] <= 64'd0;
            for (di = 0; di < 128; di = di + 1)
                ctx_setup_log[128 + di] <= 64'd0;
            for (di = 0; di < 16; di = di + 1)
                sof_frames[di] <= 11'd0;
            for (di = 0; di < 32; di = di + 1) begin
                q_data[di] <= 64'd0;
                q_len[di]  <= 4'd0;
            end
            for (di = 0; di < 256; di = di + 1) begin
                resp_mem[di] <= 8'd0;
                resp_mem[256 + di] <= 8'd0;
            end
            fs_to_ls_err <= 0;
            for (di = 1; di <= 4; di = di + 1) begin
                port_reset_cmds[di] <= 0;
                port_status_polls[di] <= 0;
                port_powered[di]   <= 1'b0;
                port_enable[di]    <= 1'b0;
                port_reset[di]     <= 1'b0;
                port_low_speed[di] <= 1'b0;
                change_conn[di]    <= 1'b0;
                change_enable[di]  <= 1'b0;
                change_reset[di]   <= 1'b0;
                conn_prev[di]      <= 1'b0;
                port_reset_cnt[di] <= 16'd0;
            end
        end
    endtask

    task put_rep_desc;
        input integer c;
        input [2:0] mode;
        integer b;
        begin
            b = c * 128;
            for (b = c * 128; b < c * 128 + 8; b = b + 1)
                resp_mem[b] = 8'd0;
            b = c * 128;
            case (mode)
            3'd1: begin
                // Consumer Control: Usage Page Consumer, Usage 0x01
                resp_mem[b+0] = 8'h05; resp_mem[b+1] = 8'h0C;
                resp_mem[b+2] = 8'h09; resp_mem[b+3] = 8'h01;
                resp_mem[b+4] = 8'hA1; resp_mem[b+5] = 8'h01;
            end
            3'd2: begin
                // Joystick (canonical prefix with usage 0x04)
                resp_mem[b+0] = 8'h05; resp_mem[b+1] = 8'h01;
                resp_mem[b+2] = 8'h09; resp_mem[b+3] = 8'h04;
                resp_mem[b+4] = 8'hA1; resp_mem[b+5] = 8'h01;
            end
            3'd3: begin
                // intentionally short (2 bytes)
                resp_mem[b+0] = 8'h05; resp_mem[b+1] = 8'h01;
            end
            default: begin
                // Game Pad: Usage Page Generic Desktop, Usage 0x05
                resp_mem[b+0] = 8'h05; resp_mem[b+1] = 8'h01;
                resp_mem[b+2] = 8'h09; resp_mem[b+3] = 8'h05;
                resp_mem[b+4] = 8'hA1; resp_mem[b+5] = 8'h01;
            end
            endcase
        end
    endtask

    task do_setup;
        input integer c;
        input [63:0] pay;
        input [7:0]  plen;
        reg [7:0]  bm, rq;
        reg [15:0] wval, widx, wlen;
        reg [15:0] ps, pc;
        reg [7:0]  dlen, desc_type;
        reg [15:0] feat;
        reg [7:0]  pnum;
        reg        req_stall;
        reg        is_rep;
        integer    ci;
        begin
            bm   = pay[7:0];
            rq   = pay[15:8];
            wval = pay[31:16];
            widx = pay[47:32];
            wlen = pay[63:48];
            ci   = c * 128;
            req_stall = 1'b0;
            is_rep = (bm == 8'h81 && rq == 8'h06 &&
                      wval[15:8] == 8'h22 && hid_ctx_f(c));
            d_status_stall[c] <= 1'b0;
            if (plen != 8'd8) bad_pkts <= bad_pkts + 1;
            if (c == 0) begin
                if (root_setups < 64) root_setup_log[root_setups] <= pay;
                root_setups <= root_setups + 1;
            end else begin
                if (child_setups < 64) child_setup_log[child_setups] <= pay;
                child_setups <= child_setups + 1;
            end
            if (ctx_setups[c] < 64)
                ctx_setup_log[c*64 + ctx_setups[c]] <= pay;
            ctx_setups[c] <= ctx_setups[c] + 1;
            tok_vld <= 1'b0;
            d_out_is_led[c] <= 1'b0;
            d_out_stall[c]  <= 1'b0;

            if (ctl_stall_ctx[c]) begin
                tok_vld <= 1'b0;
                tx_handshake_c(4'hE, c);       // STALL all control for this ctx
            end else if (hub_stall && c == 0 && !root_kbd_mode) begin
                tok_vld <= 1'b0;
                tx_handshake_c(4'hE, c);       // forced STALL for reinit tests
            end else if (root_dev8_fail_left != 8'd0 &&
                         c == 0 && !root_kbd_mode &&
                         bm == 8'h80 && rq == 8'h06 &&
                         wval[15:8] == 8'h01 && wlen == 16'd8) begin
                root_dev8_fail_left <= root_dev8_fail_left - 8'd1;
                tok_vld <= 1'b0;
                tx_handshake_c(4'hE, c);       // temporary STALL root DEV8
            end else if (is_rep && rep_mode[c] == 3'd4) begin
                tok_vld <= 1'b0;
                tx_handshake_c(4'hE, c);       // STALL report descriptor only
            end else begin
            if (getstat_stall && c == 0 && bm == 8'hA3 && rq == 8'h00) begin
                d_cstage[c] <= CS_SIN;
                d_status_stall[c] <= 1'b1;
            end else if (is_rep) begin
                if (cfg_two_generic && kind_f(c) == 2'd3) begin
                    if (widx[7:0] == 8'd0) begin
                        put_rep_desc(c, 3'd1);   // iface0: Consumer Control
                    end else begin
                        put_rep_desc(c, 3'd0);   // iface1: Game Pad
                    end
                    dlen = 8'd6;
                end else begin
                    put_rep_desc(c, rep_mode[c]);
                    dlen = (rep_mode[c] == 3'd3) ? 8'd2 : 8'd6;
                end
                setup_read_resp(c, dlen, wlen);
            end else if ((bm == 8'h80 || bm == 8'hA0) && rq == 8'h06) begin
                desc_type = wval[15:8];
                if (desc_type == 8'h01) begin
                    put_dev_desc(c);
                    dlen = 8'd18;
                    if (c == 0 && !root_kbd_mode && wlen == 16'd8 &&
                        root_dev8_short_left != 8'd0) begin
                        root_dev8_short_left <= root_dev8_short_left - 8'd1;
                        setup_read_resp(c, 8'd7, wlen);
                    end else begin
                        setup_read_resp(c, dlen, wlen);
                    end
                end else if (desc_type == 8'h02) begin
                    put_cfg_desc(c);
                    dlen = cfg_len_f(c);
                    setup_read_resp(c, dlen, wlen);
                end else if (desc_type == 8'h29 && c == 0 && !root_kbd_mode) begin
                    put_hub_desc(c);
                    dlen = 8'd9;
                    setup_read_resp(c, dlen, wlen);
                end else begin
                    setup_read_resp(c, 8'd0, wlen);
                end
            end else if (rq == 8'h00 && bm == 8'h80 && hid_ctx_f(c)) begin
                // GET_STATUS device (root HID or downstream HID child)
                resp_mem[ci+0] = 8'h00; resp_mem[ci+1] = 8'h00;
                setup_read_resp(c, 8'd2, wlen);
            end else if (bm == 8'hA3 && rq == 8'h00 && c == 0 && !root_kbd_mode) begin
                pnum = widx[7:0];
                if (pnum >= 8'd1 && pnum <= 8'd4)
                    port_status_polls[pnum] = port_status_polls[pnum] + 1;
                ps = port_status_f(pnum);
                pc = port_change_f(pnum);
                resp_mem[ci+0] = ps[7:0];
                resp_mem[ci+1] = ps[15:8];
                resp_mem[ci+2] = pc[7:0];
                resp_mem[ci+3] = pc[15:8];
                if (status_short_left != 8'd0) begin
                    status_short_left <= status_short_left - 8'd1;
                    setup_read_resp(c, status_short_len, wlen);
                end else begin
                    setup_read_resp(c, status_resp_len, wlen);
                end
            end else if (bm == 8'h00 && rq == 8'h05) begin
                // SET_ADDRESS
                d_addr_pend[c]   <= wval[6:0];
                d_addr_pend_v[c] <= 1'b1;
                d_cstage[c]      <= CS_SIN;
            end else if (bm == 8'h00 && rq == 8'h09) begin
                // SET_CONFIGURATION
                d_cfg[c]    <= (wval[7:0] != 8'd0);
                d_cfg_on[c] <= (wval[7:0] != 8'd0);
                d_cstage[c] <= CS_SIN;
            end else if (bm == 8'h23 && rq == 8'h03 && c == 0 && !root_kbd_mode) begin
                // hub SET_FEATURE
                pnum = widx[7:0];
                feat = wval;
                if (pnum >= 8'd1 && pnum <= 8'd4) begin
                    if (feat == 16'd8) begin
                        port_powered[pnum] <= 1'b1;
                    end else if (feat == 16'd4) begin
                        port_reset_cmds[pnum] = port_reset_cmds[pnum] + 1;
                        if (port_powered[pnum] &&
                            (((pnum == 8'd1) && port1_connected) ||
                             ((pnum == 8'd2) && port2_connected) ||
                             ((pnum == 8'd3) && port3_connected))) begin
                            port_reset[pnum]     <= 1'b1;
                            port_enable[pnum]    <= 1'b0;
                            change_reset[pnum]   <= 1'b0;
                            change_enable[pnum]  <= 1'b0;
                            port_reset_cnt[pnum] <= reset_delay_cycles;
                            reset_ctx(pnum);
                        end else if (pnum >= 8'd2 && pnum <= 8'd4) begin
                            // no device on this port
                            port_reset[pnum] <= 1'b0;
                        end
                    end else if (feat == 16'd1) begin
                        if (port_powered[pnum] &&
                            (((pnum == 8'd1) && port1_connected) ||
                             ((pnum == 8'd2) && port2_connected) ||
                             ((pnum == 8'd3) && port3_connected)))
                            port_enable[pnum] <= 1'b1;
                    end
                end
                d_cstage[c] <= CS_SIN;
            end else if (bm == 8'h23 && rq == 8'h01 && c == 0 && !root_kbd_mode) begin
                // hub CLEAR_FEATURE
                pnum = widx[7:0];
                feat = wval;
                if (pnum >= 8'd1 && pnum <= 8'd4) begin
                    if (feat == 16'd16) change_conn[pnum]   <= 1'b0;
                    else if (feat == 16'd17) change_enable[pnum] <= 1'b0;
                    else if (feat == 16'd20) change_reset[pnum]  <= 1'b0;
                    else if (feat == 16'd1) begin
                        if (!((port1_en_hold && pnum == 8'd1) ||
                              (port2_en_hold && pnum == 8'd2)))
                            port_enable[pnum] <= 1'b0;
                    end
                    else if (feat == 16'd4) begin
                        // ClearFeature(PORT_RESET) is undefined (SetFeature-only):
                        // accept SETUP (ACK DATA0), then STALL the status IN.
                        req_stall = 1'b1;
                        clear_feat4_cmds = clear_feat4_cmds + 1;
                        d_cstage[c] <= CS_SIN;
                        d_status_stall[c] <= 1'b1;
                    end
                    else if (feat == 16'd8)  begin
                        port_powered[pnum]   <= 1'b0;
                        port_enable[pnum]    <= 1'b0;
                        port_reset[pnum]     <= 1'b0;
                        port_low_speed[pnum] <= 1'b0;
                    end
                end
                d_cstage[c] <= CS_SIN;
            end else if (bm == 8'h21 && rq == 8'h0B &&
                         hid_ctx_f(c) &&
                         (kind_f(c) == 2'd1 || kind_f(c) == 2'd2)) begin
                // SET_PROTOCOL (boot keyboard / boot mouse)
                d_proto[c]      <= wval[7:0];
                d_proto_seen[c] <= 1'b1;
                d_cstage[c]     <= CS_SIN;
            end else if (bm == 8'h21 && rq == 8'h09 &&
                         hid_ctx_f(c) && kind_f(c) == 2'd1) begin
                // SET_REPORT (LED, keyboard only)
                if (wval == 16'h0200 && wlen >= 16'd1) begin
                    d_cstage[c]     <= CS_DOUT;
                    d_out_is_led[c] <= 1'b1;
                    if (stall_led[c]) d_out_stall[c] <= 1'b1;
                end else begin
                    d_cstage[c] <= CS_SIN;
                end
            end else if (bm == 8'h21 && rq == 8'h0A && hid_ctx_f(c)) begin
                // SET_IDLE
                d_cstage[c] <= CS_SIN;
            end else begin
                // unknown request: accept SETUP, status IN with ZLP
                d_cstage[c] <= CS_SIN;
            end
            tok_vld <= 1'b0;
            tx_handshake_c(4'h2, c);   // ACK SETUP DATA0
            end
        end
    endtask

    task do_in;
        input integer c;
        input [3:0] ep;
        reg [7:0]  len, mps, rem;
        reg [63:0] qrep;
        reg [3:0]  ql;
        reg [4:0]  qi;
        begin
            if (ep == 4'd0) begin
                mps = (c == 0) ? root_mps_cfg : 8'd8;
                if (mps == 8'd0) mps = 8'd8;
                if (d_cstage[c] == CS_DIN) begin
                    if (d_resp_off[c] < d_resp_len[c]) begin
                        rem = d_resp_len[c] - d_resp_off[c];
                        len = (rem > mps) ? mps : rem;
                    end else begin
                        rem = 8'd0;
                        len = 8'd0;
                    end
                    d_ep0_await[c] <= 1'b1;
                    d_ep0_txlen[c] <= len;
                    if (len > max_ep0_len[c]) max_ep0_len[c] = len;
                    tx_data_resp(d_resp_tog[c] ? 4'hB : 4'h3, c,
                                 d_resp_off[c], len);
                end else if (d_cstage[c] == CS_SIN) begin
                    if (d_status_stall[c]) begin
                        // keep STALLing every status IN until a new SETUP
                        // clears d_status_stall
                        tx_handshake_c(4'hE, c);   // STALL on status IN
                    end else if (status_nak_left[c] != 8'd0) begin
                        status_nak_left[c] <= status_nak_left[c] - 8'd1;
                        status_naks[c] = status_naks[c] + 1;
                        tx_handshake_c(4'hA, c);   // NAK status IN retry
                    end else begin
                        d_ep0_await[c] <= 1'b1;
                        d_ep0_txlen[c] <= 8'd0;
                        tx_data_c(4'hB, 64'd0, 8'd0, c);
                    end
                end else begin
                    tx_handshake_c(4'hA, c);   // NAK in other stages
                end
                tok_vld <= 1'b0;
            end else if ((ep == 4'd1 ||
                          (ep == 4'd2 && cfg_two_generic)) && hid_ctx_f(c)) begin
                if (ep == 4'd1) ep1_polls[c] = ep1_polls[c] + 1;
                else            ep2_polls[c] = ep2_polls[c] + 1;
                if (child_mute || mute_ctx[c]) begin
                    tok_vld <= 1'b0;   // no response: host poll IN times out
                end else if (stall_ep1[c]) begin
                    tx_handshake_c(4'hE, c);   // STALL
                end else if (ep_await[c]) begin
                    tx_data_c(ep_tog[c] ? 4'hB : 4'h3, pending_rep[c],
                              {4'd0, pending_len[c]}, c);
                end else if (skip_next_in[c]) begin
                    skip_next_in[c] <= 1'b0;
                end else if (inject_dup[c]) begin
                    inject_dup[c] <= 1'b0;
                    dup_await[c]  <= 1'b1;
                    tx_data_c(ep_tog[c] ? 4'h3 : 4'hB, last_rep[c],
                              {4'd0, last_len[c]}, c);
                end else if (q_cnt[c] > 0) begin
                    qi = c * 8 + q_head[c];
                    qrep = q_data[qi];
                    ql   = q_len[qi];
                    pending_rep[c] <= qrep;
                    pending_len[c] <= ql;
                    ep_await[c]    <= 1'b1;
                    tx_data_c(ep_tog[c] ? 4'hB : 4'h3, qrep, {4'd0, ql}, c);
                end else begin
                    ep1_naks[c] = ep1_naks[c] + 1;
                    tx_handshake_c(4'hA, c);   // NAK
                end
                tok_vld <= 1'b0;
            end else begin
                tx_handshake_c(4'hE, c);       // STALL
                tok_vld <= 1'b0;
            end
        end
    endtask

    task do_ack;
        input integer c;
        reg [7:0] newoff, mps;
        begin
            if (d_ep0_await[c]) begin
                d_ep0_await[c] <= 1'b0;
                if (d_cstage[c] == CS_DIN) begin
                    mps = (c == 0) ? root_mps_cfg : 8'd8;
                    if (mps == 8'd0) mps = 8'd8;
                    newoff = d_resp_off[c] + d_ep0_txlen[c];
                    d_resp_off[c] <= newoff;
                    d_resp_tog[c] <= ~d_resp_tog[c];
                    if (d_ep0_txlen[c] < mps || newoff >= d_resp_len[c])
                        d_cstage[c] <= CS_SOUT;
                end else if (d_cstage[c] == CS_SIN) begin
                    if (d_addr_pend_v[c]) begin
                        d_addr[c]        <= d_addr_pend[c];
                        d_addr_pend_v[c] <= 1'b0;
                    end
                    d_cstage[c] <= CS_IDLE;
                end
            end
            if (ep_await[c]) begin
                ep_await[c]    <= 1'b0;
                ep_tog[c]      <= ~ep_tog[c];
                last_rep[c]    <= pending_rep[c];
                last_len[c]    <= pending_len[c];
                q_head[c]      <= (q_head[c] + 3'd1) & 3'd7;
                q_cnt[c]       <= q_cnt[c] - 4'd1;
                reports_sent[c] = reports_sent[c] + 1;
            end
            if (dup_await[c])
                dup_await[c] <= 1'b0;
        end
    endtask

    // packet handler: called from the main sequential block
    task process_pkt;
        reg [3:0]  pid;
        reg [7:0]  b0;
        reg [10:0] fld;
        reg [6:0]  ta;
        reg [3:0]  te;
        reg [127:0] pay;
        reg [7:0]  plen;
        reg [15:0] c16;
        reg        crc_ok;
        integer    c, i, ci;
        reg        routed;
        begin
            if (rx_pkt_err || rx_pkt_n < 8'd1) begin
                bad_pkts = bad_pkts + 1;
            end else begin
                b0  = rx_buf[0];
                pid = b0[3:0];
                if (b0[7:4] !== ~b0[3:0]) begin
                    bad_pkts = bad_pkts + 1;
                end else begin
                    // packet counters by speed / PRE
                    if (rx_pkt_ls) pre_pkts = pre_pkts + 1;
                    else           fs_pkts  = fs_pkts + 1;
                    case (pid)
                    4'hD, 4'h1, 4'h9, 4'h5: begin   // SETUP/OUT/IN/SOF
                        if (rx_pkt_n != 8'd3) begin
                            bad_pkts = bad_pkts + 1;
                        end else begin
                            fld = {rx_buf[2][2:0], rx_buf[1]};
                            crc_ok = (crc5_of(fld) === rx_buf[2][7:3]);
                            if (!crc_ok) begin
                                bad_pkts = bad_pkts + 1;
                            end else if (pid == 4'h5) begin
                                if (rx_pkt_pre || rx_pkt_ls) pre_sof_err = pre_sof_err + 1;
                                else begin
                                    sof_frames[sof_count & 15] <= fld;
                                    sof_count      = sof_count + 1;
                                    last_sof_frame <= fld;
                                end
                            end else begin
                                ta = fld[6:0];
                                te = {rx_buf[2][2:0], rx_buf[1][7]};
                                // route: PRE/LS -> matching LS child (1..3);
                                // FS -> root address or matching FS child
                                routed = 1'b0;
                                c = 0;
                                if (rx_pkt_ls) begin
                                    for (ci = 1; ci <= 3; ci = ci + 1) begin
                                        if (!routed && dev_ls[ci] &&
                                            port_live_f(ci) &&
                                            (ta == d_addr[ci])) begin
                                            c = ci; routed = 1'b1;
                                        end
                                    end
                                end else begin
                                    if (ta == d_addr[0]) begin
                                        c = 0; routed = 1'b1;
                                    end else begin
                                        for (ci = 1; ci <= 3; ci = ci + 1) begin
                                            if (!routed && port_live_f(ci) &&
                                                (ta == d_addr[ci])) begin
                                                if (!dev_ls[ci]) begin
                                                    c = ci; routed = 1'b1;
                                                end else begin
                                                    // FS packet to an LS child
                                                    fs_to_ls_err = fs_to_ls_err + 1;
                                                end
                                            end
                                        end
                                    end
                                end
                                if (rx_pkt_ls && ta == d_addr[0])
                                    pre_to_hub = pre_to_hub + 1;
                                if (routed) begin
                                    if (c == 0) hub_pkts = hub_pkts + 1;
                                    else        child_pkts = child_pkts + 1;
                                    ctx_pkts[c] = ctx_pkts[c] + 1;
                                    tok_vld  <= 1'b1;
                                    tok_ctx  <= c;
                                    tok_pid  <= pid;
                                    tok_addr <= ta;
                                    tok_ep   <= te;
                                    if (pid == 4'h9) begin   // IN
                                        do_in(c, te);
                                    end
                                end else begin
                                    tok_vld <= 1'b0;
                                end
                            end
                        end
                    end
                    4'h3, 4'hB: begin              // DATA0/DATA1
                        if (rx_pkt_n < 8'd3) begin
                            bad_pkts = bad_pkts + 1;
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
                                bad_pkts = bad_pkts + 1;
                                tok_vld <= 1'b0;
                            end else if (tok_vld) begin
                                c = tok_ctx;
                                if (((c >= 1) && dev_ls[c] &&
                                     !(rx_pkt_ls && rx_pkt_pre)) ||
                                    ((c >= 1) && !dev_ls[c] && rx_pkt_ls) ||
                                    ((c == 0) && rx_pkt_ls)) begin
                                    // DATA packet speed/PRE does not match device
                                    bad_speed_pkts = bad_speed_pkts + 1;
                                    if (rx_pkt_ls && c == 0)
                                        pre_to_hub = pre_to_hub + 1;
                                    tok_vld <= 1'b0;
                                end else begin
                                if (c == 0) hub_pkts = hub_pkts + 1;
                                else        child_pkts = child_pkts + 1;
                                ctx_pkts[c] = ctx_pkts[c] + 1;
                                if (rx_pkt_ls && c == 0) pre_to_hub = pre_to_hub + 1;
                                if (tok_addr == d_addr[c] && tok_ep == 4'd0) begin
                                    if (tok_pid == 4'hD && pid == 4'h3 &&
                                        plen == 8'd8) begin
                                        do_setup(c, pay[63:0], plen);
                                    end else if (tok_pid == 4'h1 && pid == 4'hB) begin
                                        if (d_cstage[c] == CS_DOUT) begin
                                            if (d_out_stall[c]) begin
                                                d_out_stall[c] <= 1'b0;
                                                d_cstage[c]    <= CS_IDLE;
                                                tx_handshake_c(4'hE, c); // STALL
                                            end else begin
                                                if (d_out_is_led[c] && plen >= 8'd1) begin
                                                    d_led[c]      <= pay[7:0];
                                                    d_led_seen[c] <= 1'b1;
                                                end
                                                d_cstage[c] <= CS_SIN;
                                                tx_handshake_c(4'h2, c);
                                            end
                                        end else if (d_cstage[c] == CS_SOUT) begin
                                            if (plen == 8'd0) begin
                                                d_cstage[c] <= CS_IDLE;
                                                tx_handshake_c(4'h2, c);
                                            end else begin
                                                // non-zero status OUT: do not ACK
                                                bad_pkts = bad_pkts + 1;
                                            end
                                        end else begin
                                            tx_handshake_c(4'hA, c); // NAK? unexpected
                                        end
                                    end else begin
                                        tx_handshake_c(4'hA, c);
                                    end
                                end
                                tok_vld <= 1'b0;
                                end
                            end else begin
                                tok_vld <= 1'b0;
                            end
                        end
                    end
                    4'h2: begin                    // ACK from host
                        if (rx_pkt_n != 8'd1) begin
                            bad_pkts = bad_pkts + 1;
                        end else if (last_tx_valid) begin
                            if (rx_pkt_ls == last_tx_ls) begin
                                if (last_tx_ctx) child_pkts = child_pkts + 1;
                                else             hub_pkts   = hub_pkts + 1;
                                if (rx_pkt_ls && !last_tx_ctx) pre_to_hub = pre_to_hub + 1;
                                do_ack(last_tx_ctx);
                                last_tx_valid <= 1'b0;
                            end else begin
                                ack_speed_err = ack_speed_err + 1;
                            end
                        end
                    end
                    4'hA, 4'hE: ;                  // NAK/STALL from host
                    default: bad_pkts = bad_pkts + 1;
                    endcase
                end
            end
        end
    endtask

    // ------------------------------------------------------------ main sequential block
    always @(posedge clk) begin
        cyc_now = cyc_now + 1;
        if (seen_txd != tx_done_tgl) begin
            seen_txd <= tx_done_tgl;
            tx_req   <= 1'b0;
        end
        if (seen_rst != rst_seq) begin
            seen_rst <= rst_seq;
            dev_reset_state;
        end else begin
            // port 1 connection tracking and reset completion
            if (port_powered[1] && port1_connected) begin
                if (!conn_prev[1]) begin
                    conn_prev[1]   <= 1'b1;
                    change_conn[1] <= 1'b1;
                end
            end else begin
                if (conn_prev[1]) begin
                    conn_prev[1]   <= 1'b0;
                    change_conn[1] <= 1'b1;
                    port_enable[1] <= 1'b0;
                    port_reset[1]  <= 1'b0;
                    port_low_speed[1] <= 1'b0;
                    reset_ctx(1);
                end
            end

            // port 2 connection tracking and reset completion
            if (port_powered[2] && port2_connected) begin
                if (!conn_prev[2]) begin
                    conn_prev[2]   <= 1'b1;
                    change_conn[2] <= 1'b1;
                end
            end else begin
                if (conn_prev[2]) begin
                    conn_prev[2]   <= 1'b0;
                    change_conn[2] <= 1'b1;
                    port_enable[2] <= 1'b0;
                    port_reset[2]  <= 1'b0;
                    port_low_speed[2] <= 1'b0;
                    reset_ctx(2);
                end
            end

            // port 3 connection tracking (ignored/quarantined extra port;
            // never owns the shared child context)
            if (port_powered[3] && port3_connected) begin
                if (!conn_prev[3]) begin
                    conn_prev[3]   <= 1'b1;
                    change_conn[3] <= 1'b1;
                end
            end else if (conn_prev[3]) begin
                conn_prev[3]      <= 1'b0;
                change_conn[3]    <= 1'b1;
                port_enable[3]    <= 1'b0;
                port_reset[3]     <= 1'b0;
                port_low_speed[3] <= 1'b0;
                reset_ctx(3);
            end

            if (port_reset[1]) begin
                if (force_reset_stuck) begin
                    // test hook: reset never completes on port 1
                end else if (port_reset_cnt[1] == 16'd0) begin
                    port_reset[1]     <= 1'b0;
                    port_enable[1]    <= 1'b1;
                    change_reset[1]   <= 1'b1;
                    change_enable[1]  <= 1'b1;
                    port_low_speed[1] <= dev_ls[1];
                    reset_ctx(1);
                end else begin
                    port_reset_cnt[1] <= port_reset_cnt[1] - 16'd1;
                end
            end

            if (port_reset[2]) begin
                if (force_reset_stuck_p2) begin
                    // test hook: reset never completes on port 2
                end else if (port_reset_cnt[2] == 16'd0) begin
                    port_reset[2]     <= 1'b0;
                    port_enable[2]    <= 1'b1;
                    change_reset[2]   <= 1'b1;
                    change_enable[2]  <= 1'b1;
                    port_low_speed[2] <= dev_ls[2];
                    reset_ctx(2);
                end else begin
                    port_reset_cnt[2] <= port_reset_cnt[2] - 16'd1;
                end
            end

            if (port_reset[3]) begin
                if (port_reset_cnt[3] == 16'd0) begin
                    port_reset[3]     <= 1'b0;
                    port_enable[3]    <= 1'b1;
                    change_reset[3]   <= 1'b1;
                    change_enable[3]  <= 1'b1;
                    port_low_speed[3] <= dev_ls[3];
                    reset_ctx(3);
                end else begin
                    port_reset_cnt[3] <= port_reset_cnt[3] - 16'd1;
                end
            end

            if (seen_seq != pkt_seq) begin
                seen_seq <= pkt_seq;
                process_pkt;
            end
        end
    end

    // ------------------------------------------------------------ TX engine
    localparam [2:0]
        TX_IDLE = 3'd0, TX_PRE = 3'd1, TX_BITS = 3'd2,
        TX_SE0  = 3'd3, TX_EOPJ = 3'd4, TX_REL = 3'd5;

    reg [2:0]  tx_state;
    reg [6:0]  tx_cell;
    reg [10:0] tx_bit_idx;
    reg        tx_line_k;
    reg [7:0]  gap_cnt;
    wire [6:0] tx_cell_last = tx_ls_q ? 7'd39 : 7'd4;
    wire [6:0] tx_seq0_last = tx_ls_q ? 7'd79 : 7'd9;
    wire [6:0] tx_eop_last  = tx_ls_q ? 7'd39 : 7'd4;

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
                tx_cell   <= 7'd0;
                tx_state  <= TX_PRE;
            end
        end

        TX_PRE: begin
            if (tx_cell == 6'd1) begin
                tx_cell    <= 7'd0;
                tx_bit_idx <= 11'd0;
                tx_state   <= TX_BITS;
            end else begin
                tx_cell <= tx_cell + 7'd1;
            end
        end

        TX_BITS: begin
            if (tx_cell == 6'd0) begin
                if (tx_bit_idx < tx_nbits) begin
                    if (tx_bits[tx_bit_idx]) begin
                        dev_tx_dp <= ~tx_line_k;
                        dev_tx_dm <=  tx_line_k;
                    end else begin
                        tx_line_k <= ~tx_line_k;
                        dev_tx_dp <=  tx_line_k;
                        dev_tx_dm <= ~tx_line_k;
                    end
                    tx_bit_idx <= tx_bit_idx + 11'd1;
                    tx_cell    <= 7'd1;
                end else begin
                    dev_tx_dp <= 1'b0;
                    dev_tx_dm <= 1'b0;
                    tx_cell   <= 7'd0;
                    tx_state  <= TX_SE0;
                end
            end else if (tx_cell == tx_cell_last) begin
                tx_cell <= 7'd0;
            end else begin
                tx_cell <= tx_cell + 7'd1;
            end
        end

        TX_SE0: begin
            if (tx_cell == tx_seq0_last) begin
                dev_tx_dp <= 1'b1;
                dev_tx_dm <= 1'b0;
                tx_cell   <= 7'd0;
                tx_state  <= TX_EOPJ;
            end else begin
                tx_cell <= tx_cell + 7'd1;
            end
        end

        TX_EOPJ: begin
            if (tx_cell == tx_eop_last) begin
                dev_tx_en   <= 1'b0;
                dev_tx_dp   <= 1'b0;
                dev_tx_dm   <= 1'b0;
                tx_cell     <= 7'd0;
                tx_done_tgl <= ~tx_done_tgl;
                tx_state    <= TX_REL;
            end else begin
                tx_cell <= tx_cell + 7'd1;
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
        cyc_now = 0;
        root_setups = 0; child_setups = 0;
        bad_pkts = 0;
        pre_pkts = 0; fs_pkts = 0; hub_pkts = 0; child_pkts = 0;
        pre_to_hub = 0; pre_sof_err = 0; ack_speed_err = 0; bad_speed_pkts = 0;
        sof_count = 0; last_sof_frame = 11'd0;
        tok_vld = 1'b0; tok_ctx = 2'd0; tok_pid = 4'd0;
        tok_addr = 7'd0; tok_ep = 4'd0;
        last_tx_valid = 1'b0; last_tx_ls = 1'b0; last_tx_ctx = 2'd0;
        d_cfg = 4'b0000; d_cfg_on = 4'b0000;
        d_proto_seen = 4'b0000; d_led_seen = 4'b0000;
        d_addr_pend_v = 4'b0000; d_resp_tog = 4'b1111;
        d_ep0_await = 4'b0000; d_out_stall = 4'b0000; d_out_is_led = 4'b0000;
        d_status_stall = 4'b0000;
        ep_tog = 4'b0000; ep_await = 4'b0000; dup_await = 4'b0000;
        skip_next_in = 4'b0000; inject_dup = 4'b0000; stall_led = 4'b0000;
        stall_ep1 = 4'b0000;
        root_mps_cfg = 8'd8; root_cfg_len = 8'd25; cfg_binterval = 8'd10;
        cfg_scenario = 3'd0; hub_nports_cfg = 3'd2;
        cfg_media_first = 1'b0;
        cfg_mouse_first = 1'b0;
        cfg_two_generic = 1'b0;
        reset_delay_cycles = 16'd40; force_reset_stuck = 1'b0; hub_stall = 1'b0;
        port2_connected = 1'b0;
        getstat_stall = 1'b0;
        child_mute = 1'b0;
        mute_ctx = 4'b0000;
        ctl_stall_ctx = 4'b0000;
        root_kind = 2'd1;
        dev_kind[0] = 2'd0; dev_kind[1] = 2'd1; dev_kind[2] = 2'd1;
        dev_kind[3] = 2'd1;
        for (ii = 0; ii < 4; ii = ii + 1) rep_mode[ii] = 3'd0;
        dev_ls[0] = 1'b0;
        dev_ls[1] = (DOWNSTREAM_LS != 0);
        dev_ls[2] = (DOWNSTREAM_LS != 0);
        dev_ls[3] = (DOWNSTREAM_LS != 0);
        port3_connected = 1'b0;
        port1_en_hold = 1'b0;
        port2_en_hold = 1'b0;
        force_reset_stuck_p2 = 1'b0;
        status_resp_len = 8'd4;
        status_short_left = 8'd0;
        status_short_len = 8'd2;
        status_reset_hold = 4'd0;
        status_enable_hold = 4'd0;
        root_dev8_fail_left = 8'd0;
        root_dev8_short_left = 8'd0;
        fs_to_ls_err = 0;
        clear_feat4_cmds = 0;
        for (ii = 0; ii < 4; ii = ii + 1) begin
            d_addr[ii] = 7'd0; d_proto[ii] = 8'd0; d_led[ii] = 8'd0;
            d_addr_pend[ii] = 7'd0; d_cstage[ii] = CS_IDLE;
            d_resp_len[ii] = 8'd0; d_resp_off[ii] = 8'd0;
            d_ep0_txlen[ii] = 8'd0;
            q_head[ii] = 3'd0; q_tail[ii] = 3'd0; q_cnt[ii] = 4'd0;
            pending_rep[ii] = 64'd0; pending_len[ii] = 4'd0;
            last_rep[ii] = 64'd0; last_len[ii] = 4'd0;
            ep1_polls[ii] = 0; ep2_polls[ii] = 0;
            ep1_naks[ii] = 0; reports_sent[ii] = 0;
            ctx_pkts[ii] = 0; ctx_setups[ii] = 0;
            status_nak_left[ii] = 8'd0; status_naks[ii] = 0;
            max_ep0_len[ii] = 0;
        end
        for (ii = 0; ii < 64; ii = ii + 1) begin
            root_setup_log[ii] = 64'd0; child_setup_log[ii] = 64'd0;
        end
        for (ii = 0; ii < 256; ii = ii + 1) ctx_setup_log[ii] = 64'd0;
        for (ii = 0; ii < 16; ii = ii + 1)
            sof_frames[ii] = 11'd0;
        for (ii = 0; ii < 32; ii = ii + 1) begin
            q_data[ii] = 64'd0; q_len[ii] = 4'd0;
        end
        for (ii = 0; ii < 512; ii = ii + 1) resp_mem[ii] = 8'd0;
        for (ii = 1; ii <= 4; ii = ii + 1) begin
            port_reset_cmds[ii] = 0; port_status_polls[ii] = 0;
            port_powered[ii] = 1'b0; port_enable[ii] = 1'b0;
            port_reset[ii] = 1'b0; port_low_speed[ii] = 1'b0;
            change_conn[ii] = 1'b0; change_enable[ii] = 1'b0;
            change_reset[ii] = 1'b0; conn_prev[ii] = 1'b0;
            port_reset_cnt[ii] = 16'd0;
        end
        for (ii = 0; ii < 32; ii = ii + 1) rx_buf[ii] = 8'd0;
        for (ii = 0; ii < 80; ii = ii + 1) tx_pkt_bytes[ii] = 8'd0;
        for (ii = 0; ii < 1024; ii = ii + 1) tx_bits[ii] = 8'd0;

        rx_active = 1'b0; rx_eop_wait = 1'b0; rx_pre_wait = 1'b0;
        eop_len = 8'd0; prev_j = 1'b1; dec_phase = 6'd0; dec_last = 6'd4;
        prev_samp_k = 1'b0; sync_i = 4'd0; rx_ones = 3'd0;
        rx_shift = 8'd0; rx_bitpos = 3'd0; rx_bcnt = 6'd0;
        rx_err_f = 1'b0; rx_ls_pkt = 1'b0; rx_pre_pkt = 1'b0;
        pre_j_seen = 1'b0; pre_to_cnt = 12'd0;
        se0_cnt = 16'd0; se0_rst_sent = 1'b0;
        pkt_seq = 4'd0; rx_pkt_n = 8'd0; rx_pkt_err = 1'b0;
        rx_pkt_ls = 1'b0; rx_pkt_pre = 1'b0;
        rst_seq = 4'd0; seen_seq = 4'd0; seen_rst = 4'd0;
        seen_txd = 1'b0;

        tx_req = 1'b0; tx_done_tgl = 1'b0; tx_nbits = 11'd0;
        tx_ls_q = 1'b0; last_tx_ctx_r = 4'd0;
        tx_state = TX_IDLE; tx_cell = 7'd0; tx_bit_idx = 11'd0;
        tx_line_k = 1'b0; gap_cnt = 8'd0;
    end

endmodule

`default_nettype wire



