`default_nettype none
//============================================================================
// usb_host_ser.v -- minimal Full-Speed USB 1.1 host on the serial-mode PHY
//                   (raw DP/DM levels, 60 MHz clock, ser_fs_link + usb_sie).
//
// G1 scope: one directly attached FS HID boot keyboard, no hub.
//   * bus reset: SE0 driven directly on tx_en/tx_dp/tx_dm while ser_fs_link
//     is held in reset, for exactly BUS_RESET_CYCLES clocks
//   * recovery: wait for idle J for RESET_REC_CYCLES; K (low-speed idle) is
//     not supported -> conerr/dbg=15, wait for J and restart
//   * enumeration: SET_ADDRESS(1) -> SET_CONFIGURATION(1) ->
//     SET_PROTOCOL(boot, iface 0) -> SET_REPORT(NumLock LED on, 1 byte 0x01)
//   * RUN: SOF every SOF_CYCLES (frame 11 bit) and EP1 IN poll every
//     POLL_CYCLES (toggle); 8-byte report is published with a 1-clock pulse
//   * NAK is normal (no action); STALL / timeout increment an error counter,
//     after RUN_ERR_LIMIT consecutive errors conerr is raised and the bus is
//     reset / re-enumerated (the host never hangs)
//
// No ULPI registers, no phy_* telemetry, no speed probing: in 6-pin serial
// mode the PHY is a dumb transceiver (FunctionControl 0x45 for FS host).
//
// Reset: rst active high, synchronous, same convention as ser_fs_link /
// usb_sie.  All registers reset synchronously.
//
// dbg[3:0]: 1 reset, 2 addr, 3 cfg, 4 proto, 5 led, 6 run, 15 err.
//============================================================================

module usb_host_ser #(
    parameter integer BUS_RESET_CYCLES     = 3000000,   // 50 ms @60MHz
    parameter integer RESET_REC_CYCLES     = 600000,    // 10 ms TRSTRCY
    parameter integer ADDR_REC_CYCLES      = 120000,    // 2 ms after SET_ADDRESS
    parameter integer SOF_CYCLES           = 60000,     // 1 ms
    parameter integer POLL_CYCLES          = 600000,    // 10 ms
    parameter integer CTL_RETRY_DLY_CYCLES = 120000     // 2 ms status retry pause
) (
    input  wire        clk,
    input  wire        rst,

    // ---- serial-mode PHY pads ----
    input  wire        rx_dp,
    input  wire        rx_dm,
    input  wire        rx_rcv,
    output wire        tx_en,
    output wire        tx_dp,
    output wire        tx_dm,

    // ---- HID outputs ----
    output reg  [1:0]  typ,             // 0 none, 1 keyboard (G1)
    output reg         report,          // 1-clock pulse per new report
    output wire        conerr,
    output reg  [7:0]  key_modifiers,
    output reg  [7:0]  key1, key2, key3, key4,
    output reg  [7:0]  mouse_btn,
    output reg  signed [7:0] mouse_dx, mouse_dy,
    output reg         game_l, game_r, game_u, game_d,
    output reg         game_a, game_b, game_x, game_y,
    output reg         game_sel, game_sta,
    output wire [63:0] dbg_hid_report,
    output reg  [3:0]  dbg,             // 1 reset, 2 addr, 3 cfg, 4 proto,
                                        // 5 led, 6 run, 15 err
    output wire        ok,
    output wire [3:0]  dbg_ctl,
    output wire [2:0]  dbg_sie,
    output wire [2:0]  dbg_link
);

    localparam integer RUN_ERR_LIMIT = 4;
    localparam integer ENUM_ERR_LIMIT = 4;

    localparam [23:0] RST_LAST     = BUS_RESET_CYCLES - 1;
    localparam [23:0] REC_LAST     = RESET_REC_CYCLES - 1;
    localparam [23:0] REC_TO_LAST  = RESET_REC_CYCLES - 1; // no-J timeout in S_REC
    localparam [23:0] ADDR_LAST    = ADDR_REC_CYCLES - 1;
    localparam [23:0] SOF_LAST     = SOF_CYCLES - 1;
    localparam [23:0] POL_LAST = POLL_CYCLES - 1;
    localparam [23:0] DLY_LAST = CTL_RETRY_DLY_CYCLES - 1;

    // ------------------------------------------------------------ sequencer states
    localparam [3:0]
        S_RST    = 4'd0,    // drive SE0, link in reset
        S_REC    = 4'd1,    // release, wait idle J
        S_WAITLS = 4'd2,    // K (LS idle) seen: unsupported, wait for J
        S_ADDR   = 4'd3,    // launch SET_ADDRESS(1)
        S_ADDRW  = 4'd4,
        S_ADDRR  = 4'd5,    // 2 ms recovery after SET_ADDRESS
        S_CFG    = 4'd6,    // launch SET_CONFIGURATION(1)
        S_CFGW   = 4'd7,
        S_PROTO  = 4'd8,    // launch SET_PROTOCOL(boot)
        S_PROTW  = 4'd9,
        S_LED    = 4'd10,   // launch SET_REPORT(LED on)
        S_LEDW   = 4'd11,
        S_RUN    = 4'd12,
        S_ERR    = 4'd13;   // conerr, pause, restart bus reset

    reg [3:0]  pst;
    reg [23:0] rst_cnt;
    reg [23:0] rec_cnt;
    reg [23:0] rec_to_cnt;            // S_REC: clocks without idle J
    reg        rec_armed;             // idle J seen after bus reset
    reg [23:0] pause_cnt;
    reg [3:0]  enum_err;
    reg [6:0]  dev_addr;
    reg [63:0] hid_rep_q;

    // run/SOF-FSM state (declared early: the sequencer checks qf == Q_IDLE)
    localparam [2:0]
        Q_IDLE    = 3'd0,
        Q_SOF_GO  = 3'd1,
        Q_SOFW    = 3'd2,
        Q_POLL_GO = 3'd3,
        Q_POLLW   = 3'd4;
    reg [2:0]  qf;

    // ------------------------------------------------------------ SIE interface
    wire        sie_start;
    wire [1:0]  sie_kind;
    wire [3:0]  sie_ep;
    wire        sie_data1;
    wire [63:0] sie_out_buf;
    wire [3:0]  sie_out_len;

    wire        sie_done;
    wire [1:0]  sie_result;
    wire [7:0]  sie_rx_pid;
    wire [3:0]  sie_rx_len;
    wire [63:0] sie_in_buf;
    wire [2:0]  sie_st;
    // G2.1: LS transaction flag for SIE + link (G2.2 will drive it)
    wire        sie_ls = 1'b0;

    wire [7:0]  sie_tx_data;
    wire        sie_tx_valid;
    wire        sie_tx_last;
    wire        sie_tx_ack;
    wire        sie_tx_done;
    wire        sie_tx_abort;
    wire [7:0]  sie_rx_data;
    wire        sie_rx_valid;
    wire        sie_rx_end;
    wire        sie_rx_err;

    reg         su_start;
    reg  [1:0]  su_kind;
    reg  [3:0]  su_ep;
    reg         su_data1;
    reg  [63:0] su_buf;
    reg  [3:0]  su_len;

    reg         ru_start;
    reg  [1:0]  ru_kind;
    reg  [3:0]  ru_ep;
    reg         ru_data1;
    reg  [63:0] ru_buf;
    reg  [3:0]  ru_len;

    reg  [10:0] frame;

    // control engine owns the SIE during enumeration; run engine owns it in
    // S_REC (SOF keep-alive / TRSTRCY) and S_RUN
    wire own_c = (pst != S_RUN) && (pst != S_REC);

    // only the engine that owns the SIE may start it: a ru_start pulse that
    // is still high on the cycle the sequencer switches to S_WAITLS/S_RST/
    // enumeration (own_c=1) must not reach usb_sie; su_start is 0 in
    // S_REC/S_RUN, so the symmetric gate is just as safe.
    assign sie_start   = (su_start & own_c) | (ru_start & ~own_c);
    assign sie_kind    = own_c ? su_kind  : ru_kind;
    assign sie_ep      = own_c ? su_ep    : ru_ep;
    assign sie_data1   = own_c ? su_data1 : ru_data1;
    assign sie_out_buf = own_c ? su_buf   : ru_buf;
    assign sie_out_len = own_c ? su_len   : ru_len;

    // ------------------------------------------------------------ link + PHY mux
    wire link_oe, link_dp, link_dm;
    wire [2:0] link_st;

    wire force_se0 = (pst == S_RST) & ~rst;
    wire link_rst  = rst | force_se0;
    // SIE is held in reset whenever no legitimate transaction can be active:
    // bus reset, LS-idle error, error pause.  This also kills a SOF that the
    // run engine had already handed to the SIE on the edge the sequencer
    // switched S_REC -> S_WAITLS (the link may postpone its TX while the
    // line is not idle J and would otherwise send it later in S_WAITLS).
    wire sie_rst   = rst | (pst == S_WAITLS) | (pst == S_RST) |
                     (pst == S_ERR) | force_se0;

    ser_fs_link u_link (
        .clk      (clk),
        .rst      (link_rst),
        .ls       (sie_ls),
        .rx_dp    (rx_dp),
        .rx_dm    (rx_dm),
        .rx_rcv   (rx_rcv),
        .tx_oe    (link_oe),
        .tx_dp    (link_dp),
        .tx_dm    (link_dm),
        .tx_valid (sie_tx_valid),
        .tx_data  (sie_tx_data),
        .tx_last  (sie_tx_last),
        .tx_ack   (sie_tx_ack),
        .tx_done  (sie_tx_done),
        .tx_abort (sie_tx_abort),
        .rx_data  (sie_rx_data),
        .rx_valid (sie_rx_valid),
        .rx_end   (sie_rx_end),
        .rx_err   (sie_rx_err),
        .st_dbg   (link_st)
    );

    assign tx_en = force_se0 ? 1'b1 : link_oe;
    assign tx_dp = force_se0 ? 1'b0 : link_dp;
    assign tx_dm = force_se0 ? 1'b0 : link_dm;

    usb_sie u_sie (
        .clk        (clk),
        .rst        (sie_rst),
        .start      (sie_start),
        .kind       (sie_kind),
        .dev_addr   (dev_addr),
        .ep         (sie_ep),
        .data1      (sie_data1),
        .frame      (frame),
        .ls         (sie_ls),
        .out_buf    (sie_out_buf),
        .out_len    (sie_out_len),
        .busy       (),
        .done       (sie_done),
        .result     (sie_result),
        .rx_pid     (sie_rx_pid),
        .rx_len     (sie_rx_len),
        .in_buf     (sie_in_buf),
        .tx_data    (sie_tx_data),
        .tx_valid   (sie_tx_valid),
        .tx_last    (sie_tx_last),
        .tx_ack     (sie_tx_ack),
        .tx_done    (sie_tx_done),
        .tx_abort   (sie_tx_abort),
        .rx_data    (sie_rx_data),
        .rx_valid   (sie_rx_valid),
        .rx_end     (sie_rx_end),
        .rx_err     (sie_rx_err),
        .st_dbg     (sie_st)
    );

    // ------------------------------------------------------------ control engine
    // SETUP(8) -> [optional OUT <=8 bytes] -> IN status (zero length).
    localparam [3:0]
        C_IDLE = 4'd0,  C_LD_SU = 4'd1, C_GO_SU = 4'd2, C_W_SU = 4'd3,
        C_LD_OUT = 4'd4, C_GO_OUT = 4'd5, C_W_OUT = 4'd6,
        C_LD_ST = 4'd7, C_GO_ST = 4'd8, C_W_ST = 4'd9, C_FIN = 4'd10,
        C_W_ST_DLY = 4'd11;

    reg [3:0]  ctl_fsm;
    reg        ctl_go, ctl_ok, ctl_err;
    reg [63:0] ctl_su;
    reg        ctl_has_out;
    reg [63:0] ctl_out;
    reg [3:0]  ctl_olen;
    reg [4:0]  ctl_retry;
    reg [23:0] dly_cnt;

    always @(posedge clk) begin
        if (rst) begin
            ctl_fsm     <= C_IDLE;
            ctl_ok      <= 1'b0;
            ctl_err     <= 1'b0;
            ctl_retry   <= 5'd0;
            dly_cnt     <= 24'd0;
            su_start    <= 1'b0;
            su_kind     <= 2'd0;
            su_ep       <= 4'd0;
            su_data1    <= 1'b0;
            su_buf      <= 64'd0;
            su_len      <= 4'd0;
        end else begin
            ctl_ok   <= 1'b0;
            ctl_err  <= 1'b0;
            su_start <= 1'b0;

            case (ctl_fsm)
            C_IDLE: if (ctl_go) begin
                ctl_retry <= 5'd0;
                ctl_fsm   <= C_LD_SU;
            end

            C_LD_SU: begin
                su_kind  <= 2'd0;             // SETUP
                su_ep    <= 4'd0;
                su_data1 <= 1'b0;             // DATA0
                su_buf   <= ctl_su;
                su_len   <= 4'd8;
                ctl_fsm  <= C_GO_SU;
            end
            C_GO_SU: begin
                su_start <= 1'b1;
                ctl_fsm  <= C_W_SU;
            end
            C_W_SU: if (sie_done) begin
                if (sie_result == 2'd0) begin
                    ctl_retry <= 5'd0;        // fresh budget for data/status
                    ctl_fsm   <= ctl_has_out ? C_LD_OUT : C_LD_ST;
                end else if (sie_result == 2'd3 && ctl_retry != 5'd25) begin
                    ctl_retry <= ctl_retry + 5'd1;
                    ctl_fsm   <= C_LD_SU;
                end else begin
                    ctl_err <= 1'b1;
                    ctl_fsm <= C_FIN;
                end
            end

            C_LD_OUT: begin
                su_kind  <= 2'd1;             // OUT
                su_ep    <= 4'd0;
                su_data1 <= 1'b1;             // DATA1
                su_buf   <= ctl_out;
                su_len   <= ctl_olen;
                ctl_fsm  <= C_GO_OUT;
            end
            C_GO_OUT: begin
                su_start <= 1'b1;
                ctl_fsm  <= C_W_OUT;
            end
            C_W_OUT: if (sie_done) begin
                if (sie_result == 2'd0) begin
                    ctl_retry <= 5'd0;
                    ctl_fsm   <= C_LD_ST;
                end else if (sie_result == 2'd1 && ctl_retry != 5'd25) begin
                    ctl_retry <= ctl_retry + 5'd1;
                    ctl_fsm   <= C_LD_OUT;
                end else begin
                    ctl_err <= 1'b1;
                    ctl_fsm <= C_FIN;
                end
            end

            C_LD_ST: begin
                su_kind  <= 2'd2;             // IN status
                su_ep    <= 4'd0;
                su_data1 <= 1'b1;             // DATA1
                su_buf   <= 64'd0;
                su_len   <= 4'd0;
                ctl_fsm  <= C_GO_ST;
            end
            C_GO_ST: begin
                su_start <= 1'b1;
                ctl_fsm  <= C_W_ST;
            end
            C_W_ST: if (sie_done) begin
                // status must be DATA1 ZLP (PID byte 0x4B)
                if (sie_result == 2'd0 && sie_rx_len == 4'd0 &&
                    sie_rx_pid[3:0] == 4'hB) begin
                    ctl_fsm <= C_FIN;
                end else if (sie_result == 2'd1 || sie_result == 2'd0) begin
                    if (ctl_retry == 5'd25) begin
                        ctl_err <= 1'b1;
                        ctl_fsm <= C_FIN;
                    end else begin
                        ctl_retry <= ctl_retry + 5'd1;
                        dly_cnt   <= 24'd0;
                        ctl_fsm   <= C_W_ST_DLY;
                    end
                end else begin
                    ctl_err <= 1'b1;
                    ctl_fsm <= C_FIN;
                end
            end

            C_W_ST_DLY: if (dly_cnt == DLY_LAST) ctl_fsm <= C_LD_ST;
                        else                     dly_cnt <= dly_cnt + 24'd1;

            C_FIN: begin
                ctl_ok  <= ~ctl_err;
                ctl_fsm <= C_IDLE;
            end

            default: ctl_fsm <= C_IDLE;
            endcase
        end
    end

    // ------------------------------------------------------------ sequencer
    wire line_j   =  rx_dp & ~rx_dm;
    wire line_k   = ~rx_dp &  rx_dm;
    // line levels while the host itself is not transmitting: rx_dp/rx_dm in
    // serial mode also echo our own TX, so K / SE0 / J from the bus are only
    // meaningful when the link does not drive the lines
    wire bus_line_j   = line_j & ~link_oe;
    wire bus_line_k   = line_k & ~link_oe;
    wire bus_line_se0 = ~rx_dp & ~rx_dm & ~link_oe;

    reg        run_reenum;

    // SETUP payloads (byte 0 in [7:0]), same requests as usb_host.v
    localparam [63:0] SU_ADDR  = 64'h0000_0000_0001_0500,  // 00 05 01 00 ...
                      SU_CFG   = 64'h0000_0000_0001_0900,  // 00 09 01 00 ...
                      SU_PROTO = 64'h0000_0000_0000_0B21,  // 21 0B 00 00 ...
                      SU_LED   = 64'h0001_0000_0200_0921;  // 21 09 00 02 00 00 01 00

    always @(posedge clk) begin
        if (rst) begin
            pst         <= S_RST;
            rst_cnt     <= 24'd0;
            rec_cnt     <= 24'd0;
            rec_to_cnt  <= 24'd0;
            rec_armed   <= 1'b0;
            pause_cnt   <= 24'd0;
            enum_err    <= 4'd0;
            dev_addr    <= 7'd0;
            dbg         <= 4'd1;
            typ         <= 2'd0;
            ctl_go      <= 1'b0;
            ctl_su      <= 64'd0;
            ctl_has_out <= 1'b0;
            ctl_out     <= 64'd0;
            ctl_olen    <= 4'd0;
        end else begin
            ctl_go <= 1'b0;

            // counters that only run in their own state
            if (pst != S_RST) rst_cnt <= 24'd0;
            if (pst != S_ERR) pause_cnt <= 24'd0;
            if (pst != S_REC) rec_to_cnt <= 24'd0;

            case (pst)
            S_RST: begin
                dbg  <= 4'd1;
                typ  <= 2'd0;
                if (rst_cnt == RST_LAST) begin
                    rst_cnt   <= 24'd0;
                    rec_cnt   <= 24'd0;
                    rec_armed <= 1'b0;
                    pst       <= S_REC;
                end else begin
                    rst_cnt <= rst_cnt + 24'd1;
                end
            end

            // TRSTRCY recovery (10 ms default): SOF keep-alive is driven by
            // the run engine while pst == S_REC (see run_active below), so the
            // device never sees 3 ms of idle and reaches suspend.  rec_cnt is
            // elapsed time since the bus settled to idle J (our own SOF TX
            // does not reset it); K/SE0 from the bus still aborts to S_WAITLS.
            S_REC: begin
                dbg <= 4'd1;
                if (bus_line_k) begin
                    rec_cnt    <= 24'd0;
                    rec_to_cnt <= 24'd0;
                    rec_armed  <= 1'b0;
                    pst        <= S_WAITLS;
                end else if (!link_oe && !bus_line_j) begin
                    // SE0 / SE1 / no idle J (device absent): timeout and
                    // restart bus reset so a device plugged in later still
                    // gets its reset pulse
                    rec_cnt   <= 24'd0;
                    rec_armed <= 1'b0;
                    if (rec_to_cnt == REC_TO_LAST) begin
                        rec_to_cnt <= 24'd0;
                        pst        <= S_RST;
                    end else begin
                        rec_to_cnt <= rec_to_cnt + 24'd1;
                    end
                end else begin
                    rec_to_cnt <= 24'd0;
                    if (bus_line_j) rec_armed <= 1'b1;
                    if (rec_armed) begin
                        if (rec_cnt == REC_LAST) begin
                            // wait until the SOF/SIE transaction is finished
                            if (qf == Q_IDLE) begin
                                rec_cnt   <= 24'd0;
                                rec_armed <= 1'b0;
                                pst       <= S_ADDR;
                            end
                        end else begin
                            rec_cnt <= rec_cnt + 24'd1;
                        end
                    end
                end
            end

            S_WAITLS: begin
                dbg <= 4'd15;
                typ <= 2'd0;
                rec_armed <= 1'b0;
                if (bus_line_j) begin
                    if (rec_cnt == REC_LAST) begin
                        rec_cnt <= 24'd0;
                        pst     <= S_RST;   // restart bus reset
                    end else begin
                        rec_cnt <= rec_cnt + 24'd1;
                    end
                end else begin
                    rec_cnt <= 24'd0;
                end
            end

            S_ADDR: begin
                dbg            <= 4'd2;
                ctl_su         <= SU_ADDR;
                ctl_has_out    <= 1'b0;
                ctl_out        <= 64'd0;
                ctl_olen       <= 4'd0;
                ctl_go         <= 1'b1;
                pst            <= S_ADDRW;
            end
            S_ADDRW: begin
                dbg <= 4'd2;
                if (ctl_ok) begin
                    dev_addr <= 7'd1;
                    enum_err <= 4'd0;
                    rec_cnt  <= 24'd0;
                    pst      <= S_ADDRR;
                end else if (ctl_err) begin
                    if (enum_err == (ENUM_ERR_LIMIT - 1)) begin
                        enum_err <= 4'd0;
                        pst      <= S_ERR;
                    end else begin
                        enum_err <= enum_err + 4'd1;
                        pst      <= S_ADDR;
                    end
                end
            end
            S_ADDRR: begin
                dbg <= 4'd2;
                if (rec_cnt == ADDR_LAST) begin
                    rec_cnt <= 24'd0;
                    pst     <= S_CFG;
                end else begin
                    rec_cnt <= rec_cnt + 24'd1;
                end
            end

            S_CFG: begin
                dbg         <= 4'd3;
                ctl_su      <= SU_CFG;
                ctl_has_out <= 1'b0;
                ctl_out     <= 64'd0;
                ctl_olen    <= 4'd0;
                ctl_go      <= 1'b1;
                pst         <= S_CFGW;
            end
            S_CFGW: begin
                dbg <= 4'd3;
                if (ctl_ok) begin
                    enum_err <= 4'd0;
                    pst      <= S_PROTO;
                end else if (ctl_err) begin
                    if (enum_err == (ENUM_ERR_LIMIT - 1)) begin
                        enum_err <= 4'd0;
                        pst      <= S_ERR;
                    end else begin
                        enum_err <= enum_err + 4'd1;
                        pst      <= S_CFG;
                    end
                end
            end

            S_PROTO: begin
                dbg         <= 4'd4;
                ctl_su      <= SU_PROTO;
                ctl_has_out <= 1'b0;
                ctl_out     <= 64'd0;
                ctl_olen    <= 4'd0;
                ctl_go      <= 1'b1;
                pst         <= S_PROTW;
            end
            S_PROTW: begin
                dbg <= 4'd4;
                if (ctl_ok) begin
                    enum_err <= 4'd0;
                    pst      <= S_LED;
                end else if (ctl_err) begin
                    if (enum_err == (ENUM_ERR_LIMIT - 1)) begin
                        enum_err <= 4'd0;
                        pst      <= S_ERR;
                    end else begin
                        enum_err <= enum_err + 4'd1;
                        pst      <= S_PROTO;
                    end
                end
            end

            S_LED: begin
                dbg         <= 4'd5;
                ctl_su      <= SU_LED;
                ctl_has_out <= 1'b1;
                ctl_out     <= 64'h0000_0000_0000_0001;
                ctl_olen    <= 4'd1;
                ctl_go      <= 1'b1;
                pst         <= S_LEDW;
            end
            S_LEDW: begin
                dbg <= 4'd5;
                if (ctl_ok) begin
                    enum_err <= 4'd0;
                    typ      <= 2'd1;
                    pst      <= S_RUN;
                end else if (ctl_err) begin
                    if (enum_err == (ENUM_ERR_LIMIT - 1)) begin
                        enum_err <= 4'd0;
                        pst      <= S_ERR;
                    end else begin
                        enum_err <= enum_err + 4'd1;
                        pst      <= S_LED;
                    end
                end
            end

            S_RUN: begin
                dbg <= 4'd6;
                // run engine requests re-enumeration after RUN_ERR_LIMIT errors
                if (run_reenum) begin
                    pst       <= S_ERR;
                    typ       <= 2'd0;
                    dev_addr  <= 7'd0;
                    enum_err  <= 4'd0;
                    pause_cnt <= 24'd0;
                end
            end

            S_ERR: begin
                dbg <= 4'd15;
                typ <= 2'd0;
                if (pause_cnt == DLY_LAST) begin
                    pause_cnt <= 24'd0;
                    dev_addr  <= 7'd0;
                    enum_err  <= 4'd0;
                    pst       <= S_RST;
                end else begin
                    pause_cnt <= pause_cnt + 24'd1;
                end
            end

            default: pst <= S_RST;
            endcase
        end
    end

    // ------------------------------------------------------------ run engine
    reg [23:0] sof_cnt;
    reg [23:0] poll_cnt;
    reg        sof_pend;
    reg        poll_pend;
    reg        ep1_tog;
    reg [3:0]  run_err;

    always @(posedge clk) begin
        if (rst) begin
            qf            <= Q_IDLE;
            sof_cnt       <= 24'd0;
            poll_cnt      <= 24'd0;
            sof_pend      <= 1'b0;
            poll_pend     <= 1'b0;
            ru_start      <= 1'b0;
            ru_kind       <= 2'd0;
            ru_ep         <= 4'd0;
            ru_data1      <= 1'b0;
            ru_buf        <= 64'd0;
            ru_len        <= 4'd0;
            frame         <= 11'd0;
            ep1_tog       <= 1'b0;
            run_err       <= 4'd0;
            run_reenum    <= 1'b0;
            report        <= 1'b0;
            key_modifiers <= 8'd0;
            key1          <= 8'd0;
            key2          <= 8'd0;
            key3          <= 8'd0;
            key4          <= 8'd0;
            mouse_btn     <= 8'd0;
            mouse_dx      <= 8'sd0;
            mouse_dy      <= 8'sd0;
            game_l        <= 1'b0;
            game_r        <= 1'b0;
            game_u        <= 1'b0;
            game_d        <= 1'b0;
            game_a        <= 1'b0;
            game_b        <= 1'b0;
            game_x        <= 1'b0;
            game_y        <= 1'b0;
            game_sel      <= 1'b0;
            game_sta      <= 1'b0;
            hid_rep_q     <= 64'd0;
        end else begin
            report     <= 1'b0;
            ru_start   <= 1'b0;
            run_reenum <= 1'b0;

            // G1: no mouse/gamepad yet
            mouse_btn <= 8'd0;
            mouse_dx  <= 8'sd0;
            mouse_dy  <= 8'sd0;
            game_l    <= 1'b0;
            game_r    <= 1'b0;
            game_u    <= 1'b0;
            game_d    <= 1'b0;
            game_a    <= 1'b0;
            game_b    <= 1'b0;
            game_x    <= 1'b0;
            game_y    <= 1'b0;
            game_sel  <= 1'b0;
            game_sta  <= 1'b0;

            // SOF keep-alive runs in S_REC (reset recovery, TRSTRCY) and RUN;
            // EP1 polling only in RUN
            if (!((pst == S_REC) || (pst == S_RUN))) begin
                qf        <= Q_IDLE;
                sof_cnt   <= 24'd0;
                poll_cnt  <= 24'd0;
                sof_pend  <= 1'b0;
                poll_pend <= 1'b0;
                frame     <= 11'd0;
                ep1_tog   <= 1'b0;
                run_err   <= 4'd0;
            end else begin
                if (pst != S_RUN) ep1_tog <= 1'b0;
                // in S_REC the SOF keep-alive starts only once idle J has
                // been seen (a disconnected/SE0 bus has no SOF to send)
                if (pst == S_REC && !rec_armed) begin
                    sof_cnt  <= 24'd0;
                    sof_pend <= 1'b0;
                end else if (sof_cnt == SOF_LAST) begin
                    sof_cnt  <= 24'd0;
                    sof_pend <= 1'b1;
                end else begin
                    sof_cnt <= sof_cnt + 24'd1;
                end
                if (pst == S_RUN) begin
                    if (poll_cnt == POL_LAST) begin
                        poll_cnt  <= 24'd0;
                        poll_pend <= 1'b1;
                    end else begin
                        poll_cnt <= poll_cnt + 24'd1;
                    end
                end else begin
                    poll_cnt  <= 24'd0;
                    poll_pend <= 1'b0;
                end

                case (qf)
                Q_IDLE: begin
                    if (sof_pend) begin
                        sof_pend <= 1'b0;
                        ru_kind  <= 2'd3;         // SOF
                        ru_ep    <= 4'd0;
                        ru_data1 <= 1'b0;
                        ru_buf   <= 64'd0;
                        ru_len   <= 4'd0;
                        qf       <= Q_SOF_GO;
                    end else if (poll_pend) begin
                        poll_pend <= 1'b0;
                        ru_kind   <= 2'd2;        // IN EP1
                        ru_ep     <= 4'd1;
                        ru_data1  <= ep1_tog;
                        ru_buf    <= 64'd0;
                        ru_len    <= 4'd0;
                        qf        <= Q_POLL_GO;
                    end
                end

                Q_SOF_GO: begin
                    // in S_REC never start a SOF if the line is no longer
                    // idle J (e.g. K arrived right after Q_SOF_GO)
                    if (pst == S_REC && !bus_line_j) begin
                        qf <= Q_IDLE;
                    end else begin
                        ru_start <= 1'b1;
                        frame    <= frame + 11'd1;
                        qf       <= Q_SOFW;
                    end
                end
                Q_SOFW: if (sie_done) qf <= Q_IDLE;

                Q_POLL_GO: begin
                    ru_start <= 1'b1;
                    qf       <= Q_POLLW;
                end
                Q_POLLW: if (sie_done) begin
                    qf <= Q_IDLE;
                    case (sie_result)
                    2'd0: begin
                        // DATA PID must be a valid complement and carry the
                        // expected EP1 toggle; a boot keyboard report is 8 B
                        if (sie_rx_pid[7:4] == ~sie_rx_pid[3:0] &&
                            sie_rx_pid[3:0] == (ep1_tog ? 4'hB : 4'h3)) begin
                            ep1_tog <= ~ep1_tog;
                            if (sie_rx_len == 4'd8) begin
                                run_err       <= 4'd0;
                                key_modifiers <= sie_in_buf[7:0];
                                key1          <= sie_in_buf[23:16];
                                key2          <= sie_in_buf[31:24];
                                key3          <= sie_in_buf[39:32];
                                key4          <= sie_in_buf[47:40];
                                hid_rep_q     <= sie_in_buf;
                                report        <= 1'b1;
                            end else begin
                                // wrong length: do not publish, count error
                                if (run_err == (RUN_ERR_LIMIT - 1)) begin
                                    run_err    <= 4'd0;
                                    run_reenum <= 1'b1;
                                end else begin
                                    run_err <= run_err + 4'd1;
                                end
                            end
                        end else begin
                            if (run_err == (RUN_ERR_LIMIT - 1)) begin
                                run_err    <= 4'd0;
                                run_reenum <= 1'b1;
                            end else begin
                                run_err <= run_err + 4'd1;
                            end
                        end
                    end
                    2'd1: begin                 // NAK: nothing
                        run_err <= 4'd0;
                    end
                    default: begin              // STALL / timeout: count
                        if (run_err == (RUN_ERR_LIMIT - 1)) begin
                            run_err    <= 4'd0;
                            run_reenum <= 1'b1;
                        end else begin
                            run_err <= run_err + 4'd1;
                        end
                    end
                    endcase
                end

                default: qf <= Q_IDLE;
                endcase
            end
        end
    end

    // ------------------------------------------------------------ outputs
    assign conerr         = (pst == S_ERR) || (pst == S_WAITLS);
    assign ok             = (pst == S_RUN);
    assign dbg_hid_report = hid_rep_q;
    assign dbg_ctl        = ctl_fsm;
    assign dbg_sie        = sie_st;
    assign dbg_link       = link_st;

endmodule

`default_nettype wire
