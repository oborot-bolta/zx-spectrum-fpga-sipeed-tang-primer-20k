`default_nettype none
//============================================================================
// usb_host_hub.v -- M9 G2.2 USB 1.1 FS host on the serial-mode PHY with
//                   USB hub driver, control-read + descriptors, and one
//                   downstream boot-HID keyboard (LS behind FS hub, or a
//                   direct FS keyboard at the root).
//
// Clock/reset: clk = 60 MHz, rst active-high synchronous (same as
// usb_host_ser / usb_sie / ser_fs_link).
//
// Structure:
//   * ser_fs_link + usb_sie, one SIE transaction at a time
//   * arbiter: SOF (FS, ls=0) > child keyboard interrupt IN > control
//     transactions / hub port status polling.  arb_ls is held stable for the
//     whole SIE transaction (token, DATA, ACK all see the same ls; the link
//     prepends PRE to every LS packet itself).
//   * control engine: control-no-data (SETUP -> IN status ZLP),
//     control-write (SETUP -> OUT DATA1 -> IN status ZLP) and control-read
//     (SETUP -> IN DATA1.. packets, MPS chunks, toggle checked, duplicate
//     DATA not committed, NAK/timeout retry limited -> OUT status ZLP).
//     IN payload+CRC bytes are streamed by usb_sie into a 128-byte
//     distributed-RAM buffer; the committed offset advances only by the
//     payload length of a good, toggle-matching packet.
//   * root enumeration: bus reset SE0 50 ms -> TRSTRCY recovery with SOF
//     keep-alive -> GET device 8 -> SET_ADDRESS(1) -> ADDR recovery ->
//     GET device 18 -> config 9 -> config full -> parse (hub class 9 or
//     boot keyboard class 3/sub 1/proto 1 or unsupported).
//   * hub driver: GET_HUB_DESCRIPTOR -> PORT_POWER (until 2*bPwrOn2PwrGood)
//     -> periodic GET_PORT_STATUS; connect: debounce -> clear C_CONNECTION
//     -> PORT_RESET -> poll until RESET=0 and ENABLE/C_RESET -> read
//     LOW_SPEED -> clear C_PORT_RESET / C_PORT_ENABLE / C_PORT_CONNECTION
//     -> TRSTRCY -> enumerate child at address 0 (ls=child_ls) ->
//     SET_ADDRESS(2) -> descriptors -> SET_CONFIGURATION -> SET_PROTOCOL
//     (boot) -> SET_REPORT LED (non-fatal) -> interrupt IN poll.  Unplug
//     releases the slot and keys; port failures isolate only the port;
//     repeated hub failures re-initialise the root bus.
//   * HID outputs: same as usb_host_ser (boot keyboard report 8 bytes).
//
// No BSRAM: the 128-byte descriptor buffer is a small async-read/sync-write
// array (distributed RAM/LUTs); all timers share a millisecond timebase and
// a single cycle counter.
//============================================================================

module usb_host_hub #(
    parameter integer MS_CYCLES          = 60000,    // 1 ms @60MHz
    parameter integer BUS_RESET_CYCLES   = 3000000,  // 50 ms
    parameter integer RESET_REC_CYCLES   = 600000,   // 10 ms TRSTRCY
    parameter integer ADDR_REC_CYCLES    = 120000,   // 2 ms after SET_ADDRESS
    parameter integer DEBOUNCE_MS        = 100,
    parameter integer PORT_RESET_MS      = 10,
    parameter integer SOF_CYCLES         = 60000,    // 1 ms
    parameter integer POLL_MS            = 10,
    parameter integer HUB_POLL_MS        = 20,
    parameter integer CTL_RETRY_MS       = 2,
    parameter integer FRAME_GUARD_CYCLES = 27000,
    parameter integer QUARANTINE_RETRY_MS = 500,
    parameter integer QUARANTINE_TRIES    = 2
) (
    input  wire        clk,
    input  wire        rst,

    input  wire        rx_dp,
    input  wire        rx_dm,
    input  wire        rx_rcv,
    output wire        tx_en,
    output wire        tx_dp,
    output wire        tx_dm,

    output wire [1:0]  typ,
    output wire        kbd_on,
    output wire        mouse_on,
    output wire        game_on,
    output reg         report,
    output reg         kbd_report,
    output reg         mouse_report,
    output wire        conerr,
    output reg  [7:0]  key_modifiers,
    output reg  [7:0]  key1, key2, key3, key4,
    output reg  [7:0]  mouse_btn,
    output reg  signed [7:0] mouse_dx, mouse_dy,
    output reg         game_l, game_r, game_u, game_d,
    output reg         game_a, game_b, game_x, game_y,
    output reg         game_sel, game_sta,
    output wire [63:0] dbg_hid_report,
    output reg  [3:0]  dbg,
    output wire        ok,
    output wire [3:0]  dbg_ctl,
    output wire [2:0]  dbg_sie,
    output wire [2:0]  dbg_link,
    output wire [5:0]  dbg_stage
);

    // Hardware defaults: SOF_CYCLES=60000, FRAME_GUARD_CYCLES=27000.
    // Measured worst single SIE transaction: LS SETUP/OUT 8-byte DATA with
    // max bit-stuffing and ACK timeout = 22512 clocks (LS IN timeout 17890,
    // FS SETUP/OUT timeout 2796).  27000 leaves >4000 clocks margin, and
    // 60000 > 27000 + 22512, so a transaction started above the guard finishes
    // before the next SOF is due.
    localparam integer ENUM_ERR_LIMIT = 4;
    localparam integer HUB_ERR_LIMIT  = 4;
    localparam integer POLL_ERR_LIMIT = 8;
    localparam integer CTL_RETRY      = 8;
    localparam integer STATUS_RETRY   = 25;
    localparam integer RST_TIMEOUT_MS = (2 * PORT_RESET_MS) + 12;
    localparam [7:0]   POLL_MS_8      = POLL_MS;
    localparam [15:0]  SOF_CYCLES_W   = SOF_CYCLES;
    localparam [15:0]  SOF_LAST_W     = SOF_CYCLES - 1;
    localparam [15:0]  FRAME_GUARD_W  = FRAME_GUARD_CYCLES;
    localparam [17:0]  CTL_RETRY_CYCLES = CTL_RETRY_MS * MS_CYCLES;

    // ------------------------------------------------------------ sequencer states
    localparam [5:0]
        P_RST      = 6'd0,
        P_REC      = 6'd1,
        P_WAITLS   = 6'd2,
        P_ERR      = 6'd3,
        R_DEV8W    = 6'd4,
        R_DEV8P    = 6'd5,
        R_ADDRW    = 6'd6,
        R_ADDRR    = 6'd7,
        R_DEV18W   = 6'd8,
        R_DEV18P   = 6'd9,
        R_CFGHW    = 6'd10,
        R_CFGHP    = 6'd11,
        R_CFGFW    = 6'd12,
        R_CFGFP    = 6'd13,
        R_SETCFGW  = 6'd14,
        R_HUBDESCW = 6'd15,
        R_HUBDESCP = 6'd16,
        R_PWRSETW  = 6'd17,
        R_HUBWAIT  = 6'd18,
        R_KPROTOW  = 6'd19,
        R_KLEDW    = 6'd20,
        P_RUN      = 6'd21,
        P_PSW      = 6'd22,
        P_PSP      = 6'd23,
        P_DEBOUNCE = 6'd24,
        P_CHKCONNW = 6'd25,
        P_CHKCONNP = 6'd26,
        P_CLR16W   = 6'd27,
        P_SETRSTW  = 6'd28,
        P_RSTDLY   = 6'd29,
        P_RSTSTATW = 6'd30,
        P_RSTSTATP = 6'd31,
        P_CLR20W   = 6'd32,
        P_CLR17W   = 6'd33,
        P_CLR16BW  = 6'd34,
        P_TRSTRCY  = 6'd35,
        C_DEV8W    = 6'd36,
        C_DEV8P    = 6'd37,
        C_ADDRW    = 6'd38,
        C_ADDRR    = 6'd39,
        C_DEV18W   = 6'd40,
        C_DEV18P   = 6'd41,
        C_CFGHW    = 6'd42,
        C_CFGHP    = 6'd43,
        C_CFGFW    = 6'd44,
        C_CFGFP    = 6'd45,
        C_SETCFGW  = 6'd46,
        C_PROTOW   = 6'd47,
        C_LEDW     = 6'd48,
        P_HCLRW    = 6'd49,
        P_ISOW     = 6'd50,
        P_ISOWW    = 6'd51,
        R_REPW     = 6'd52,
        R_REPP     = 6'd53,
        C_REPW     = 6'd54,
        C_REPP     = 6'd55,
        P_ESCD     = 6'd56,
        P_PSBK     = 6'd57,
        P_R8BK     = 6'd58;

    reg [5:0] pst;

    // ------------------------------------------------------------ setup packet constants
    localparam [63:0]
        SU_DEV8    = 64'h0008_0000_0100_0680,   // GET_DESCRIPTOR device, 8 B
        SU_ADDR1   = 64'h0000_0000_0001_0500,   // SET_ADDRESS(1)
        SU_DEV18   = 64'h0012_0000_0100_0680,   // GET_DESCRIPTOR device, 18 B
        SU_CFG9    = 64'h0009_0000_0200_0680,   // GET_DESCRIPTOR config, 9 B
        SU_HUBDESC = 64'h0010_0000_2900_06A0,   // GET_DESCRIPTOR hub, 16 B
        SU_PROTO0  = 64'h0000_0000_0000_0B21,   // SET_PROTOCOL(boot), iface 0
        SU_LED0    = 64'h0001_0000_0200_0921;   // SET_REPORT LED, iface 0

    // ------------------------------------------------------------ resets / line levels
    wire force_se0 = (pst == P_RST) && !rst;
    // hold link + SIE + sub-engines in reset during root bus reset, LS-idle
    // error wait and root error pause
    wire core_rst  = rst || (pst == P_RST) || (pst == P_WAITLS) || (pst == P_ERR);
    reg  rst_abort;
    wire txn_rst   = core_rst || rst_abort;

    wire line_j      =  rx_dp & ~rx_dm;
    wire line_k      = ~rx_dp &  rx_dm;
    wire link_oe, link_dp, link_dm;
    wire [2:0] link_st;
    wire bus_line_j  = line_j & ~link_oe;
    wire bus_line_k  = line_k & ~link_oe;

    // ------------------------------------------------------------ timing
    localparam [15:0] MS_LAST = MS_CYCLES - 1;
    reg [15:0] ms_cnt;
    reg        ms_tick;
    always @(posedge clk) begin
        if (rst) begin
            ms_cnt  <= 16'd0;
            ms_tick <= 1'b0;
        end else begin
            ms_tick <= 1'b0;
            if (ms_cnt >= MS_LAST) begin
                ms_cnt  <= 16'd0;
                ms_tick <= 1'b1;
            end else begin
                ms_cnt <= ms_cnt + 16'd1;
            end
        end
    end

    reg [11:0] ms_dly;
    wire       ms_dly_done = (ms_dly == 12'd0);

    // ------------------------------------------------------------ SIE / link
    wire        sie_start;
    wire [63:0] sie_out_buf;
    reg  [1:0]  arb_kind = 2'd3;
    reg         arb_data1 = 1'b0;
    reg  [3:0]  arb_len = 4'd0;
    reg  [6:0]  arb_addr = 7'd0;
    reg         arb_ls = 1'b0;

    wire        sie_done;
    wire [1:0]  sie_result;
    wire [7:0]  sie_rx_pid;
    wire [6:0]  sie_len7;
    wire [3:0]  sie_rx_len;
    wire [63:0] sie_in_buf;
    wire [2:0]  sie_st;
    wire        sie_rx_stream_valid;
    wire [7:0]  sie_rx_stream_data;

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

    reg  [3:0]  arb_ep = 4'd0;
    reg  [10:0] frame;

    ser_fs_link u_link (
        .clk      (clk),
        .rst      (txn_rst),
        .ls       (arb_ls),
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
        .clk             (clk),
        .rst             (txn_rst),
        .start           (sie_start),
        .kind            (arb_kind),
        .dev_addr        (arb_addr),
        .ep              (arb_ep),
        .data1           (arb_data1),
        .frame           (frame),
        .ls              (arb_ls),
        .out_buf         (sie_out_buf),
        .out_len         (arb_len),
        .busy            (),
        .done            (sie_done),
        .result          (sie_result),
        .rx_pid          (sie_rx_pid),
        .rx_len          (sie_rx_len),
        .rx_len7         (sie_len7),
        .rx_stream_valid (sie_rx_stream_valid),
        .rx_stream_data  (sie_rx_stream_data),
        .in_buf          (sie_in_buf),
        .tx_data         (sie_tx_data),
        .tx_valid        (sie_tx_valid),
        .tx_last         (sie_tx_last),
        .tx_ack          (sie_tx_ack),
        .tx_done         (sie_tx_done),
        .tx_abort        (sie_tx_abort),
        .rx_data         (sie_rx_data),
        .rx_valid        (sie_rx_valid),
        .rx_end          (sie_rx_end),
        .rx_err          (sie_rx_err),
        .st_dbg          (sie_st)
    );

    localparam [3:0]
        C_IDLE  = 4'd0,
        C_SU    = 4'd1,
        C_OUT   = 4'd2,
        C_IN    = 4'd3,
        C_STIN  = 4'd4,
        C_STOUT = 4'd5,
        C_FIN   = 4'd6,
        C_STIN_DLY = 4'd7;

    reg [3:0]  cst;

    // ------------------------------------------------------------ descriptor buffer
    // 128-byte distributed RAM: one synchronous write port (SIE byte stream)
    // and one asynchronous read port (parser).  No BSRAM.
    reg  [7:0] rxbuf [0:127];
    reg  [7:0] ctl_rx_off;        // committed payload bytes (0..128)
    reg  [6:0] stream_idx;
    reg  [1:0] arb_owner;         // 0=SOF 1=poll 2=ctl
    reg  [1:0] arb_st;            // 0=IDLE 1=GO 2=WAIT
    // Capture only control-read DATA payloads (not status IN ZLPs / poll IN).
    // CRC bytes stream into the buffer too, but the committed offset only
    // advances by the payload length; the parser reads only parse_len bytes.
    wire       ctl_in_active = (arb_st != 2'd0) && (arb_owner == 2'd2) &&
                               (arb_kind == 2'd2) && (cst == C_IN);
    wire [8:0] wr_sum = {1'b0, ctl_rx_off} + {2'b0, stream_idx};
    always @(posedge clk) begin
        if (!core_rst && sie_rx_stream_valid && ctl_in_active &&
            (wr_sum < 9'd128))
            rxbuf[wr_sum[6:0]] <= sie_rx_stream_data;
    end

    // ------------------------------------------------------------ control engine
    reg        c_gnted;
    reg  [4:0] c_rty;
    reg  [3:0] c_dup;
    reg        c_err_f;
    reg         exp_tog;
    reg  [7:0]  in_limit;
    reg  [17:0] c_wait_cyc;
    reg         c_ok, c_err;

    // sequencer -> ctl engine job registers
    reg         ctl_go;
    reg  [63:0] ctl_su;
    reg         ctl_has_out;
    reg  [63:0] ctl_ob;
    reg  [3:0]  ctl_olen;
    reg  [6:0]  ctl_addr;
    reg         ctl_ls;
    reg  [6:0]  ctl_mps;
    assign sie_out_buf = (arb_owner == 2'd2) ?
                         ((arb_kind == 2'd0) ? ctl_su :
                          ((arb_kind == 2'd1) ? ctl_ob : 64'd0)) : 64'd0;

    wire [15:0] su_wlen = ctl_su[63:48];
    wire        su_dir_in = ctl_su[7];

    reg  [1:0]  c_kind;
    reg         c_data1;
    always @(*) begin
        c_kind  = 2'd2;
        c_data1 = 1'b0;
        case (cst)
            C_SU:    begin c_kind = 2'd0; c_data1 = 1'b0; end
            C_OUT:   begin c_kind = 2'd1; c_data1 = 1'b1; end
            C_STOUT: begin c_kind = 2'd1; c_data1 = 1'b1; end
            default: begin c_kind = 2'd2; c_data1 = 1'b0; end
        endcase
    end
    wire [63:0] c_buf = (cst == C_SU) ? ctl_su : ((cst == C_OUT) ? ctl_ob : 64'd0);
    wire [3:0]  c_len = (cst == C_SU) ? 4'd8 : ((cst == C_OUT) ? ctl_olen : 4'd0);
    wire        c_req = ((cst == C_SU) || (cst == C_OUT) || (cst == C_IN) ||
                         (cst == C_STIN) || (cst == C_STOUT)) && !c_gnted;

    wire        c_gnt, c_done;
    reg         c_gnt_r, c_done_r;
    assign c_gnt  = c_gnt_r;
    assign c_done = c_done_r;

    wire [8:0]  rx_new = {1'b0, ctl_rx_off} + {2'b0, sie_len7};
    wire [15:0] go_wlen = ctl_su[63:48];

    // parser
    reg         parse_go;
    reg  [2:0]  parse_mode_r;
    reg  [7:0]  parse_len;
    wire        parse_done;
    reg         rep_ok_acc, rep_ok_p;
    reg  [7:0]  dev_class_p, dev_mps_p;
    reg  [7:0]  hub_ports_p, hub_pwr_p;
    reg  [7:0]  ps_sl, ps_sh, ps_cl;
    reg  [7:0]  kbd_iface_p;
    reg  [3:0]  kbd_ep_p;
    reg  [6:0]  kbd_mps_p;
    reg  [7:0]  kbd_interval_p;
    reg  [1:0]  kbd_typ_p;       // 1 kbd, 2 mouse, 3 gamepad (generic HID)
    reg  [1:0]  cand_typ;
    reg         fb_active;       // generic-HID fallback candidate seen
    reg  [7:0]  fb_if;
    reg  [3:0]  fb_ep;
    reg  [6:0]  fb_mps;
    reg  [7:0]  fb_iv;
    reg         fb2_active;      // second generic-HID alt0 candidate
    reg  [7:0]  fb2_if;
    reg  [3:0]  fb2_ep;
    reg  [6:0]  fb2_mps;
    reg  [7:0]  fb2_iv;
    reg         mb_active;       // boot-mouse fallback candidate seen
    reg  [7:0]  mb_if;
    reg  [3:0]  mb_ep;
    reg  [6:0]  mb_mps;
    reg  [7:0]  mb_iv;
    reg         kbd_if_found, kbd_ep_found, hub_iface_p;
    wire        kbd_found_p = kbd_if_found && kbd_ep_found;
    reg  [7:0]  cfg_total_lo_p, cfg_total_hi_p, cfg_value_p;
    wire [15:0] cfg_total_p = {cfg_total_hi_p, cfg_total_lo_p};

    // stream idx reset on the actual SIE start of a control-read IN transaction
    always @(posedge clk) begin
        if (core_rst)
            stream_idx <= 7'd0;
        else if (sie_start && (arb_owner == 2'd2) && (arb_kind == 2'd2) &&
                 (cst == C_IN))
            stream_idx <= 7'd0;
        else if (sie_rx_stream_valid && ctl_in_active && stream_idx != 7'h7F)
            stream_idx <= stream_idx + 7'd1;
    end

    always @(posedge clk) begin
        if (txn_rst) begin
            cst       <= C_IDLE;
            c_gnted   <= 1'b0;
            c_ok      <= 1'b0;
            c_err     <= 1'b0;
            c_rty     <= 5'd0;
            c_dup     <= 4'd0;
            c_err_f   <= 1'b0;
            exp_tog   <= 1'b1;
            in_limit  <= 8'd0;
            c_wait_cyc <= 18'd0;
            ctl_rx_off<= 8'd0;
        end else begin
            c_ok  <= 1'b0;
            c_err <= 1'b0;
            if (c_gnt) c_gnted <= 1'b1;
            case (cst)
            C_IDLE: if (ctl_go) begin
                if (go_wlen > 16'd128) in_limit <= 8'd128;
                else                   in_limit <= go_wlen[7:0];
                exp_tog   <= 1'b1;
                c_rty     <= 5'd0;
                c_dup     <= 4'd0;
                c_err_f   <= 1'b0;
                c_gnted   <= 1'b0;
                c_wait_cyc <= 18'd0;
                ctl_rx_off<= 8'd0;
                cst       <= C_SU;
            end

            C_SU: if (c_done) begin
                c_gnted <= 1'b0;
                if (sie_result == 2'd0) begin
                    c_rty <= 5'd0;
                    c_dup <= 4'd0;
                    if (ctl_has_out)               cst <= C_OUT;
                    else if (su_dir_in && (su_wlen != 16'd0)) cst <= C_IN;
                    else                           cst <= C_STIN;
                end else if ((sie_result == 2'd1 || sie_result == 2'd3) &&
                             (c_rty != CTL_RETRY)) begin
                    c_rty <= c_rty + 5'd1;
                end else begin
                    c_err_f <= 1'b1;
                    cst     <= C_FIN;
                end
            end

            C_OUT: if (c_done) begin
                c_gnted <= 1'b0;
                if (sie_result == 2'd0) begin
                    c_rty <= 5'd0;
                    cst   <= C_STIN;
                end else if ((sie_result == 2'd1 || sie_result == 2'd3) &&
                             (c_rty != CTL_RETRY)) begin
                    c_rty <= c_rty + 5'd1;
                end else begin
                    c_err_f <= 1'b1;
                    cst     <= C_FIN;
                end
            end

            C_IN: if (c_done) begin
                c_gnted <= 1'b0;
                if (sie_result == 2'd0) begin
                    if (sie_rx_pid[7:4] == ~sie_rx_pid[3:0] &&
                        sie_rx_pid[3:0] == (exp_tog ? 4'hB : 4'h3)) begin
                        c_rty <= 5'd0;
                        c_dup <= 4'd0;
                        if ((sie_len7 > ctl_mps) ||
                            (rx_new > {1'b0, in_limit})) begin
                            // packet longer than MPS or beyond wLength/128B
                            c_err_f <= 1'b1;
                            cst     <= C_FIN;
                        end else begin
                            if (rx_new > 9'd128) ctl_rx_off <= 8'd128;
                            else                 ctl_rx_off <= rx_new[7:0];
                            exp_tog <= ~exp_tog;
                            if ((sie_len7 < ctl_mps) ||
                                (rx_new >= {1'b0, in_limit}))
                                cst <= C_STOUT;
                        end
                    end else begin
                        // duplicate / wrong toggle: do not commit, repeat IN
                        if (c_dup == 4'd7) begin
                            c_err_f <= 1'b1;
                            cst     <= C_FIN;
                        end else begin
                            c_dup <= c_dup + 4'd1;
                        end
                    end
                end else if (sie_result == 2'd1) begin
                    if (c_rty == CTL_RETRY) begin
                        c_err_f <= 1'b1;
                        cst     <= C_FIN;
                    end else begin
                        c_rty <= c_rty + 5'd1;
                    end
                end else if ((sie_result == 2'd3) && (c_rty != CTL_RETRY)) begin
                    c_rty <= c_rty + 5'd1;
                end else begin
                    c_err_f <= 1'b1;
                    cst     <= C_FIN;
                end
            end

            C_STIN: if (c_done) begin
                c_gnted <= 1'b0;
                if (sie_result == 2'd0 &&
                    sie_rx_pid[7:4] == ~sie_rx_pid[3:0] &&
                    sie_rx_pid[3:0] == 4'hB && sie_len7 == 7'd0) begin
                    c_rty <= 5'd0;
                    cst   <= C_FIN;
                end else if (sie_result != 2'd2) begin
                    if (c_rty == STATUS_RETRY - 1) begin
                        c_err_f <= 1'b1;
                        cst     <= C_FIN;
                    end else begin
                        c_rty      <= c_rty + 5'd1;
                        c_wait_cyc <= CTL_RETRY_CYCLES;
                        cst        <= C_STIN_DLY;
                    end
                end else begin
                    c_err_f <= 1'b1;
                    cst     <= C_FIN;
                end
            end

            C_STIN_DLY: begin
                // exact CTL_RETRY_MS * MS_CYCLES pause between status-IN
                // retries: SIE/arb are free, SOF continues
                if (c_wait_cyc <= 18'd1) begin
                    c_wait_cyc <= 18'd0;
                    cst        <= C_STIN;
                end else begin
                    c_wait_cyc <= c_wait_cyc - 18'd1;
                end
            end

            C_STOUT: if (c_done) begin
                c_gnted <= 1'b0;
                if (sie_result == 2'd0) begin
                    c_rty <= 5'd0;
                    cst   <= C_FIN;
                end else if ((sie_result == 2'd1 || sie_result == 2'd3) &&
                             (c_rty != CTL_RETRY)) begin
                    c_rty <= c_rty + 5'd1;
                end else begin
                    c_err_f <= 1'b1;
                    cst     <= C_FIN;
                end
            end

            C_FIN: begin
                c_ok  <= ~c_err_f;
                c_err <=  c_err_f;
                cst   <= C_IDLE;
            end

            default: cst <= C_IDLE;
            endcase
        end
    end

    // ------------------------------------------------------------ config/descriptor parser
    localparam [1:0] PK_IDLE = 2'd0, PK_RUN = 2'd1;
    reg [1:0] pk_st;
    reg [7:0] p_idx, p_len, d_len, d_type, sub;
    reg [7:0] iface_class, iface_sub, iface_alt, cur_iface;
    reg [7:0] ep_addr, ep_attr, ep_mps_lo;
    reg       cand_active;
    reg [7:0] cand_if;
    reg       pk_done_r;
    assign parse_done = pk_done_r;
    wire [7:0] p_byte = rxbuf[p_idx[6:0]];
    wire [7:0] dlen_m1 = d_len - 8'd1;

    always @(posedge clk) begin
        if (core_rst) begin
            pk_st       <= PK_IDLE;
            p_idx       <= 8'd0;
            p_len       <= 8'd0;
            d_len       <= 8'd0;
            d_type      <= 8'd0;
            sub         <= 8'd0;
            dev_class_p <= 8'd0;
            dev_mps_p   <= 8'd8;
            hub_ports_p <= 8'd0;
            hub_pwr_p   <= 8'd0;
            ps_sl       <= 8'd0;
            ps_sh       <= 8'd0;
            ps_cl       <= 8'd0;
            cfg_total_lo_p <= 8'd0;
            cfg_total_hi_p <= 8'd0;
            cfg_value_p <= 8'd0;
            kbd_iface_p <= 8'd0;
            kbd_ep_p    <= 4'd0;
            kbd_mps_p   <= 7'd8;
            kbd_interval_p <= 8'd0;
            kbd_typ_p   <= 2'd0;
            fb_active   <= 1'b0;
            fb_if       <= 8'd0;
            fb_ep       <= 4'd0;
            fb_mps      <= 7'd8;
            fb_iv       <= 8'd0;
            fb2_active  <= 1'b0;
            fb2_if      <= 8'd0;
            fb2_ep      <= 4'd0;
            fb2_mps     <= 7'd8;
            fb2_iv      <= 8'd0;
            mb_active   <= 1'b0;
            mb_if       <= 8'd0;
            mb_ep       <= 4'd0;
            mb_mps      <= 7'd8;
            mb_iv       <= 8'd0;
            kbd_if_found <= 1'b0;
            kbd_ep_found <= 1'b0;
            hub_iface_p <= 1'b0;
            iface_class <= 8'd0;
            iface_sub   <= 8'd0;
            iface_alt   <= 8'd0;
            cur_iface   <= 8'd0;
            ep_addr     <= 8'd0;
            ep_attr     <= 8'd0;
            ep_mps_lo   <= 8'd0;
            cand_active <= 1'b0;
            cand_if     <= 8'd0;
            rep_ok_acc  <= 1'b0;
            rep_ok_p    <= 1'b0;
            pk_done_r    <= 1'b0;
        end else begin
            pk_done_r <= 1'b0;
            if (pk_st == PK_IDLE) begin
                if (parse_go) begin
                    p_idx       <= 8'd0;
                    p_len       <= parse_len;
                    d_len       <= 8'd0;
                    d_type      <= 8'd0;
                    sub         <= 8'd0;
                    dev_class_p <= 8'd0;
                    dev_mps_p   <= 8'd8;
                    hub_ports_p <= 8'd0;
                    hub_pwr_p   <= 8'd0;
                    cfg_total_lo_p <= 8'd0;
                    cfg_total_hi_p <= 8'd0;
                    cfg_value_p <= 8'd0;
                    if (parse_mode_r != 3'd4) begin
                        kbd_iface_p <= 8'd0;
                        kbd_ep_p    <= 4'd0;
                        kbd_mps_p   <= 7'd8;
                        kbd_interval_p <= 8'd0;
                        kbd_typ_p   <= 2'd0;
                        fb_active   <= 1'b0;
                        fb2_active  <= 1'b0;
                        mb_active   <= 1'b0;
                        kbd_if_found <= 1'b0;
                        kbd_ep_found <= 1'b0;
                        hub_iface_p <= 1'b0;
                        cand_active <= 1'b0;
                        cand_typ    <= 2'd0;
                        cand_if     <= 8'd0;
                    end
                    rep_ok_acc  <= (parse_mode_r == 3'd4);
                    rep_ok_p    <= 1'b0;
                    pk_st       <= PK_RUN;
                end
            end else begin
                if (p_idx >= p_len) begin
                    pk_st    <= PK_IDLE;
                    pk_done_r <= 1'b1;
                    if (parse_mode_r == 3'd4) begin
                        rep_ok_p <= rep_ok_acc && (p_len == 8'd6);
                    end else begin
                        // interface priority: boot keyboard > boot mouse >
                        // generic HID (gamepad).  A lower-priority interface seen
                        // first must not hide a later boot keyboard.
                        if (!kbd_if_found) begin
                            if (mb_active) begin
                                kbd_if_found   <= 1'b1;
                                kbd_ep_found   <= 1'b1;
                                kbd_iface_p    <= mb_if;
                                kbd_ep_p       <= mb_ep;
                                kbd_mps_p      <= mb_mps;
                                kbd_interval_p <= mb_iv;
                                kbd_typ_p      <= 2'd2;
                            end else if (fb_active) begin
                                kbd_if_found   <= 1'b1;
                                kbd_ep_found   <= 1'b1;
                                kbd_iface_p    <= fb_if;
                                kbd_ep_p       <= fb_ep;
                                kbd_mps_p      <= fb_mps;
                                kbd_interval_p <= fb_iv;
                                kbd_typ_p      <= 2'd3;
                            end
                        end
                    end
                end else begin
                    if (parse_mode_r == 3'd4) begin
                        // HID Report Descriptor minimal Game Pad/Joystick
                        // prefix: 05 01 09 {04|05} A1 01, exactly 6 bytes.
                        case (p_idx)
                            8'd0: if (p_byte != 8'h05) rep_ok_acc <= 1'b0;
                            8'd1: if (p_byte != 8'h01) rep_ok_acc <= 1'b0;
                            8'd2: if (p_byte != 8'h09) rep_ok_acc <= 1'b0;
                            8'd3: if (p_byte != 8'h04 && p_byte != 8'h05)
                                      rep_ok_acc <= 1'b0;
                            8'd4: if (p_byte != 8'hA1) rep_ok_acc <= 1'b0;
                            8'd5: if (p_byte != 8'h01) rep_ok_acc <= 1'b0;
                            default: rep_ok_acc <= 1'b0;
                        endcase
                    end else if (parse_mode_r == 3'd0) begin
                        // device descriptor
                        if (p_idx == 8'd4) dev_class_p <= p_byte;
                        if (p_idx == 8'd7) dev_mps_p   <= p_byte;
                    end else if (parse_mode_r == 3'd2) begin
                        // hub descriptor
                        if (p_idx == 8'd2) hub_ports_p <= p_byte;
                        if (p_idx == 8'd5) hub_pwr_p   <= p_byte;
                    end else if (parse_mode_r == 3'd3) begin
                        // port status/change (4 bytes)
                        case (p_idx[1:0])
                            2'd0: ps_sl <= p_byte;
                            2'd1: ps_sh <= p_byte;
                            2'd2: ps_cl <= p_byte;
                        endcase
                    end else begin
                        // config descriptor walk (mode 1)
                        if (sub == 8'd0) begin
                            d_len <= p_byte;
                            if (p_byte > 8'd1) sub <= 8'd1;
                            else               sub <= 8'd0;
                        end else begin
                            if (sub == 8'd1) begin
                                d_type <= p_byte;
                            end else begin
                                case (d_type)
                                8'd2: case (sub)
                                    8'd2: cfg_total_lo_p <= p_byte;
                                    8'd3: cfg_total_hi_p <= p_byte;
                                    8'd5: cfg_value_p    <= p_byte;
                                    default: ;
                                endcase
                                8'd4: case (sub)
                                    8'd2: begin
                                        cur_iface   <= p_byte;
                                        iface_class <= 8'd0;
                                        iface_sub   <= 8'd0;
                                        iface_alt   <= 8'd0;
                                        // any new interface terminates the candidate
                                        cand_active <= 1'b0;
                                    end
                                    8'd3: iface_alt <= p_byte;
                                    8'd5: iface_class <= p_byte;
                                    8'd6: iface_sub   <= p_byte;
                                    8'd7: begin
                                        if (iface_alt == 8'd0 &&
                                            iface_class == 8'd3 &&
                                            !kbd_if_found &&
                                            (iface_sub != 8'd1 || p_byte == 8'd1 ||
                                             p_byte == 8'd2)) begin
                                            cand_active <= 1'b1;
                                            cand_if     <= cur_iface;
                                            if (iface_sub != 8'd1)
                                                cand_typ <= 2'd3; // generic HID / gamepad
                                            else if (p_byte == 8'd1)
                                                cand_typ <= 2'd1; // boot keyboard
                                            else
                                                cand_typ <= 2'd2; // boot mouse
                                        end
                                        if (iface_alt == 8'd0 &&
                                            iface_class == 8'd9)
                                            hub_iface_p <= 1'b1;
                                    end
                                    default: ;
                                endcase
                                8'd5: case (sub)
                                    8'd2: ep_addr   <= p_byte;
                                    8'd3: ep_attr   <= p_byte;
                                    8'd4: ep_mps_lo <= p_byte;
                                    8'd6: begin
                                        if (cand_active && !kbd_if_found &&
                                            ep_addr[7] &&
                                            ep_addr[3:0] != 4'd0 &&
                                            ep_attr[1:0] == 2'd3) begin
                                            // commit interface+endpoint pair
                                            // only when the endpoint is found;
                                            // a generic-HID (gamepad) pair is
                                            // only a fallback for later boot-
                                            // class interfaces
                                            cand_active <= 1'b0;
                                            if (cand_typ == 2'd3) begin
                                                // generic HID: lowest priority;
                                                // keep up to two alt0
                                                // interface+endpoint candidates
                                                if (!fb_active && !mb_active) begin
                                                    fb_active <= 1'b1;
                                                    fb_if     <= cand_if;
                                                    fb_ep     <= ep_addr[3:0];
                                                    fb_iv     <= p_byte;
                                                    if (ep_mps_lo > 8'd64)
                                                        fb_mps <= 7'd64;
                                                    else
                                                        fb_mps <= ep_mps_lo[6:0];
                                                end else if (fb_active &&
                                                             !fb2_active &&
                                                             !mb_active) begin
                                                    fb2_active <= 1'b1;
                                                    fb2_if     <= cand_if;
                                                    fb2_ep     <= ep_addr[3:0];
                                                    fb2_iv     <= p_byte;
                                                    if (ep_mps_lo > 8'd64)
                                                        fb2_mps <= 7'd64;
                                                    else
                                                        fb2_mps <= ep_mps_lo[6:0];
                                                end
                                            end else if (cand_typ == 2'd2) begin
                                                // boot mouse: below keyboard
                                                if (!mb_active) begin
                                                    mb_active <= 1'b1;
                                                    mb_if     <= cand_if;
                                                    mb_ep     <= ep_addr[3:0];
                                                    mb_iv     <= p_byte;
                                                    if (ep_mps_lo > 8'd64)
                                                        mb_mps <= 7'd64;
                                                    else
                                                        mb_mps <= ep_mps_lo[6:0];
                                                end
                                            end else begin
                                                // boot keyboard: highest
                                                kbd_if_found <= 1'b1;
                                                kbd_ep_found <= 1'b1;
                                                kbd_iface_p  <= cand_if;
                                                kbd_ep_p     <= ep_addr[3:0];
                                                kbd_interval_p <= p_byte;
                                                kbd_typ_p    <= 2'd1;
                                                if (ep_mps_lo > 8'd64)
                                                    kbd_mps_p <= 7'd64;
                                                else
                                                    kbd_mps_p <= ep_mps_lo[6:0];
                                            end
                                        end
                                    end
                                    default: ;
                                endcase
                                default: ;
                                endcase
                            end
                            if (d_len == 8'd0 || sub >= dlen_m1)
                                sub <= 8'd0;
                            else
                                sub <= sub + 8'd1;
                        end
                    end
                    p_idx <= p_idx + 8'd1;
                end
            end
        end
    end

    // ------------------------------------------------------------ poll engine
    localparam [1:0] POL_IDLE = 2'd0, POL_REQ = 2'd1, POL_WAIT = 2'd2;
    reg [1:0] pol_st;
    reg [1:0] p_sel;                 // slot whose IN transaction is in flight
    reg [63:0] hid_rep_q;
    reg        poll_fatal;

    // G2.3: one child slot per hub port (slot index = port index 0..3; a
    // direct root HID uses slot 0 with address 1).  Per-slot state: address,
    // speed, endpoint, poll period/timer, toggle, HID type and error count.
    // At most one active slot per HID type (a second device of the same type
    // stays isolated).
    reg [3:0]  slot_valid;
    reg [3:0]  slot_ls;
    reg [3:0]  slot_toggle;
    reg [3:0]  slot_ep [0:3];
    reg [6:0]  slot_addr [0:3];
    reg [7:0]  slot_period [0:3];
    reg [7:0]  slot_ms [0:3];
    reg [1:0]  slot_typ [0:3];
    reg [2:0]  slot_err [0:3];

    // load / clear interface from the sequencer
    reg        slot_load, slot_clear;
    reg [1:0]  ld_slot, clr_slot;
    reg [6:0]  ld_addr;
    reg        ld_ls;
    reg [3:0]  ld_ep;
    reg [7:0]  ld_period;
    reg [1:0]  ld_typ;
    reg        hub_mode;

    // bInterval -> poll period (ms): LS = bInterval ms; FS = 2^(bInterval-1)
    // ms, capped at 32 ms; 0 falls back to POLL_MS.
    function [7:0] calc_period;
        input [7:0] iv;
        begin
            if (iv == 8'd0)
                calc_period = (POLL_MS_8 == 8'd0) ? 8'd1 : POLL_MS_8;
            else
                calc_period = iv;
        end
    endfunction

    wire [3:0] m_kbd   = {slot_typ[3]==2'd1, slot_typ[2]==2'd1,
                          slot_typ[1]==2'd1, slot_typ[0]==2'd1};
    wire [3:0] m_mouse = {slot_typ[3]==2'd2, slot_typ[2]==2'd2,
                          slot_typ[1]==2'd2, slot_typ[0]==2'd2};
    wire [3:0] m_game  = {slot_typ[3]==2'd3, slot_typ[2]==2'd3,
                          slot_typ[1]==2'd3, slot_typ[0]==2'd3};
    assign kbd_on   = |(slot_valid & m_kbd);
    assign mouse_on = |(slot_valid & m_mouse);
    assign game_on  = |(slot_valid & m_game);
    assign typ      = kbd_on ? 2'd1 : (mouse_on ? 2'd2 : (game_on ? 2'd3 : 2'd0));

    // Latch every due slot on each tick; drain the batch between ticks.
    reg [3:0] poll_pending;
    wire [3:0] slot_due = slot_valid & poll_pending;
    wire [3:0] tick_due = slot_valid &
        { (slot_ms[3] >= (slot_period[3] - 8'd1)),
          (slot_ms[2] >= (slot_period[2] - 8'd1)),
          (slot_ms[1] >= (slot_period[1] - 8'd1)),
          (slot_ms[0] >= (slot_period[0] - 8'd1)) };
    // round-robin among due slots starting at pol_rr: a bInterval=1 slot that
    // NAKs every ms must not starve the other HID slots
    reg [1:0] pol_rr;
    reg [1:0] due_sel;
    always @(*) begin
        case (pol_rr)
        2'd0: due_sel = slot_due[0] ? 2'd0 : slot_due[1] ? 2'd1 :
                        slot_due[2] ? 2'd2 : slot_due[3] ? 2'd3 : 2'd0;
        2'd1: due_sel = slot_due[1] ? 2'd1 : slot_due[2] ? 2'd2 :
                        slot_due[3] ? 2'd3 : slot_due[0] ? 2'd0 : 2'd1;
        2'd2: due_sel = slot_due[2] ? 2'd2 : slot_due[3] ? 2'd3 :
                        slot_due[0] ? 2'd0 : slot_due[1] ? 2'd1 : 2'd2;
        default: due_sel = slot_due[3] ? 2'd3 : slot_due[0] ? 2'd0 :
                        slot_due[1] ? 2'd1 : slot_due[2] ? 2'd2 : 2'd3;
        endcase
    end

    wire p_req = (pol_st == POL_REQ);
    wire p_gnt, p_done;
    reg  p_gnt_r, p_done_r;
    assign p_gnt  = p_gnt_r;
    assign p_done = p_done_r;

    // report payload bytes of the slot being polled
    wire [7:0] rb0 = sie_in_buf[7:0];
    wire [7:0] rb1 = sie_in_buf[15:8];
    wire [7:0] rb2 = sie_in_buf[23:16];
    wire [7:0] rb3 = sie_in_buf[31:24];
    wire [7:0] rb4 = sie_in_buf[39:32];
    wire [7:0] rb5 = sie_in_buf[47:40];
    wire [7:0] rb6 = sie_in_buf[55:48];
    wire       gp_valid = (rb0[1:0] != 2'b10);

    task slot_fail;
        begin
            if (slot_err[p_sel] == POLL_ERR_LIMIT - 1) begin
                slot_err[p_sel]    <= 3'd0;
                slot_valid[p_sel]  <= 1'b0;
                slot_toggle[p_sel] <= 1'b0;
                case (slot_typ[p_sel])
                2'd1: begin
                    key_modifiers <= 8'd0;
                    key1 <= 8'd0; key2 <= 8'd0; key3 <= 8'd0; key4 <= 8'd0;
                    hid_rep_q <= 64'd0;
                    report    <= 1'b1;
                    kbd_report <= 1'b1;
                end
                2'd2: begin
                    mouse_btn <= 8'd0;
                    mouse_dx  <= 8'sd0;
                    mouse_dy  <= 8'sd0;
                end
                default: begin
                    game_l <= 1'b0; game_r <= 1'b0;
                    game_u <= 1'b0; game_d <= 1'b0;
                    game_a <= 1'b0; game_b <= 1'b0;
                    game_x <= 1'b0; game_y <= 1'b0;
                    game_sel <= 1'b0; game_sta <= 1'b0;
                end
                endcase
                if (!hub_mode) poll_fatal <= 1'b1;
            end else begin
                slot_err[p_sel] <= slot_err[p_sel] + 3'd1;
            end
        end
    endtask

    always @(posedge clk) begin
        if (rst || core_rst) begin
            pol_st       <= POL_IDLE;
            p_sel        <= 2'd0;
            pol_rr       <= 2'd0;
            poll_pending <= 4'd0;
            slot_valid   <= 4'd0;
            slot_ls      <= 4'd0;
            slot_toggle  <= 4'd0;
            slot_ep[0] <= 4'd0; slot_ep[1] <= 4'd0;
            slot_ep[2] <= 4'd0; slot_ep[3] <= 4'd0;
            slot_addr[0] <= 7'd0; slot_addr[1] <= 7'd0;
            slot_addr[2] <= 7'd0; slot_addr[3] <= 7'd0;
            slot_period[0] <= 8'd10; slot_period[1] <= 8'd10;
            slot_period[2] <= 8'd10; slot_period[3] <= 8'd10;
            slot_ms[0] <= 8'd0; slot_ms[1] <= 8'd0;
            slot_ms[2] <= 8'd0; slot_ms[3] <= 8'd0;
            slot_typ[0] <= 2'd0; slot_typ[1] <= 2'd0;
            slot_typ[2] <= 2'd0; slot_typ[3] <= 2'd0;
            slot_err[0] <= 3'd0; slot_err[1] <= 3'd0;
            slot_err[2] <= 3'd0; slot_err[3] <= 3'd0;
            report       <= 1'b0;
            kbd_report   <= 1'b0;
            mouse_report <= 1'b0;
            key_modifiers<= 8'd0;
            key1         <= 8'd0;
            key2         <= 8'd0;
            key3         <= 8'd0;
            key4         <= 8'd0;
            hid_rep_q    <= 64'd0;
            mouse_btn    <= 8'd0;
            mouse_dx     <= 8'sd0;
            mouse_dy     <= 8'sd0;
            game_l       <= 1'b0;
            game_r       <= 1'b0;
            game_u       <= 1'b0;
            game_d       <= 1'b0;
            game_a       <= 1'b0;
            game_b       <= 1'b0;
            game_x       <= 1'b0;
            game_y       <= 1'b0;
            game_sel     <= 1'b0;
            game_sta     <= 1'b0;
            poll_fatal   <= 1'b0;
        end else begin
            report       <= 1'b0;
            kbd_report   <= 1'b0;
            mouse_report <= 1'b0;
            poll_fatal   <= 1'b0;

            // per-slot millisecond timers (saturate at period-1)
            if (ms_tick) begin
                poll_pending <= tick_due;
                if (slot_valid[0] && slot_ms[0] < (slot_period[0] - 8'd1))
                    slot_ms[0] <= slot_ms[0] + 8'd1;
                if (slot_valid[1] && slot_ms[1] < (slot_period[1] - 8'd1))
                    slot_ms[1] <= slot_ms[1] + 8'd1;
                if (slot_valid[2] && slot_ms[2] < (slot_period[2] - 8'd1))
                    slot_ms[2] <= slot_ms[2] + 8'd1;
                if (slot_valid[3] && slot_ms[3] < (slot_period[3] - 8'd1))
                    slot_ms[3] <= slot_ms[3] + 8'd1;
            end

            // clear one slot (port unplugged / isolated / poll failed)
            if (slot_clear) begin
                poll_pending[clr_slot] <= 1'b0;
                if (slot_valid[clr_slot]) begin
                    case (slot_typ[clr_slot])
                    2'd1: begin
                        key_modifiers <= 8'd0;
                        key1 <= 8'd0; key2 <= 8'd0; key3 <= 8'd0; key4 <= 8'd0;
                        hid_rep_q <= 64'd0;
                        report    <= 1'b1;
                        kbd_report <= 1'b1;
                    end
                    2'd2: begin
                        mouse_btn <= 8'd0;
                        mouse_dx  <= 8'sd0;
                        mouse_dy  <= 8'sd0;
                    end
                    default: begin
                        game_l <= 1'b0; game_r <= 1'b0;
                        game_u <= 1'b0; game_d <= 1'b0;
                        game_a <= 1'b0; game_b <= 1'b0;
                        game_x <= 1'b0; game_y <= 1'b0;
                        game_sel <= 1'b0; game_sta <= 1'b0;
                    end
                    endcase
                end
                slot_valid[clr_slot]  <= 1'b0;
                slot_toggle[clr_slot] <= 1'b0;
                slot_err[clr_slot]    <= 3'd0;
                slot_ms[clr_slot]     <= 8'd0;
            end

            // load one slot (device enumeration finished)
            if (slot_load) begin
                poll_pending[ld_slot] <= 1'b0;
                slot_valid[ld_slot]   <= 1'b1;
                slot_addr[ld_slot]    <= ld_addr;
                slot_ls[ld_slot]      <= ld_ls;
                slot_ep[ld_slot]      <= ld_ep;
                slot_period[ld_slot]  <= ld_period;
                slot_ms[ld_slot]      <= 8'd0;
                slot_toggle[ld_slot]  <= 1'b0;
                slot_typ[ld_slot]     <= ld_typ;
                slot_err[ld_slot]     <= 3'd0;
            end

            if (txn_rst && !((pol_st == POL_WAIT) && p_done)) begin
                // reset-timeout abort during poll request/wait: drop the
                // wait state, keep slot/toggle/errors, poll again next period
                pol_st <= POL_IDLE;
            end else begin
                case (pol_st)
                POL_IDLE: begin
                    if (|slot_due) begin
                        p_sel  <= due_sel;
                        pol_rr <= due_sel + 2'd1;
                        pol_st <= POL_REQ;
                    end
                end

                POL_REQ: if (p_gnt) begin
                    pol_st <= POL_WAIT;
                    // Consume the request on grant. A subsequent tick can
                    // queue the next IN while this transaction is in flight.
                    if (!ms_tick) poll_pending[p_sel] <= 1'b0;
                end else if (!slot_valid[p_sel]) pol_st <= POL_IDLE;

                POL_WAIT: if (p_done) begin
                    pol_st <= POL_IDLE;
                    // Longer intervals restart at completion; discard ticks
                    // generated from their old saturated timer.
                    if (slot_period[p_sel] != 8'd1)
                        poll_pending[p_sel] <= 1'b0;
                    if (slot_valid[p_sel] &&
                        !(slot_clear && (clr_slot == p_sel)) &&
                        !(slot_load  && (ld_slot  == p_sel))) begin
                        slot_ms[p_sel] <= 8'd0;
                        if (sie_result == 2'd0) begin
                            if (sie_rx_pid[7:4] == ~sie_rx_pid[3:0] &&
                                sie_rx_pid[3:0] ==
                                    (slot_toggle[p_sel] ? 4'hB : 4'h3)) begin
                                slot_toggle[p_sel] <= ~slot_toggle[p_sel];
                                case (slot_typ[p_sel])
                                2'd1: begin
                                    if (sie_len7 == 7'd8) begin
                                        slot_err[p_sel] <= 3'd0;
                                        key_modifiers <= sie_in_buf[7:0];
                                        key1          <= sie_in_buf[23:16];
                                        key2          <= sie_in_buf[31:24];
                                        key3          <= sie_in_buf[39:32];
                                        key4          <= sie_in_buf[47:40];
                                        hid_rep_q     <= sie_in_buf;
                                        report        <= 1'b1;
                                        kbd_report    <= 1'b1;
                                    end else slot_fail;
                                end
                                2'd2: begin
                                    if (sie_len7 >= 7'd3 && sie_len7 <= 7'd8) begin
                                        slot_err[p_sel] <= 3'd0;
                                        mouse_btn <= rb0;
                                        mouse_dx  <= rb1;
                                        mouse_dy  <= rb2;
                                        hid_rep_q <= sie_in_buf;
                                        report        <= 1'b1;
                                        mouse_report  <= 1'b1;
                                    end else slot_fail;
                                end
                                default: begin
                                    if (sie_len7 >= 7'd1 && sie_len7 <= 7'd8) begin
                                        slot_err[p_sel] <= 3'd0;
                                        if (gp_valid) begin
                                            game_l <= 1'b0; game_r <= 1'b0;
                                            game_u <= 1'b0; game_d <= 1'b0;
                                        end
                                        if (rb0 == 8'h00) begin
                                            game_l <= 1'b1; game_r <= 1'b0;
                                        end else if (rb0 == 8'hff) begin
                                            game_l <= 1'b0; game_r <= 1'b1;
                                        end
                                        if (sie_len7 >= 7'd2) begin
                                            if (rb1 == 8'h00) begin
                                                game_u <= 1'b1; game_d <= 1'b0;
                                            end else if (rb1 == 8'hff) begin
                                                game_u <= 1'b0; game_d <= 1'b1;
                                            end
                                        end
                                        if (gp_valid && sie_len7 >= 7'd4) begin
                                            if (rb3[7:6] == 2'b00) begin
                                                game_l <= 1'b1; game_r <= 1'b0;
                                            end else if (rb3[7:6] == 2'b11) begin
                                                game_l <= 1'b0; game_r <= 1'b1;
                                            end
                                        end
                                        if (gp_valid && sie_len7 >= 7'd5) begin
                                            if (rb4[7:6] == 2'b00) begin
                                                game_u <= 1'b1; game_d <= 1'b0;
                                            end else if (rb4[7:6] == 2'b11) begin
                                                game_u <= 1'b0; game_d <= 1'b1;
                                            end
                                        end
                                        if (gp_valid && sie_len7 >= 7'd6) begin
                                            game_x   <= rb5[4];
                                            game_a   <= rb5[5];
                                            game_b   <= rb5[6];
                                            game_y   <= rb5[7];
                                        end
                                        if (gp_valid && sie_len7 >= 7'd7) begin
                                            game_sel <= rb6[4];
                                            game_sta <= rb6[5];
                                        end
                                        hid_rep_q <= sie_in_buf;
                                        report    <= 1'b1;
                                    end else slot_fail;
                                end
                                endcase
                            end else begin
                                // duplicate DATA (same toggle) or bad PID:
                                // do not publish, do not flip expected toggle
                                slot_fail;
                            end
                        end else if (sie_result == 2'd1) begin
                            slot_err[p_sel] <= 3'd0;   // NAK is normal
                        end else begin
                            slot_fail;
                        end
                    end
                end

                default: pol_st <= POL_IDLE;
                endcase
            end
        end
    end

    // ------------------------------------------------------------ arbiter
    localparam [1:0] A_IDLE = 2'd0, A_GO = 2'd1, A_WAIT = 2'd2;
    reg        sie_start_r;
    assign sie_start = sie_start_r;
    reg        s_gnt;
    reg        ctl_turn;             // next arbitration prefers control

    reg        sof_pend;
    reg [15:0] sof_cnt;
    reg        rec_armed;
    wire       sof_enable = (pst != P_RST) && (pst != P_WAITLS) &&
                            (pst != P_ERR) &&
                            !((pst == P_REC) && !rec_armed);
    wire [15:0] sof_rem = SOF_CYCLES_W - sof_cnt;
    wire       sof_guard = sof_enable && !sof_pend &&
                           (sof_rem <= FRAME_GUARD_W + 16'd1);

    always @(posedge clk) begin
        if (rst || core_rst) begin
            sof_cnt  <= 16'd0;
            sof_pend <= 1'b0;
        end else if (!sof_enable) begin
            sof_cnt  <= 16'd0;
            sof_pend <= 1'b0;
        end else if (s_gnt) begin
            sof_cnt  <= 16'd0;
            sof_pend <= 1'b0;
        end else begin
            if (sof_cnt >= SOF_LAST_W) begin
                sof_cnt  <= 16'd0;
                sof_pend <= 1'b1;
            end else begin
                sof_cnt <= sof_cnt + 16'd1;
            end
        end
    end

    always @(posedge clk) begin
        if (txn_rst) begin
            arb_st     <= A_IDLE;
            arb_owner  <= 2'd0;
            arb_kind   <= 2'd3;
            arb_ep     <= 4'd0;
            arb_data1  <= 1'b0;
            arb_addr   <= 7'd0;
            arb_len    <= 4'd0;
            arb_ls     <= 1'b0;
            sie_start_r<= 1'b0;
            s_gnt      <= 1'b0;
            ctl_turn   <= 1'b0;
            p_gnt_r    <= 1'b0;
            c_gnt_r    <= 1'b0;
            p_done_r   <= 1'b0;
            c_done_r   <= 1'b0;
        end else begin
            sie_start_r <= 1'b0;
            s_gnt       <= 1'b0;
            p_gnt_r     <= 1'b0;
            c_gnt_r     <= 1'b0;
            p_done_r    <= 1'b0;
            c_done_r    <= 1'b0;
            if (sie_done && arb_st == A_WAIT) begin
                case (arb_owner)
                    2'd0: ;
                    2'd1: p_done_r <= 1'b1;
                    default: c_done_r <= 1'b1;
                endcase
                arb_st <= A_IDLE;
            end
            if (arb_st == A_IDLE && !(sie_done)) begin
                if (pst != P_ESCD) begin
                    if (sof_pend && sof_enable) begin
                        arb_owner   <= 2'd0;
                        arb_ls      <= 1'b0;
                        arb_kind    <= 2'd3;
                        arb_ep      <= 4'd0;
                        arb_data1   <= 1'b0;
                        arb_addr    <= 7'd0;
                        arb_len     <= 4'd0;
                        sie_start_r <= 1'b1;
                        s_gnt       <= 1'b1;
                        arb_st      <= A_GO;
                    end else if (!sof_guard && p_req && slot_valid[p_sel] &&
                                 !(slot_clear && clr_slot == p_sel) && !(c_req && ctl_turn)) begin
                        arb_owner   <= 2'd1;
                        arb_ls      <= slot_ls[p_sel];
                        arb_kind    <= 2'd2;
                        arb_ep      <= slot_ep[p_sel];
                        arb_data1   <= 1'b0;
                        arb_addr    <= slot_addr[p_sel];
                        arb_len     <= 4'd0;
                        sie_start_r <= 1'b1;
                        p_gnt_r     <= 1'b1;
                        if (c_req) ctl_turn <= 1'b1;
                        arb_st      <= A_GO;
                    end else if (!sof_guard && c_req) begin
                        arb_owner   <= 2'd2;
                        arb_ls      <= ctl_ls;
                        arb_kind    <= c_kind;
                        arb_ep      <= 4'd0;
                        arb_data1   <= c_data1;
                        arb_addr    <= ctl_addr;
                        arb_len     <= c_len;
                        sie_start_r <= 1'b1;
                        c_gnt_r     <= 1'b1;
                        ctl_turn    <= 1'b0;
                        arb_st      <= A_GO;
                    end
                end
            end else if (arb_st == A_GO) begin
                arb_st <= A_WAIT;
            end
        end
    end

    // ------------------------------------------------------------ sequencer registers
    reg [21:0] cyc_cnt;
    reg [2:0]  enum_err;
    reg [2:0]  hub_err;
    reg [2:0]  pwr_idx;
    reg [11:0] rst_ms;
    reg [7:0]  hub_ms;
    reg [7:0]  root_mps;
    reg [7:0]  root_cfgval;
    reg [7:0]  root_iface;
    reg [3:0]  root_ep;
    reg [6:0]  root_kbd_mps;
    reg [7:0]  root_kbd_interval;
    reg        root_is_hub;
    reg [2:0]  root_type;          // 0 none, 1 hub, 2 kbd
    reg [2:0]  hub_nports;
    reg [7:0]  hub_pwrgood;
    reg [6:0]  root_addr;
    reg [7:0]  child_mps;
    reg [7:0]  child_cfgval;
    reg [7:0]  child_iface;
    reg [3:0]  child_ep;
    reg [6:0]  child_kbd_mps;
    reg [7:0]  child_kbd_interval;
    reg [1:0]  child_typ;
    reg        child_ls;
    reg [1:0]  root_typ;
    reg        hid_rep_tried2;
    reg [1:0]  cur_port;
    reg [3:0]  port_have_dev;
    reg [3:0]  port_isolated;
    reg [3:0]  port_en_seen;
    reg [3:0]  port_addressed;    // child has responded at its new address
    reg [3:0]  port_rst_pend;     // port reset issued, completion not seen yet
    // Stuck PORT_RESET episode state.  Preserved across the one automatic
    // upstream bus reset (P_RST); cleared only by external rst or by a full
    // GET_PORT_STATUS with POWER=1 and CONNECTION=0.
    reg [3:0]  stuck_mask;
    reg [3:0]  stuck_ok;          // isolation verified: full PWR=1 RST=0 EN=0
    reg        esc_done;          // upstream SE0 reset already issued
    reg [3:0]  port_q_tries [0:3];
    reg [10:0] port_q_timer [0:3];
    reg [2:0]  clr_step;
    reg        run_ok;

    wire sof_busy = ((arb_st != A_IDLE) && (arb_owner == 2'd0)) || s_gnt ||
                    ((arb_st == A_IDLE) && sof_pend && sof_enable);

    wire [7:0] port_num   = {5'd0, cur_port} + 8'd1;
    wire [6:0] child_addr = 7'd2 + {5'd0, cur_port};
    wire [63:0] SU_ADDR_C = {40'd0, 1'b0, child_addr, 8'h05, 8'h00};
    wire [3:0] onehot_cur = 4'b0001 << cur_port;
    // isolated port whose PORT_ENABLE is still seen set but whose child never
    // got its address (device still answers address 0): do not start another
    // port's enumeration until its enable is cleared (no address-0 collision)
    wire [3:0] ghost0_busy = port_isolated & ~port_addressed &
                             (port_en_seen | port_rst_pend) & ~onehot_cur;
    wire same_type_busy =
        ((kbd_typ_p == 2'd1) && (|(slot_valid & m_kbd   & ~onehot_cur))) ||
        ((kbd_typ_p == 2'd2) && (|(slot_valid & m_mouse & ~onehot_cur))) ||
        ((kbd_typ_p == 2'd3) && (|(slot_valid & m_game  & ~onehot_cur)));
    wire [63:0] SU_GETSTAT = {16'h0004, 8'h00, port_num, 16'h0000, 16'h00A3};
    wire [63:0] SU_SETRST  = {16'h0000, 8'h00, port_num, 16'h0004, 16'h0323};
    wire [63:0] SU_CLR16   = {16'h0000, 8'h00, port_num, 16'h0010, 16'h0123};
    wire [63:0] SU_CLR20   = {16'h0000, 8'h00, port_num, 16'h0014, 16'h0123};
    wire [63:0] SU_CLR17   = {16'h0000, 8'h00, port_num, 16'h0011, 16'h0123};
    wire [63:0] SU_CLREN   = {16'h0000, 8'h00, port_num, 16'h0001, 16'h0123};
    wire [7:0]  cfg_wlen8  = (cfg_total_p > 16'd128) ? 8'd128
                                                     : cfg_total_p[7:0];
    wire [63:0] SU_CFGFULL = {{8'd0, cfg_wlen8}, 16'h0000, 32'h0200_0680};
    wire [63:0] SU_SETCFG_R = {32'd0, 8'd0, root_cfgval, 16'h0900};
    wire [63:0] SU_SETCFG_C = {32'd0, 8'd0, child_cfgval, 16'h0900};
    wire [63:0] SU_PROTO_R = {16'h0000, 8'h00, root_iface, 16'h0000, 16'h0B21};
    wire [63:0] SU_LED_R   = {16'h0001, 8'h00, root_iface, 16'h0200, 16'h0921};
    wire [63:0] SU_PROTO_C = {16'h0000, 8'h00, child_iface, 16'h0000, 16'h0B21};
    wire [63:0] SU_LED_C   = {16'h0001, 8'h00, child_iface, 16'h0200, 16'h0921};
    // HID Report Descriptor: GET_DESCRIPTOR(0x22), standard, recipient
    // interface, wIndex = selected interface, 6-byte minimal prefix.
    wire [63:0] SU_REP_R   = {16'h0006, 8'h00, root_iface, 16'h2200, 16'h0681};
    wire [63:0] SU_REP_C   = {16'h0006, 8'h00, child_iface, 16'h2200, 16'h0681};

    // Isolate the active port: clear PORT_ENABLE, PORT_RESET, C_PORT_RESET,
    // C_PORT_ENABLE and C_PORT_CONNECTION (P_ISOW launches each step).
    task launch_isolate;
        begin
            port_have_dev[cur_port] <= 1'b1;
            port_isolated[cur_port] <= 1'b1;
            port_q_timer[cur_port] <= 11'd0;
            clr_step <= 3'd0;
            enum_err <= 3'd0;
            pst      <= P_ISOW;
        end
    endtask

    // finish a hub-child enumeration: load the port's slot and run
    task finish_child;
        begin
            ld_slot   <= cur_port;
            ld_addr   <= child_addr;
            ld_ls     <= child_ls;
            ld_ep     <= child_ep;
            ld_period <= calc_period(child_kbd_interval);
            ld_typ    <= child_typ;
            slot_load <= 1'b1;
            port_have_dev[cur_port] <= 1'b1;
            port_isolated[cur_port] <= 1'b0;
            port_q_tries[cur_port] <= 4'd0;
            port_q_timer[cur_port] <= 11'd0;
            // Resume at the next port even if this slot quickly fails again.
            cur_port  <= cur_port_nxt2;
            hub_ms   <= 8'd0;
            run_ok   <= 1'b1;
            pst      <= P_RUN;
        end
    endtask

    // finish a direct root HID enumeration (slot 0, address 1)
    task finish_root;
        begin
            ld_slot   <= 2'd0;
            ld_addr   <= root_addr;
            ld_ls     <= 1'b0;
            ld_ep     <= root_ep;
            ld_period <= calc_period(root_kbd_interval);
            ld_typ    <= root_typ;
            slot_load <= 1'b1;
            hub_mode  <= 1'b0;
            run_ok    <= 1'b1;
            cur_port  <= 2'd0;
            hub_ms    <= 8'd0;
            pst       <= P_RUN;
        end
    endtask

    // USB 2.0 11.24.2: C_PORT_CONNECTION(16) first so a reconnect during
    // the remaining cleanup steps sets C_CONNECTION again and is not lost.
    // ClearFeature selectors: C_PORT_RESET(20), C_PORT_ENABLE(17),
    // PORT_ENABLE(1); PORT_RESET(4) is SetFeature-only and is NOT cleared.
    wire [4:0] clr_feat_step = (clr_step == 3'd0) ? 5'd16 :
                               (clr_step == 3'd1) ? 5'd20 :
                               (clr_step == 3'd2) ? 5'd17 : 5'd1;

    wire p_conn  = ps_sl[0];
    wire p_en    = ps_sl[1];
    wire p_rst   = ps_sl[4];
    wire p_ls    = ps_sh[1];
    wire p_pwr   = ps_sh[0];
    wire c_conn  = ps_cl[0];
    wire c_en    = ps_cl[1];
    wire c_rst   = ps_cl[4];
    wire chg_any = c_conn | c_en | c_rst;
    wire stuck_any   = |stuck_mask;
    wire global_verify = |(stuck_mask & ~stuck_ok);
    wire esc_no_reset  = esc_done && stuck_any;
    wire enum_block    = (ghost0_busy != 4'd0) || global_verify;

    // advance the round-robin port index
    wire [2:0] cur_port_next = ({1'b0, cur_port} + 3'd1 >= hub_nports) ?
                               3'd0 : ({1'b0, cur_port} + 3'd1);
    wire [1:0] cur_port_nxt2 = cur_port_next[1:0];
    // launch helper for control jobs (nonblocking assignments are done
    // inline in the state machine below)

    always @(posedge clk) begin
        if (rst) begin
            pst          <= P_RST;
            ctl_go       <= 1'b0;
            ctl_su       <= 64'd0;
            ctl_has_out  <= 1'b0;
            ctl_ob       <= 64'd0;
            ctl_olen     <= 4'd0;
            ctl_addr     <= 7'd0;
            ctl_ls       <= 1'b0;
            ctl_mps      <= 7'd8;
            parse_go     <= 1'b0;
            parse_mode_r <= 3'd0;
            parse_len    <= 8'd0;
            slot_load    <= 1'b0;
            slot_clear   <= 1'b0;
            ld_slot      <= 2'd0;
            clr_slot     <= 2'd0;
            ld_addr      <= 7'd0;
            ld_ls        <= 1'b0;
            ld_ep        <= 4'd0;
            ld_period    <= 8'd10;
            ld_typ       <= 2'd0;
            hub_mode     <= 1'b0;
            run_ok       <= 1'b0;
            cyc_cnt      <= 22'd0;
            ms_dly       <= 12'd0;
            enum_err     <= 3'd0;
            hub_err      <= 3'd0;
            pwr_idx      <= 3'd0;
            rst_ms       <= 12'd0;
            rst_abort    <= 1'b0;
            clr_step     <= 3'd0;
            port_q_tries[0] <= 4'd0; port_q_tries[1] <= 4'd0;
            port_q_tries[2] <= 4'd0; port_q_tries[3] <= 4'd0;
            port_q_timer[0] <= 11'd0; port_q_timer[1] <= 11'd0;
            port_q_timer[2] <= 11'd0; port_q_timer[3] <= 11'd0;
            hub_ms       <= 8'd0;
            frame        <= 11'd0;
            rec_armed    <= 1'b0;
            root_mps     <= 8'd8;
            root_cfgval  <= 8'd1;
            root_iface   <= 8'd0;
            root_ep      <= 4'd0;
            root_kbd_mps <= 7'd8;
            root_kbd_interval <= 8'd0;
            root_is_hub   <= 1'b0;
            root_type    <= 3'd0;
            hub_nports   <= 3'd0;
            hub_pwrgood  <= 8'd0;
            root_addr    <= 7'd0;
            child_mps    <= 8'd8;
            child_cfgval <= 8'd1;
            child_iface  <= 8'd0;
            child_ep     <= 4'd0;
            child_kbd_mps<= 7'd8;
            child_kbd_interval <= 8'd0;
            child_typ    <= 2'd0;
            child_ls     <= 1'b0;
            root_typ     <= 2'd0;
            hid_rep_tried2 <= 1'b0;
            cur_port     <= 2'd0;
            port_have_dev<= 4'd0;
            port_isolated<= 4'd0;
            port_en_seen <= 4'd0;
            port_addressed <= 4'd0;
            port_rst_pend <= 4'd0;
            stuck_mask   <= 4'd0;
            stuck_ok     <= 4'd0;
            esc_done     <= 1'b0;
        end else begin
            ctl_go     <= 1'b0;
            parse_go   <= 1'b0;
            slot_load  <= 1'b0;
            slot_clear <= 1'b0;
            rst_abort  <= 1'b0;
            if (s_gnt) frame <= frame + 11'd1;

            if (ms_tick && (ms_dly != 12'd0))
                ms_dly <= ms_dly - 12'd1;
            if (ms_tick && (pst == P_RSTDLY || pst == P_RSTSTATW ||
                            pst == P_RSTSTATP))
                rst_ms <= rst_ms + 12'd1;
            // quarantine retry timers (ms) for isolated connected ports
            if (ms_tick) begin
                if (port_isolated[0] && port_q_timer[0] != 11'h7FF)
                    port_q_timer[0] <= port_q_timer[0] + 11'd1;
                if (port_isolated[1] && port_q_timer[1] != 11'h7FF)
                    port_q_timer[1] <= port_q_timer[1] + 11'd1;
                if (port_isolated[2] && port_q_timer[2] != 11'h7FF)
                    port_q_timer[2] <= port_q_timer[2] + 11'd1;
                if (port_isolated[3] && port_q_timer[3] != 11'h7FF)
                    port_q_timer[3] <= port_q_timer[3] + 11'd1;
            end

            // Reset timeout: never abort an in-flight (or pending) SOF;
            // defer until SOF completes.  In-flight poll/control is
            // aborted immediately and the port goes to cleanup/isolation.
            if ((pst == P_RSTDLY || pst == P_RSTSTATW ||
                 pst == P_RSTSTATP) &&
                (rst_ms >= RST_TIMEOUT_MS) && !sof_busy) begin
                rst_abort <= 1'b1;
                begin enum_err <= 3'd0; launch_isolate; end
            end else begin
            case (pst)
            // ==================================================== root reset/recovery
            P_RST: begin
                run_ok     <= 1'b0;
                hub_mode   <= 1'b0;
                root_addr  <= 7'd0;
                root_type  <= 3'd0;
                port_have_dev <= 4'd0;
                // Keep quarantine for a stuck PORT_RESET port across the
                // single automatic upstream bus reset; clear all others.
                port_isolated <= port_isolated & stuck_mask;
                port_en_seen  <= 4'd0;
                port_addressed <= 4'd0;
                port_rst_pend <= 4'd0;
                stuck_ok <= 4'd0;
                if (stuck_mask == 4'd0) esc_done <= 1'b0;
                if (!stuck_mask[0]) begin
                    port_q_tries[0] <= 4'd0;
                    port_q_timer[0] <= 11'd0;
                end
                if (!stuck_mask[1]) begin
                    port_q_tries[1] <= 4'd0;
                    port_q_timer[1] <= 11'd0;
                end
                if (!stuck_mask[2]) begin
                    port_q_tries[2] <= 4'd0;
                    port_q_timer[2] <= 11'd0;
                end
                if (!stuck_mask[3]) begin
                    port_q_tries[3] <= 4'd0;
                    port_q_timer[3] <= 11'd0;
                end
                child_typ    <= 2'd0;
                pwr_idx    <= 3'd0;
                cur_port   <= 2'd0;
                rst_ms     <= 12'd0;
                clr_step   <= 3'd0;
                enum_err   <= 3'd0;
                hub_err    <= 3'd0;
                rec_armed  <= 1'b0;
                if (cyc_cnt == BUS_RESET_CYCLES - 1) begin
                    cyc_cnt <= 22'd0;
                    pst     <= P_REC;
                end else begin
                    cyc_cnt <= cyc_cnt + 22'd1;
                end
            end

            P_REC: begin
                if (bus_line_k) begin
                    cyc_cnt   <= 22'd0;
                    rec_armed <= 1'b0;
                    pst       <= P_WAITLS;
                end else if (!link_oe && !bus_line_j) begin
                    rec_armed <= 1'b0;
                    if (cyc_cnt == RESET_REC_CYCLES - 1) begin
                        cyc_cnt <= 22'd0;
                        if (esc_no_reset) pst <= P_ERR;
                        else              pst <= P_RST;
                    end else begin
                        cyc_cnt <= cyc_cnt + 22'd1;
                    end
                end else begin
                    if (bus_line_j) rec_armed <= 1'b1;
                    if (rec_armed) begin
                        if (cyc_cnt == RESET_REC_CYCLES - 1) begin
                            cyc_cnt      <= 22'd0;
                            rec_armed    <= 1'b0;
                            // start root enumeration: GET device 8
                            parse_mode_r <= 3'd0;
                            ctl_addr   <= 7'd0;
                            ctl_ls     <= 1'b0;
                            ctl_mps    <= 7'd8;
                            ctl_su     <= SU_DEV8;
                            ctl_has_out<= 1'b0;
                            ctl_ob     <= 64'd0;
                            ctl_olen   <= 4'd0;
                            ctl_go     <= 1'b1;
                            root_addr  <= 7'd0;
                            root_type  <= 3'd0;
                            enum_err   <= 3'd0;
                            hub_err    <= 3'd0;
                            pst        <= R_DEV8W;
                        end else begin
                            cyc_cnt <= cyc_cnt + 22'd1;
                        end
                    end else begin
                        cyc_cnt <= 22'd0;
                    end
                end
            end

            P_WAITLS: begin
                if (bus_line_j) begin
                    if (cyc_cnt == RESET_REC_CYCLES - 1) begin
                        cyc_cnt <= 22'd0;
                        if (esc_no_reset) pst <= P_ERR;
                        else              pst <= P_RST;
                    end else begin
                        cyc_cnt <= cyc_cnt + 22'd1;
                    end
                end else begin
                    cyc_cnt <= 22'd0;
                end
            end

            P_ERR: begin
                run_ok   <= 1'b0;
                hub_mode <= 1'b0;
                if (esc_no_reset) begin
                    // Never loop automatic upstream SE0 resets during a
                    // stuck-reset episode after the one escalation.
                    cyc_cnt <= 22'd0;
                end else if (cyc_cnt == ADDR_REC_CYCLES - 1) begin
                    cyc_cnt <= 22'd0;
                    pst     <= P_RST;
                end else begin
                    cyc_cnt <= cyc_cnt + 22'd1;
                end
            end

            P_ESCD: begin
                // Drain the single in-flight poll/control/SOF transaction
                // (arbiter grants are suppressed while pst==P_ESCD), then
                // start exactly one upstream SE0 bus reset in P_RST.
                hub_ms <= 8'd0;
                if (arb_st == A_IDLE && !s_gnt && !sie_start_r &&
                    !sie_done && !p_gnt_r && !c_gnt_r &&
                    (pol_st != POL_WAIT) && (cst == C_IDLE)) begin
                    cyc_cnt <= 22'd0;
                    pst     <= P_RST;
                end
            end

            P_PSBK: begin
                // backoff after GET_PORT_STATUS failure during the stuck
                // reset recovery; then re-read the full port status.
                if (ms_dly_done) begin
                    enum_err    <= 3'd0;
                    hub_err     <= 3'd0;
                    parse_mode_r<= 3'd3;
                    ctl_addr    <= root_addr;
                    ctl_ls      <= 1'b0;
                    ctl_mps     <= root_mps[6:0];
                    ctl_su      <= SU_GETSTAT;
                    ctl_has_out <= 1'b0;
                    ctl_olen    <= 4'd0;
                    ctl_go      <= 1'b1;
                    pst         <= P_PSW;
                end
            end

            P_R8BK: begin
                // Recovery backoff for the idempotent first root
                // GET_DESCRIPTOR(Device,8) at address 0 after auto-SE0.
                // No bus reset, no masks/guards touched; only c_ok in
                // R_DEV8W returns to the normal root enumeration.
                if (ms_dly_done) begin
                    enum_err     <= 3'd0;
                    parse_mode_r <= 3'd0;
                    ctl_addr     <= 7'd0;
                    ctl_ls       <= 1'b0;
                    ctl_mps      <= 7'd8;
                    ctl_su       <= SU_DEV8;
                    ctl_has_out  <= 1'b0;
                    ctl_olen     <= 4'd0;
                    ctl_go       <= 1'b1;
                    pst          <= R_DEV8W;
                end
            end

            // ==================================================== root enumeration
            R_DEV8W: begin
                if (c_ok && ctl_rx_off == 8'd8) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1;
                    parse_len<= ctl_rx_off;
                    pst      <= R_DEV8P;
                end else if (c_err || (c_ok && ctl_rx_off != 8'd8)) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; run_ok <= 1'b0;
                        cyc_cnt <= 22'd0;
                        if (esc_no_reset && root_addr == 7'd0) begin
                            // Same idempotent GET_DESCRIPTOR(Device,8)
                            // @addr0 after backoff; no second SE0.
                            hub_ms <= 8'd0;
                            ms_dly <= HUB_POLL_MS;
                            pst    <= P_R8BK;
                        end else begin
                            pst    <= P_ERR;
                        end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_DEV8P: if (parse_done) begin
                root_mps  <= (dev_mps_p == 8'd0) ? 8'd8 :
                             ((dev_mps_p > 8'd64) ? 8'd64 : dev_mps_p);
                ctl_addr  <= 7'd0;
                ctl_ls    <= 1'b0;
                ctl_mps   <= (dev_mps_p == 8'd0) ? 7'd8 :
                             ((dev_mps_p > 8'd64) ? 7'd64 : dev_mps_p[6:0]);
                ctl_su    <= SU_ADDR1;
                ctl_has_out <= 1'b0;
                ctl_olen  <= 4'd0;
                ctl_go    <= 1'b1;
                pst       <= R_ADDRW;
            end

            R_ADDRW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    root_addr<= 7'd1;
                    cyc_cnt  <= 22'd0;
                    pst      <= R_ADDRR;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_ADDRR: begin
                if (cyc_cnt == ADDR_REC_CYCLES - 1) begin
                    cyc_cnt    <= 22'd0;
                    parse_mode_r <= 3'd0;
                    ctl_addr   <= 7'd1;
                    ctl_ls     <= 1'b0;
                    ctl_mps    <= root_mps[6:0];
                    ctl_su     <= SU_DEV18;
                    ctl_has_out<= 1'b0;
                    ctl_olen   <= 4'd0;
                    ctl_go     <= 1'b1;
                    pst        <= R_DEV18W;
                end else begin
                    cyc_cnt <= cyc_cnt + 22'd1;
                end
            end

            R_DEV18W: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= R_DEV18P;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_DEV18P: if (parse_done) begin
                root_is_hub <= (dev_class_p == 8'd9);
                parse_mode_r   <= 3'd1;
                ctl_addr  <= 7'd1;
                ctl_ls    <= 1'b0;
                ctl_mps   <= root_mps[6:0];
                ctl_su    <= SU_CFG9;
                ctl_has_out <= 1'b0;
                ctl_olen  <= 4'd0;
                ctl_go    <= 1'b1;
                pst       <= R_CFGHW;
            end

            R_CFGHW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= R_CFGHP;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_CFGHP: if (parse_done) begin
                root_cfgval <= (cfg_value_p == 8'd0) ? 8'd1 : cfg_value_p;
                parse_mode_r <= 3'd1;
                ctl_addr  <= 7'd1;
                ctl_ls    <= 1'b0;
                ctl_mps   <= root_mps[6:0];
                ctl_su    <= SU_CFGFULL;
                ctl_has_out <= 1'b0;
                ctl_olen  <= 4'd0;
                ctl_go    <= 1'b1;
                pst       <= R_CFGFW;
            end

            R_CFGFW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= R_CFGFP;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_CFGFP: if (parse_done) begin
                if (root_is_hub || hub_iface_p)
                    root_type <= 3'd1;
                else if (kbd_found_p) begin
                    root_type    <= 3'd2;
                    root_iface   <= kbd_iface_p;
                    root_ep      <= kbd_ep_p;
                    root_kbd_mps <= kbd_mps_p;
                    root_kbd_interval <= kbd_interval_p;
                    root_typ     <= kbd_typ_p;
                end else
                    root_type <= 3'd0;
                ctl_addr  <= 7'd1;
                ctl_ls    <= 1'b0;
                ctl_mps   <= root_mps[6:0];
                ctl_su    <= SU_SETCFG_R;
                ctl_has_out <= 1'b0;
                ctl_olen  <= 4'd0;
                ctl_go    <= 1'b1;
                pst       <= R_SETCFGW;
            end

            R_SETCFGW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if (root_type == 3'd1) begin
                        parse_mode_r <= 3'd2;
                        ctl_addr <= 7'd1;
                        ctl_ls   <= 1'b0;
                        ctl_mps  <= root_mps[6:0];
                        ctl_su   <= SU_HUBDESC;
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        pst      <= R_HUBDESCW;
                    end else if (root_type == 3'd2) begin
                        if (root_typ == 2'd3) begin
                            // generic HID: verify the HID Report Descriptor
                            // after SET_CONFIGURATION before claiming a slot
                            ctl_addr <= 7'd1;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= SU_REP_R;
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            parse_mode_r <= 3'd4;
                            hid_rep_tried2 <= 1'b0;
                            pst      <= R_REPW;
                        end else begin
                            ctl_addr <= 7'd1;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= SU_PROTO_R;
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= R_KPROTOW;
                        end
                    end else begin
                        cyc_cnt  <= 22'd0;
                        pst      <= P_ERR;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_HUBDESCW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= R_HUBDESCP;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_HUBDESCP: if (parse_done) begin
                if (hub_ports_p == 8'd0) begin
                    cyc_cnt <= 22'd0; pst <= P_ERR;
                end else begin
                    hub_nports  <= (hub_ports_p > 8'd4) ? 3'd4 : hub_ports_p[2:0];
                    hub_pwrgood <= hub_pwr_p;
                    pwr_idx     <= 3'd0;
                    cur_port    <= 2'd0;
                    ctl_addr    <= 7'd1;
                    ctl_ls      <= 1'b0;
                    ctl_mps     <= root_mps[6:0];
                    // explicit port 1: pwr_idx may hold the last port from a
                    // previous enumeration, so do not use a wire derived from it
                    ctl_su      <= {16'h0000, 8'h00, 8'd1, 16'h0008, 16'h0323};
                    ctl_has_out <= 1'b0;
                    ctl_olen    <= 4'd0;
                    ctl_go      <= 1'b1;
                    pst         <= R_PWRSETW;
                end
            end

            R_PWRSETW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if ({1'b0, pwr_idx} + 4'd1 < {1'b0, hub_nports}) begin
                        pwr_idx <= pwr_idx + 3'd1;
                        ctl_addr <= 7'd1;
                        ctl_ls   <= 1'b0;
                        ctl_mps  <= root_mps[6:0];
                        // pwr_idx increments next clock; SU_SETPWR uses pwr_idx+1
                        // so issue after the increment via one extra cycle:
                        ctl_go   <= 1'b1;
                        // need setup for pwr_idx+2
                        ctl_su   <= {16'h0000, 8'h00, (pwr_idx + 8'd2),
                                     16'h0008, 16'h0323};
                    end else begin
                        ms_dly <= {3'b000, hub_pwrgood, 1'b0}; // 2*pwrgood ms
                        pst    <= R_HUBWAIT;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_HUBWAIT: begin
                if (ms_dly_done) begin
                    hub_mode <= 1'b1;
                    run_ok   <= 1'b1;
                    cur_port <= 2'd0;
                    hub_ms   <= 8'd0;
                    pst      <= P_RUN;
                end
            end

            R_KPROTOW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if (root_typ == 2'd1) begin
                        ctl_addr <= 7'd1;
                        ctl_ls   <= 1'b0;
                        ctl_mps  <= root_mps[6:0];
                        ctl_su   <= SU_LED_R;
                        ctl_has_out <= 1'b1;
                        ctl_ob   <= 64'd1;
                        ctl_olen <= 4'd1;
                        ctl_go   <= 1'b1;
                        pst      <= R_KLEDW;
                    end else begin
                        // boot mouse: no LED report
                        finish_root;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; pst <= P_ERR; cyc_cnt <= 22'd0;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            R_KLEDW: begin
                if (c_ok || c_err) begin
                    enum_err <= 3'd0;
                    finish_root;
                end
            end

            R_REPW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1;
                    parse_len <= ctl_rx_off;
                    pst      <= R_REPP;
                end else if (c_err) begin
                    enum_err <= 3'd0;
                    if (fb2_active && !hid_rep_tried2) begin
                        hid_rep_tried2 <= 1'b1;
                        root_iface    <= fb2_if;
                        root_ep       <= fb2_ep;
                        root_kbd_mps  <= fb2_mps;
                        root_kbd_interval <= fb2_iv;
                        root_typ      <= 2'd3;
                        ctl_addr <= 7'd1;
                        ctl_ls   <= 1'b0;
                        ctl_mps  <= root_mps[6:0];
                        ctl_su   <= {16'h0006, 8'h00, fb2_if, 16'h2200, 16'h0681};
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        parse_mode_r <= 3'd4;
                        pst      <= R_REPW;
                    end else begin
                        // STALL / failed report descriptor: not a gamepad
                        root_type <= 3'd0;
                        cyc_cnt  <= 22'd0;
                        pst      <= P_ERR;
                    end
                end
            end

            R_REPP: if (parse_done) begin
                enum_err <= 3'd0;
                if (rep_ok_p) begin
                    finish_root;
                end else if (fb2_active && !hid_rep_tried2) begin
                    // first generic interface was not a gamepad: try the
                    // second stored alt0 generic candidate (different wIndex/EP)
                    hid_rep_tried2 <= 1'b1;
                    root_iface    <= fb2_if;
                    root_ep       <= fb2_ep;
                    root_kbd_mps  <= fb2_mps;
                    root_kbd_interval <= fb2_iv;
                    root_typ      <= 2'd3;
                    ctl_addr <= 7'd1;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= {16'h0006, 8'h00, fb2_if, 16'h2200, 16'h0681};
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    parse_mode_r <= 3'd4;
                    pst      <= R_REPW;
                end else begin
                    root_type <= 3'd0;
                    cyc_cnt  <= 22'd0;
                    pst      <= P_ERR;
                end
            end

            // ==================================================== run (hub/kbd)
            P_RUN: begin
                if (hub_mode) begin
                    if (ms_tick) begin
                        if (hub_ms >= HUB_POLL_MS - 1) begin
                            hub_ms    <= 8'd0;
                            parse_mode_r <= 3'd3;
                            ctl_addr  <= root_addr;
                            ctl_ls    <= 1'b0;
                            ctl_mps   <= root_mps[6:0];
                            ctl_su    <= SU_GETSTAT;
                            ctl_has_out <= 1'b0;
                            ctl_olen  <= 4'd0;
                            ctl_go    <= 1'b1;
                            pst       <= P_PSW;
                        end else begin
                            hub_ms <= hub_ms + 8'd1;
                        end
                    end
                end else begin
                    if (poll_fatal) begin
                        slot_clear <= 1'b1;
                        clr_slot   <= 2'd0;
                        cyc_cnt <= 22'd0;
                        pst     <= P_ERR;
                    end
                end
            end

            P_PSW: begin
                if (c_ok && ctl_rx_off == 8'd4) begin
                    hub_err  <= 3'd0;
                    parse_go <= 1'b1;
                    parse_len<= ctl_rx_off;
                    pst      <= P_PSP;
                end else if (c_err || (c_ok && ctl_rx_off != 8'd4)) begin
                    if (hub_err == HUB_ERR_LIMIT - 1) begin
                        hub_err <= 3'd0;
                        if (esc_no_reset) begin
                            // Auto-SE0 recovery: temporary STALL/short must
                            // back off and re-poll, preserving verify/guard,
                            // instead of blocking forever in P_ERR.
                            hub_ms <= 8'd0;
                            ms_dly <= HUB_POLL_MS;
                            pst    <= P_PSBK;
                        end else begin
                            run_ok  <= 1'b0;
                            cyc_cnt <= 22'd0;
                            pst     <= P_ERR;
                        end
                    end else begin
                        hub_err <= hub_err + 3'd1;
                        ctl_go  <= 1'b1;   // retry same GET_PORT_STATUS
                    end
                end
            end

            P_PSP: if (parse_done) begin
                port_en_seen[cur_port] <= p_en;
                port_rst_pend[cur_port] <= p_rst;
                if (stuck_mask[cur_port]) begin
                    // Stuck-PORT_RESET quarantine survives the upstream bus
                    // reset.  It is never reopened by a start-up C_CONNECTION:
                    // only a full status with POWER=1 and CONNECTION=0 clears
                    // it.  Isolation is confirmed only by a fresh full status
                    // POWER=1 RESET=0 ENABLE=0; CLEAR_ENABLE is re-checked.
                    if (p_pwr && !p_conn) begin
                        stuck_mask[cur_port] <= 1'b0;
                        stuck_ok[cur_port]   <= 1'b0;
                        if ((stuck_mask & ~onehot_cur) == 4'd0)
                            esc_done <= 1'b0;
                        port_isolated[cur_port] <= 1'b0;
                        port_have_dev[cur_port] <= 1'b0;
                        port_addressed[cur_port] <= 1'b0;
                        port_en_seen[cur_port] <= 1'b0;
                        port_rst_pend[cur_port] <= 1'b0;
                        port_q_tries[cur_port] <= 4'd0;
                        port_q_timer[cur_port] <= 11'd0;
                        if (slot_valid[cur_port]) begin
                            slot_clear <= 1'b1;
                            clr_slot   <= cur_port;
                        end
                        if (chg_any) begin
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= {16'h0000, 8'h00, port_num,
                                         {11'd0, (c_rst ? 5'd20 :
                                                  (c_en ? 5'd17 : 5'd16))},
                                         16'h0123};
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else begin
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end else if (p_conn) begin
                        if (p_en) begin
                            stuck_ok[cur_port] <= 1'b0;
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= SU_CLREN;
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else if (p_pwr && !p_rst) begin
                            // verified isolated: PWR=1 RESET=0 ENABLE=0
                            stuck_ok[cur_port] <= 1'b1;
                            if (chg_any) begin
                                ctl_addr <= root_addr;
                                ctl_ls   <= 1'b0;
                                ctl_mps  <= root_mps[6:0];
                                ctl_su   <= {16'h0000, 8'h00, port_num,
                                             {11'd0, (c_rst ? 5'd20 :
                                                      (c_en ? 5'd17 : 5'd16))},
                                             16'h0123};
                                ctl_has_out <= 1'b0;
                                ctl_olen <= 4'd0;
                                ctl_go   <= 1'b1;
                                pst      <= P_HCLRW;
                            end else begin
                                cur_port <= cur_port_nxt2;
                                hub_ms   <= 8'd0;
                                pst      <= P_RUN;
                            end
                        end else if (chg_any) begin
                            stuck_ok[cur_port] <= 1'b0;
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= {16'h0000, 8'h00, port_num,
                                         {11'd0, (c_rst ? 5'd20 :
                                                  (c_en ? 5'd17 : 5'd16))},
                                         16'h0123};
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else begin
                            stuck_ok[cur_port] <= 1'b0;
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end else begin
                        // no POWER=1 confirmation: fail closed
                        stuck_ok[cur_port] <= 1'b0;
                        cur_port <= cur_port_nxt2;
                        hub_ms   <= 8'd0;
                        pst      <= P_RUN;
                    end
                end else if (p_conn) begin
                    if (c_conn && !(port_isolated[cur_port] && p_rst)) begin
                        // new connection event on this port: leave quarantine
                        // and (re)start its own slot's enumeration; wait while
                        // another isolated port is still enabled at address 0
                        // or the stuck-reset verify gate is closed
                        if (!enum_block) begin
                            if (slot_valid[cur_port]) begin
                                slot_clear <= 1'b1;
                                clr_slot   <= cur_port;
                            end
                            port_have_dev[cur_port] <= 1'b0;
                            port_isolated[cur_port] <= 1'b0;
                            port_addressed[cur_port] <= 1'b0;
                            port_q_tries[cur_port] <= 4'd0;
                            port_q_timer[cur_port] <= 11'd0;
                            ms_dly   <= DEBOUNCE_MS;
                            hub_ms   <= 8'd0;
                            enum_err <= 3'd0;
                            pst      <= P_DEBOUNCE;
                        end else begin
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end else if (port_isolated[cur_port]) begin
                        // quarantined until disconnect or new C_CONNECTION.
                        // A fresh full status still showing RESET after the
                        // quarantine hold escalates BEFORE p_en/change cleanup:
                        // sticky PORT_ENABLE/change bits must not block SE0.
                        if (p_rst && !port_addressed[cur_port] &&
                            (port_q_timer[cur_port] >= QUARANTINE_RETRY_MS)) begin
                            // One upstream bus reset per episode (never
                            // re-issue PORT_RESET while p_rst is stuck).
                            stuck_mask[cur_port] <= 1'b1;
                            stuck_ok[cur_port]   <= 1'b0;
                            if (!esc_done) begin
                                esc_done <= 1'b1;
                                hub_ms   <= 8'd0;
                                pst      <= P_ESCD;
                            end else begin
                                cur_port <= cur_port_nxt2;
                                hub_ms   <= 8'd0;
                                pst      <= P_RUN;
                            end
                        end else if (p_en) begin
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= SU_CLREN;
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else if (chg_any) begin
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= {16'h0000, 8'h00, port_num,
                                         {11'd0, (c_rst ? 5'd20 :
                                                  (c_en ? 5'd17 : 5'd16))},
                                         16'h0123};
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else if (!slot_valid[cur_port] &&
                                     (ghost0_busy == 4'd0) &&
                                     !global_verify &&
                                     (port_q_tries[cur_port] < QUARANTINE_TRIES) &&
                                     !p_rst &&
                                     (port_q_timer[cur_port] >= QUARANTINE_RETRY_MS)) begin
                            port_q_tries[cur_port] <= port_q_tries[cur_port] + 4'd1;
                            port_q_timer[cur_port] <= 11'd0;
                            if (slot_valid[cur_port]) begin
                                slot_clear <= 1'b1;
                                clr_slot   <= cur_port;
                            end
                            port_addressed[cur_port] <= 1'b0;
                            port_have_dev[cur_port] <= 1'b0;
                            // keep port_isolated=1 while retrying; clear only
                            // on C_LEDW success / CONNECTION=0 / new C_CONNECTION
                            ms_dly   <= DEBOUNCE_MS;
                            hub_ms   <= 8'd0;
                            enum_err <= 3'd0;
                            pst      <= P_DEBOUNCE;
                        end else begin
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end else if (!port_have_dev[cur_port]) begin
                        if (!enum_block) begin
                            // start bring-up on this port: debounce
                            port_addressed[cur_port] <= 1'b0;
                            ms_dly  <= DEBOUNCE_MS;
                            hub_ms  <= 8'd0;
                            enum_err<= 3'd0;
                            pst     <= P_DEBOUNCE;
                        end else begin
                            // another isolated port is still enabled at
                            // address 0 or verify gate is closed: wait
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end else begin
                        // Recover an enumerated port after a lost enable or
                        // after the poll engine retired its slot on errors.
                        if (!p_en || !slot_valid[cur_port]) begin
                            if (slot_valid[cur_port]) begin
                                slot_clear <= 1'b1;
                                clr_slot   <= cur_port;
                            end
                            port_have_dev[cur_port] <= 1'b0;
                            port_addressed[cur_port] <= 1'b0;
                            hub_ms   <= 8'd0;
                            if (!enum_block) begin
                                ms_dly   <= DEBOUNCE_MS;
                                enum_err <= 3'd0;
                                pst      <= P_DEBOUNCE;
                            end else begin
                                cur_port <= cur_port_nxt2;
                                pst      <= P_RUN;
                            end
                        end else if (chg_any) begin
                            ctl_addr <= root_addr;
                            ctl_ls   <= 1'b0;
                            ctl_mps  <= root_mps[6:0];
                            ctl_su   <= {16'h0000, 8'h00, port_num,
                                         {11'd0, (c_rst ? 5'd20 :
                                                  (c_en ? 5'd17 : 5'd16))},
                                         16'h0123};
                            ctl_has_out <= 1'b0;
                            ctl_olen <= 4'd0;
                            ctl_go   <= 1'b1;
                            pst      <= P_HCLRW;
                        end else begin
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end
                    end
                end else begin
                    // no connection on this port: device gone, leave quarantine
                    port_isolated[cur_port] <= 1'b0;
                    port_addressed[cur_port] <= 1'b0;
                    port_rst_pend[cur_port] <= 1'b0;
                    port_q_tries[cur_port] <= 4'd0;
                    port_q_timer[cur_port] <= 11'd0;
                    if (port_have_dev[cur_port]) port_have_dev[cur_port] <= 1'b0;
                    if (slot_valid[cur_port]) begin
                        slot_clear <= 1'b1;
                        clr_slot   <= cur_port;
                    end
                    if (chg_any) begin
                        ctl_addr <= root_addr;
                        ctl_ls   <= 1'b0;
                        ctl_mps  <= root_mps[6:0];
                        ctl_su   <= {16'h0000, 8'h00, port_num,
                                     {11'd0, (c_rst ? 5'd20 :
                                              (c_en ? 5'd17 : 5'd16))},
                                     16'h0123};
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        pst      <= P_HCLRW;
                    end else begin
                        cur_port <= cur_port_nxt2;
                        hub_ms   <= 8'd0;
                        pst      <= P_RUN;
                    end
                end
            end

            P_DEBOUNCE: begin
                if (ms_dly_done) begin
                    parse_mode_r <= 3'd3;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_GETSTAT;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_CHKCONNW;
                end
            end

            P_CHKCONNW: begin
                if (c_ok && ctl_rx_off == 8'd4) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= P_CHKCONNP;
                end else if (c_err || (c_ok && ctl_rx_off != 8'd4)) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0; hub_ms <= 8'd0; pst <= P_RUN;
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_CHKCONNP: if (parse_done) begin
                port_en_seen[cur_port] <= p_en;
                port_rst_pend[cur_port] <= p_rst;
                if (p_conn && !global_verify && !stuck_mask[cur_port]) begin
                    enum_err <= 3'd0;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_CLR16;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_CLR16W;
                end else if (!p_conn) begin
                    // disconnected during debounce
                    hub_ms <= 8'd0;
                    pst    <= P_RUN;
                end else begin
                    // fail closed: verify gate closed
                    hub_ms <= 8'd0;
                    pst    <= P_RUN;
                end
            end

            P_CLR16W: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    // The hub may start reset even if the status stage fails.
                    port_rst_pend[cur_port] <= 1'b1;
                    ctl_su   <= SU_SETRST;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_SETRSTW;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end // isolate port
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_SETRSTW: begin
                if (c_ok) begin
                    enum_err  <= 3'd0;
                    rst_ms    <= 12'd0;
                    ms_dly    <= 12'd1;
                    pst       <= P_RSTDLY;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_RSTDLY: begin
                if (ms_dly_done) begin
                    // timeout is handled globally above (deferred while SOF)
                    parse_mode_r <= 3'd3;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_GETSTAT;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_RSTSTATW;
                end
            end

            P_RSTSTATW: begin
                if (c_ok && ctl_rx_off == 8'd4) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= P_RSTSTATP;
                end else if (c_err || (c_ok && ctl_rx_off != 8'd4)) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_RSTSTATP: if (parse_done) begin
                port_en_seen[cur_port] <= p_en;
                port_rst_pend[cur_port] <= p_rst;
                if (!p_conn) begin
                    // device disappeared during reset: cleanup/isolate port
                    begin enum_err <= 3'd0; launch_isolate; end
                end else if (!p_rst && p_en) begin
                    // LOW_SPEED is latched only once ENABLE is confirmed
                    child_ls <= p_ls;
                    enum_err <= 3'd0;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_CLR20;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_CLR20W;
                end else begin
                    // timeout is handled globally above (deferred while SOF)
                    ms_dly <= 12'd1;
                    pst    <= P_RSTDLY;
                end
            end

            P_CLR20W: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_CLR17;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_CLR17W;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_CLR17W: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    ctl_addr <= root_addr;
                    ctl_ls   <= 1'b0;
                    ctl_mps  <= root_mps[6:0];
                    ctl_su   <= SU_CLR16;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= P_CLR16BW;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_CLR16BW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    cyc_cnt  <= 22'd0;
                    pst      <= P_TRSTRCY;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            P_TRSTRCY: begin
                if (cyc_cnt == RESET_REC_CYCLES - 1) begin
                    cyc_cnt <= 22'd0;
                    if (global_verify || stuck_mask[cur_port]) begin
                        // fail closed: never start downstream address 0
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                    // child enumeration starts at address 0
                    enum_err <= 3'd0;
                    child_mps <= 8'd8;
                    parse_mode_r <= 3'd0;
                    ctl_addr <= 7'd0;
                    ctl_ls   <= child_ls;
                    ctl_mps  <= 7'd8;
                    ctl_su   <= SU_DEV8;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= C_DEV8W;
                    end
                end else begin
                    cyc_cnt <= cyc_cnt + 22'd1;
                end
            end

            // ==================================================== child enumeration
            C_DEV8W: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= C_DEV8P;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end // isolate
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_DEV8P: if (parse_done) begin
                child_mps <= (dev_mps_p == 8'd0) ? 8'd8 :
                             ((dev_mps_p > 8'd64) ? 8'd64 : dev_mps_p);
                enum_err <= 3'd0;
                ctl_addr <= 7'd0;
                ctl_ls   <= child_ls;
                ctl_mps  <= (dev_mps_p == 8'd0) ? 7'd8 :
                            ((dev_mps_p > 8'd64) ? 7'd64 : dev_mps_p[6:0]);
                ctl_su   <= SU_ADDR_C;
                ctl_has_out <= 1'b0;
                ctl_olen <= 4'd0;
                ctl_go   <= 1'b1;
                pst      <= C_ADDRW;
            end

            C_ADDRW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    cyc_cnt  <= 22'd0;
                    pst      <= C_ADDRR;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_ADDRR: begin
                if (cyc_cnt == ADDR_REC_CYCLES - 1) begin
                    cyc_cnt <= 22'd0;
                    parse_mode_r <= 3'd0;
                    ctl_addr <= child_addr;
                    ctl_ls   <= child_ls;
                    ctl_mps  <= child_mps[6:0];
                    ctl_su   <= SU_DEV18;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= C_DEV18W;
                end else begin
                    cyc_cnt <= cyc_cnt + 22'd1;
                end
            end

            C_DEV18W: begin
                if (c_ok) begin
                    port_addressed[cur_port] <= 1'b1;
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= C_DEV18P;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_DEV18P: if (parse_done) begin
                parse_mode_r <= 3'd1;
                ctl_addr <= child_addr;
                ctl_ls   <= child_ls;
                ctl_mps  <= child_mps[6:0];
                ctl_su   <= SU_CFG9;
                ctl_has_out <= 1'b0;
                ctl_olen <= 4'd0;
                ctl_go   <= 1'b1;
                pst      <= C_CFGHW;
            end

            C_CFGHW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= C_CFGHP;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_CFGHP: if (parse_done) begin
                child_cfgval <= (cfg_value_p == 8'd0) ? 8'd1 : cfg_value_p;
                parse_mode_r <= 3'd1;
                ctl_addr <= child_addr;
                ctl_ls   <= child_ls;
                ctl_mps  <= child_mps[6:0];
                ctl_su   <= SU_CFGFULL;
                ctl_has_out <= 1'b0;
                ctl_olen <= 4'd0;
                ctl_go   <= 1'b1;
                pst      <= C_CFGFW;
            end

            C_CFGFW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1; parse_len <= ctl_rx_off;
                    pst      <= C_CFGFP;
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_CFGFP: if (parse_done) begin
                if (kbd_found_p && !same_type_busy) begin
                    child_typ     <= kbd_typ_p;
                    child_iface   <= kbd_iface_p;
                    child_ep      <= kbd_ep_p;
                    child_kbd_mps <= (kbd_mps_p == 7'd0) ? 7'd8 : kbd_mps_p;
                    child_kbd_interval <= kbd_interval_p;
                    enum_err <= 3'd0;
                    ctl_addr <= child_addr;
                    ctl_ls   <= child_ls;
                    ctl_mps  <= child_mps[6:0];
                    ctl_su   <= SU_SETCFG_C;
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    pst      <= C_SETCFGW;
                end else begin
                    // unsupported HID or this type is already active:
                    // isolate the port
                    begin enum_err <= 3'd0; launch_isolate; end
                end
            end

            C_SETCFGW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if (child_typ == 2'd3) begin
                        // generic HID gamepad: verify the HID Report
                        // Descriptor (no SET_PROTOCOL / LED)
                        ctl_addr <= child_addr;
                        ctl_ls   <= child_ls;
                        ctl_mps  <= child_mps[6:0];
                        ctl_su   <= SU_REP_C;
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        parse_mode_r <= 3'd4;
                        hid_rep_tried2 <= 1'b0;
                        pst      <= C_REPW;
                    end else begin
                        ctl_addr <= child_addr;
                        ctl_ls   <= child_ls;
                        ctl_mps  <= child_mps[6:0];
                        ctl_su   <= SU_PROTO_C;
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        pst      <= C_PROTOW;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_PROTOW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if (child_typ == 2'd1) begin
                        ctl_addr <= child_addr;
                        ctl_ls   <= child_ls;
                        ctl_mps  <= child_mps[6:0];
                        ctl_su   <= SU_LED_C;
                        ctl_has_out <= 1'b1;
                        ctl_ob   <= 64'd1;
                        ctl_olen <= 4'd1;
                        ctl_go   <= 1'b1;
                        pst      <= C_LEDW;
                    end else begin
                        // boot mouse: no LED report
                        finish_child;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        begin enum_err <= 3'd0; launch_isolate; end
                    end else begin
                        enum_err <= enum_err + 3'd1; ctl_go <= 1'b1;
                    end
                end
            end

            C_LEDW: begin
                if (c_ok || c_err) begin
                    enum_err <= 3'd0;
                    finish_child;
                end
            end

            C_REPW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    parse_go <= 1'b1;
                    parse_len <= ctl_rx_off;
                    pst      <= C_REPP;
                end else if (c_err) begin
                    if (fb2_active && !hid_rep_tried2) begin
                        enum_err <= 3'd0;
                        hid_rep_tried2 <= 1'b1;
                        child_iface   <= fb2_if;
                        child_ep      <= fb2_ep;
                        child_kbd_mps <= fb2_mps;
                        child_kbd_interval <= fb2_iv;
                        ctl_addr <= child_addr;
                        ctl_ls   <= child_ls;
                        ctl_mps  <= child_mps[6:0];
                        ctl_su   <= {16'h0006, 8'h00, fb2_if, 16'h2200, 16'h0681};
                        ctl_has_out <= 1'b0;
                        ctl_olen <= 4'd0;
                        ctl_go   <= 1'b1;
                        parse_mode_r <= 3'd4;
                        pst      <= C_REPW;
                    end else begin
                        // STALL / failed report descriptor: isolate, no slot
                        begin enum_err <= 3'd0; launch_isolate; end
                    end
                end
            end

            C_REPP: if (parse_done) begin
                if (rep_ok_p) begin
                    enum_err <= 3'd0;
                    finish_child;
                end else if (fb2_active && !hid_rep_tried2) begin
                    // first generic interface was not a gamepad: try the
                    // second stored alt0 generic candidate (different wIndex/EP)
                    enum_err <= 3'd0;
                    hid_rep_tried2 <= 1'b1;
                    child_iface   <= fb2_if;
                    child_ep      <= fb2_ep;
                    child_kbd_mps <= fb2_mps;
                    child_kbd_interval <= fb2_iv;
                    ctl_addr <= child_addr;
                    ctl_ls   <= child_ls;
                    ctl_mps  <= child_mps[6:0];
                    ctl_su   <= {16'h0006, 8'h00, fb2_if, 16'h2200, 16'h0681};
                    ctl_has_out <= 1'b0;
                    ctl_olen <= 4'd0;
                    ctl_go   <= 1'b1;
                    parse_mode_r <= 3'd4;
                    pst      <= C_REPW;
                end else begin
                    // short or non-gamepad usage: isolate, no slot
                    begin enum_err <= 3'd0; launch_isolate; end
                end
            end

            // ==================================================== idle port clear / isolate
            P_HCLRW: begin
                if (c_ok || c_err) begin
                    enum_err <= 3'd0;
                    cur_port <= cur_port_nxt2;
                    hub_ms   <= 8'd0;
                    pst      <= P_RUN;
                end
            end

            P_ISOW: begin
                // launch one cleanup CLEAR_FEATURE for clr_step
                ctl_addr <= root_addr;
                ctl_ls   <= 1'b0;
                ctl_mps  <= root_mps[6:0];
                ctl_su   <= {16'h0000, 8'h00, port_num, 11'd0, clr_feat_step,
                             16'h0123};
                ctl_has_out <= 1'b0;
                ctl_olen <= 4'd0;
                ctl_go   <= 1'b1;
                pst      <= P_ISOWW;
            end

            P_ISOWW: begin
                if (c_ok) begin
                    enum_err <= 3'd0;
                    if (clr_step == 3'd3) begin
                        clr_step <= 3'd0;
                        port_have_dev[cur_port] <= 1'b0;
                        port_isolated[cur_port] <= 1'b1;
                        port_q_timer[cur_port] <= 11'd0;
                        cur_port <= cur_port_nxt2;
                        hub_ms   <= 8'd0;
                        pst      <= P_RUN;
                    end else begin
                        clr_step <= clr_step + 3'd1;
                        pst      <= P_ISOW;
                    end
                end else if (c_err) begin
                    if (enum_err == ENUM_ERR_LIMIT - 1) begin
                        enum_err <= 3'd0;
                        if (clr_step == 3'd3) begin
                            clr_step <= 3'd0;
                            port_have_dev[cur_port] <= 1'b0;
                            port_isolated[cur_port] <= 1'b1;
                            port_q_timer[cur_port] <= 11'd0;
                            cur_port <= cur_port_nxt2;
                            hub_ms   <= 8'd0;
                            pst      <= P_RUN;
                        end else begin
                            clr_step <= clr_step + 3'd1;
                            pst      <= P_ISOW;
                        end
                    end else begin
                        enum_err <= enum_err + 3'd1;
                        ctl_go   <= 1'b1;   // retry same clear feature
                    end
                end
            end

            default: begin
                cyc_cnt <= 22'd0;
                pst     <= P_RST;
            end
            endcase
            end
        end
    end

    // ------------------------------------------------------------ outputs / telemetry
    assign conerr         = (pst == P_WAITLS) || (pst == P_ERR);
    assign ok             = run_ok;
    assign dbg_hid_report = hid_rep_q;
    assign dbg_ctl        = cst;
    assign dbg_sie        = sie_st;
    assign dbg_link       = link_st;

    reg [5:0] stage_c;
    always @(*) begin
        case (pst)
            P_RST:                          stage_c = 6'd0;
            P_REC:                          stage_c = 6'd1;
            P_WAITLS:                       stage_c = 6'd2;
            R_DEV8W, R_DEV8P,
            R_ADDRW, R_ADDRR:               stage_c = 6'd3;
            P_R8BK:                         stage_c = 6'd3;
            R_DEV18W, R_DEV18P,
            R_CFGHW, R_CFGHP,
            R_CFGFW, R_CFGFP,
            R_SETCFGW, R_REPW, R_REPP:      stage_c = 6'd4;
            R_HUBDESCW, R_HUBDESCP:         stage_c = 6'd5;
            R_PWRSETW, R_HUBWAIT:           stage_c = 6'd6;
            R_KPROTOW, R_KLEDW:             stage_c = 6'd7;
            P_RUN:                          stage_c = 6'd8;
            P_PSW, P_PSP, P_HCLRW:          stage_c = 6'd9;
            P_DEBOUNCE, P_CHKCONNW,
            P_CHKCONNP:                     stage_c = 6'd10;
            P_CLR16W, P_SETRSTW, P_RSTDLY,
            P_RSTSTATW, P_RSTSTATP,
            P_CLR20W, P_CLR17W, P_CLR16BW:  stage_c = 6'd11;
            P_TRSTRCY:                      stage_c = 6'd12;
            C_DEV8W, C_DEV8P,
            C_ADDRW, C_ADDRR,
            C_DEV18W, C_DEV18P:             stage_c = 6'd13;
            C_CFGHW, C_CFGHP,
            C_CFGFW, C_CFGFP,
            C_SETCFGW, C_REPW, C_REPP:      stage_c = 6'd14;
            C_PROTOW, C_LEDW:               stage_c = 6'd15;
            P_ISOW, P_ISOWW:                stage_c = 6'd16;
            P_ERR:                          stage_c = 6'd17;
            P_ESCD:                         stage_c = 6'd18;
            P_PSBK:                         stage_c = 6'd9;
            default:                        stage_c = 6'd0;
        endcase
    end
    assign dbg_stage = stage_c;

    always @(*) begin
        case (pst)
            P_RST, P_REC, P_WAITLS:         dbg = 4'd1;
            R_DEV8W, R_DEV8P, R_ADDRW,
            R_ADDRR, R_DEV18W, R_DEV18P,
            P_R8BK:                         dbg = 4'd2;
            R_CFGHW, R_CFGHP, R_CFGFW,
            R_CFGFP, R_SETCFGW, R_REPW,
            R_REPP:                         dbg = 4'd3;
            R_HUBDESCW, R_HUBDESCP:         dbg = 4'd4;
            R_PWRSETW, R_HUBWAIT:           dbg = 4'd5;
            P_RUN:                          dbg = 4'd6;
            P_PSW, P_PSP, P_DEBOUNCE,
            P_CHKCONNW, P_CHKCONNP,
            P_CLR16W, P_SETRSTW, P_RSTDLY,
            P_RSTSTATW, P_RSTSTATP,
            P_CLR20W, P_CLR17W, P_CLR16BW,
            P_HCLRW, P_ISOW, P_ISOWW,
            P_PSBK:                         dbg = 4'd7;
            P_TRSTRCY, C_DEV8W, C_DEV8P,
            C_ADDRW, C_ADDRR, C_DEV18W,
            C_DEV18P:                       dbg = 4'd8;
            C_CFGHW, C_CFGHP, C_CFGFW,
            C_CFGFP, C_SETCFGW, C_REPW,
            C_REPP:                         dbg = 4'd9;
            C_PROTOW, C_LEDW:               dbg = 4'd10;
            R_KPROTOW, R_KLEDW:             dbg = 4'd12;
            P_ERR:                          dbg = 4'd15;
            P_ESCD:                         dbg = 4'd14;
            default:                        dbg = 4'd1;
        endcase
    end

endmodule

`default_nettype wire



