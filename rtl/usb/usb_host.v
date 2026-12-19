`default_nettype none
//============================================================================
// usb_host.v -- minimal USB 1.1 host for a boot-protocol keyboard on the
//               Tang Primer 20K dock ULPI PHY (USB3317).
//
// No descriptor parsing: the HID boot spec guarantees a keyboard at
// interface 0 / EP1 IN, which is what every boot-capable keyboard exposes.
//
//   PHY   : FuncControl <- 0x45 (SuspendM, TermSelect, Xcvr=FS)
//           OTGControl  <- 0x06 (Dp/Dm pull-downs -> host mode)
//           FuncControl <- 0x49 non-driving, then the RxCmd linestate picks
//           the speed.  Before enumeration a real bus reset is driven as
//           FuncControl <- 0x40 for 50 ms (HS row of Table 5-1: 45 ohm on
//           DP and DM = SE0), then 2 ms of recovery:
//             RxCmd[1:0]=01 -> full speed, =10 -> low speed
//           low speed -> FuncControl <- 0x47 (Xcvr=11): the USB3300 then
//             prepends the FS preamble by itself, so usb_sie runs with ls=0
//             (no PRE token from the link, no double preamble).
//   ENUM  : SET_ADDRESS(1) -> SET_CONFIGURATION(1) -> SET_PROTOCOL(boot,0)
//           -> SET_REPORT(NumLock on).  The NumLock LED is the checkpoint.
//   RUN   : SOF every 1 ms, EP1 IN poll every 10 ms, report -> hid_kbd.
//
// The whole host runs in the 60 MHz ulpi_clk domain.  The 40-bit key mask
// crosses to the 25.2 MHz video domain through cdc_mask.v; this module only
// exposes mask + toggle + (already synchronised) ack.
//
// dbg[3:0] mirrors the sequencer for the LED blink code:
//   1 phy init, 3 speed detect, 4 SET_ADDRESS, 5 SET_CONFIG,
//   6 SET_PROTOCOL, 7 SET_REPORT, 8 RUN, 15 error.
//============================================================================

module usb_host #(
    parameter integer INIT_SETTLE_CYCLES = 12000000   // 200 ms at 60 MHz
) (
    input  wire        ulpi_clk,
    input  wire        phy_rst_n,      // asynchronous, generated in 27 MHz domain

    inout  wire [7:0]  ulpi_data,
    input  wire        ulpi_dir,
    input  wire        ulpi_nxt,
    output wire        ulpi_stp,

    output reg  [39:0] hid_mask,
    output reg         hid_mask_v,
    input  wire        hid_mask_ack,

    output reg  [3:0]  dbg,
    output wire        ok,

    // bring-up telemetry (see usb_log.v): PHY product ID and live state
    output wire [7:0]  phy_pid_l,
    output wire [7:0]  phy_pid_h,
    output wire [5:0]  phy_pst,
    output wire [1:0]  phy_ls,
    output wire [1:0]  phy_vbus,      // last RxCmd VBUS[1:0]
    output wire [39:0] key_mask_o,
    output wire [7:0]  phy_rxcmd,      // last RxCmd byte
    output wire [7:0]  phy_bus,        // live ULPI data bus
    output wire        phy_nxt,        // live ULPI NXT
    output wire [7:0]  phy_rxcnt,      // RxCmd byte counter (mod 256)
    output wire [3:0]  dbg_ctl,        // control engine state (4 bits: C_FIN=10)
    output wire [2:0]  dbg_sie,        // SIE state
    output wire [2:0]  dbg_link,       // ULPI link state
    output wire [1:0]  dbg_g,          // ULPI register helper state
    output wire        dbg_rp,         // ULPI reg request pending
    output wire [7:0]  phy_probe,      // blind ULPI read of register 0x00
    output wire [1:0]  phy_probe_ok,   // {command accepted, data phase seen}
    output wire [7:0]  phy_loop,       // pad readback while we drive 0xA5

    // register-window truth: what the PHY actually gave back
    output reg  [7:0]  reg_fc_rb,      // FuncControl readback at bring-up (0x04)
    output reg  [7:0]  fc_last,        // FuncControl readback at the last reset try
    output reg  [7:0]  reg_otg_rb,     // OTGControl readback   (0x08)
    output reg  [3:0]  reg_err_cnt,    // register accesses that ended in an error
    output reg  [7:0]  reg_ok_cnt,     // register accesses that completed cleanly
    output reg  [7:0]  scratch_rb,     // scratch reg 0x16 round-trip (write 0x5A)
    output reg  [1:0]  last_sres,      // SIE result of the last transaction
    output reg  [7:0]  last_rpid,      // PID byte of the last packet the PHY gave
    output reg  [3:0]  last_rlen,      // payload length of that packet
    output reg  [7:0]  abort_cnt,      // transaction aborts (PHY stole the bus)
    output wire [3:0]  ev_ra,          // RxActive events during the last control xfer
    output wire [3:0]  ev_re,          // RxError events during the last control xfer
    output reg  [3:0]  ev_tx,          // Packets accepted by PHY during control xfer
    output reg  [3:0]  ev_eop          // Post-TX SE0-to-idle reports during control xfer
);

    // ------------------------------------------------------------ reset
    reg [1:0] rs;
    always @(posedge ulpi_clk or negedge phy_rst_n) begin
        if (!phy_rst_n) rs <= 2'b00;
        else            rs <= {rs[0], 1'b1};
    end
    wire rst = ~rs[1];

    // ------------------------------------------------------------ ULPI link
    wire [7:0] data_o;
    wire       data_oe;
    reg        reg_req, reg_we;
    reg  [5:0] reg_addr;
    reg  [7:0] reg_wdata;
    wire [7:0] reg_rdata;
    wire       reg_done;
    wire       reg_error;

    wire [7:0] tx_data;
    wire       tx_valid, tx_last, tx_ack, tx_done, tx_abort;
    wire       tx_eop;
    wire [7:0] rxcmd, rx_data;
    wire       rxcmd_valid, rx_valid, rx_end, rx_err, rx_active;
    wire [2:0] link_st, sie_st;   // debug: FSM states for the UART log
    wire       link_pend;         // debug: link has a register access pending

    assign ulpi_data = pr_oe ? pr_o : (data_oe ? data_o : 8'bzzzzzzzz);

    ulpi_link u_link (
        .clk        (ulpi_clk),
        .rst        (rst),
        .dir_i      (ulpi_dir),
        .nxt_i      (ulpi_nxt),
        .data_i     (ulpi_data),
        .data_o     (data_o),
        .data_oe    (data_oe),
        .stp_o      (ulpi_stp),
        .reg_req    (reg_req),
        .reg_we     (reg_we),
        .reg_addr   (reg_addr),
        .reg_wdata  (reg_wdata),
        .reg_done   (reg_done),
        .reg_rdata  (reg_rdata),
        .reg_error  (reg_error),
        .tx_valid   (tx_valid),
        .tx_data    (tx_data),
        .tx_last    (tx_last),
        .tx_ack     (tx_ack),
        .tx_done    (tx_done),
        .tx_abort   (tx_abort),
        .tx_eop     (tx_eop),
        .rxcmd      (rxcmd),
        .rxcmd_valid(rxcmd_valid),
        .rx_active  (rx_active),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_end     (rx_end),
        .rx_err     (rx_err),
        .busy       (),
        .st_dbg     (link_st),
        .pend_dbg   (link_pend)
    );

    // ------------------------------------------------------------ SIE
    // Two engines (control / run) share the SIE.  Ownership is decided one
    // cycle before the start pulse, so the muxed command is stable when the
    // SIE samples it.  Only one engine can be active at a time: the run FSM
    // leaves IDLE only after the sequencer reached P_RUN.
    reg        own_c;                  // 1 = control engine owns the SIE

    reg        su_start;
    reg  [1:0] su_kind;
    reg  [3:0] su_ep;
    reg        su_data1;
    reg  [63:0] su_buf;
    reg  [3:0] su_len;

    reg        ru_start;
    reg  [1:0] ru_kind;
    reg  [3:0] ru_ep;
    reg        ru_data1;
    reg  [63:0] ru_buf;
    reg  [3:0] ru_len;

    wire        sie_start = su_start | ru_start;
    wire [1:0]  sie_kind  = own_c ? su_kind  : ru_kind;
    wire [3:0]  sie_ep    = own_c ? su_ep    : ru_ep;
    wire        sie_data1 = own_c ? su_data1 : ru_data1;
    wire [63:0] sie_out_buf = own_c ? su_buf : ru_buf;
    wire [3:0]  sie_out_len = own_c ? su_len : ru_len;

    reg  [6:0]  dev_addr;
    reg  [10:0] frame;

    wire        sie_done;
    wire [1:0]  sie_result;
    wire [7:0]  sie_rx_pid;
    wire [3:0]  sie_rx_len;
    wire [63:0] sie_in_buf;

    usb_sie u_sie (
        .clk        (ulpi_clk),
        .rst        (rst),
        .start      (sie_start),
        .kind       (sie_kind),
        .dev_addr   (dev_addr),
        .ep         (sie_ep),
        .data1      (sie_data1),
        .frame      (frame),
        .ls         (1'b0),            // no PRE: a direct-port LS device does not use one
        .out_buf    (sie_out_buf),
        .out_len    (sie_out_len),
        .busy       (),
        .done       (sie_done),
        .result     (sie_result),
        .rx_pid     (sie_rx_pid),
        .rx_len     (sie_rx_len),
        .in_buf     (sie_in_buf),
        .tx_data    (tx_data),
        .tx_valid   (tx_valid),
        .tx_last    (tx_last),
        .tx_ack     (tx_ack),
        .tx_done    (tx_done),
        .tx_abort   (tx_abort),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_end     (rx_end),
        .rx_err     (rx_err),
        .st_dbg     (sie_st)
    );

    // ------------------------------------------------------------ ULPI register helper
    localparam [1:0] G_IDLE = 2'd0, G_SET = 2'd1, G_PULSE = 2'd2, G_WAIT = 2'd3;

    reg [1:0] g_fsm;
    reg       r_go, r_done, r_err;
    reg       r_we;
    reg [5:0] r_addr;
    reg [7:0] r_wd;
    reg [15:0] gw_to;                  // G_WAIT watchdog: never hang the sequencer
                                       // 32767 clk = 546 us, i.e. twice the
                                       // 273 us DIR-hold abort in ulpi_link, so
                                       // the link always reports reg_error
                                       // first instead of the host timing out
                                       // on a stale reg_rdata.

    always @(posedge ulpi_clk) begin
        if (rst) begin
            g_fsm <= G_IDLE; r_done <= 1'b0; r_err <= 1'b0;
            reg_req <= 1'b0; reg_we <= 1'b0;
            reg_addr <= 6'd0; reg_wdata <= 8'h00;
            gw_to <= 16'd0;
        end else begin
            r_done  <= 1'b0;
            reg_req <= 1'b0;
            if (g_fsm != G_WAIT) gw_to <= 16'd0;
            else if (gw_to != 15'd32767) gw_to <= gw_to + 16'd1;
            case (g_fsm)
            G_IDLE: if (r_go) begin
                reg_we    <= r_we;
                reg_addr  <= r_addr;
                reg_wdata <= r_wd;
                g_fsm     <= G_PULSE;
            end
            G_PULSE: begin
                reg_req <= 1'b1;
                g_fsm   <= G_WAIT;
            end
            G_WAIT: if (reg_done || gw_to == 15'd32767) begin
                r_done <= 1'b1;
                r_err  <= reg_error | (gw_to == 15'd32767);
                g_fsm  <= G_IDLE;
            end
            default: g_fsm <= G_IDLE;
            endcase
        end
    end

    // ------------------------------------------------------------ control engine
    // SETUP(8) -> [optional OUT <=8 bytes] -> IN status (zero length).
    localparam [3:0] C_IDLE = 4'd0, C_LD_SU = 4'd1, C_GO_SU = 4'd2, C_W_SU = 4'd3,
                     C_LD_OUT = 4'd4, C_GO_OUT = 4'd5, C_W_OUT = 4'd6,
                     C_LD_ST = 4'd7, C_GO_ST = 4'd8, C_W_ST = 4'd9, C_FIN = 4'd10,
                     C_W_ST_DLY = 4'd11;   // 2 ms pause between status retries

    reg [3:0]  ctl_fsm;
    reg        ctl_go, ctl_ok, ctl_err;
    reg [63:0] ctl_su;
    reg        ctl_has_out;
    reg [63:0] ctl_out;
    reg [3:0]  ctl_olen;
    reg [4:0]  ctl_retry;
    reg [17:0] dly_cnt;               // C_W_ST_DLY: 2 ms = 120000 clocks
    reg [3:0]  ev_ra_q, ev_re_q;

    always @(posedge ulpi_clk) begin
        if (rst) begin
            ctl_fsm <= C_IDLE; ctl_ok <= 1'b0; ctl_err <= 1'b0;
            su_start <= 1'b0; ctl_retry <= 4'd0;
            dly_cnt <= 18'd0;
        end else begin
            ctl_ok  <= 1'b0;
            ctl_err <= 1'b0;
            su_start <= 1'b0;

            case (ctl_fsm)
            C_IDLE: if (ctl_go) begin
                ctl_retry <= 4'd0;
                ctl_fsm   <= C_LD_SU;
            end

            C_LD_SU: begin
                su_kind <= 2'd0;                  // SETUP
                su_ep   <= 4'd0;
                su_data1<= 1'b0;                  // DATA0
                su_buf  <= ctl_su;
                su_len  <= 4'd8;
                ctl_fsm <= C_GO_SU;
            end
            C_GO_SU: begin
                su_start <= 1'b1;
                ctl_fsm  <= C_W_SU;
            end
            C_W_SU: if (sie_done) begin
                if (sie_result == 2'd0) begin
                    // Fresh retry budget for the data/status stages: the 50 ms
                    // of USB 2.0 9.2.6.3 is measured from the end of SETUP, so
                    // retries spent on the SETUP itself must not eat into it.
                    ctl_retry <= 5'd0;
                    ctl_fsm   <= ctl_has_out ? C_LD_OUT : C_LD_ST;
                end
                else if (sie_result == 2'd3 && ctl_retry != 5'd25) begin
                    // Hard error (the PHY stole the bus mid-packet for an
                    // RxCmd, or the device did not answer): retry the whole
                    // control transfer.  The PHY floods RxCmds while a device
                    // is attached, so a single abort must not be fatal.
                    ctl_retry <= ctl_retry + 4'd1;
                    ctl_fsm   <= C_LD_SU;
                end else begin ctl_err <= 1'b1; ctl_fsm <= C_FIN; end
            end

            C_LD_OUT: begin
                su_kind  <= 2'd1;                 // OUT
                su_ep    <= 4'd0;
                su_data1 <= 1'b1;                 // DATA1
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
                    ctl_retry <= 5'd0;            // fresh budget for the status stage
                    ctl_fsm   <= C_LD_ST;
                end
                else if (sie_result == 2'd1 && ctl_retry != 5'd25) begin
                    ctl_retry <= ctl_retry + 5'd1;
                    ctl_fsm   <= C_LD_OUT;        // NAK: retry the data stage
                end
                else begin
                    // STALL, timeout or exhausted retries: the request failed.
                    // The only OUT a SETUP can carry here is the optional HID
                    // LED report, so report ctl_err and move on.  Retrying NAK
                    // and STALL without a counter used to loop here forever and
                    // leave the sequencer parked in P_LEDW.
                    ctl_err <= 1'b1;
                    ctl_fsm <= C_FIN;
                end
            end

            C_LD_ST: begin
                su_kind  <= 2'd2;                 // IN
                su_ep    <= 4'd0;
                su_data1 <= 1'b1;                 // DATA1
                su_len   <= 4'd0;
                ctl_fsm  <= C_GO_ST;
            end
            C_GO_ST: begin
                su_start <= 1'b1;
                ctl_fsm  <= C_W_ST;
            end
            C_W_ST: if (sie_done) begin
                if (sie_result == 2'd0 && sie_rx_len == 4'd0) begin
                    ctl_fsm <= C_FIN;                 // status stage done
                end else if (sie_result == 2'd1 ||
                             (sie_result == 2'd0 && sie_rx_len != 4'd0)) begin
                    if (ctl_retry == 5'd25) begin
                        ctl_err <= 1'b1; ctl_fsm <= C_FIN;
                    end else begin
                        ctl_retry <= ctl_retry + 5'd1;
                        // USB 2.0 9.2.6.3 lets the device take up to 50 ms to
                        // prepare the status stage, so the retries are spaced
                        // 2 ms apart (25 x 2 ms = 50 ms >= 50 ms).  2 ms is
                        // also below the 3 ms at which a low-speed device
                        // would consider the bus suspended while keep-alive is
                        // off, so a retry can never park the device in suspend.
                        dly_cnt   <= 18'd0;
                        ctl_fsm   <= C_W_ST_DLY;
                    end
                end else begin
                    ctl_err <= 1'b1; ctl_fsm <= C_FIN;
                end
            end

            C_W_ST_DLY: if (dly_cnt == 18'd119999) ctl_fsm <= C_LD_ST;
                        else                       dly_cnt <= dly_cnt + 18'd1;

            C_FIN: begin
                ctl_ok  <= ~ctl_err;
                ctl_fsm <= C_IDLE;
            end

            default: ctl_fsm <= C_IDLE;
            endcase
        end
    end

    always @(posedge ulpi_clk) begin
        if (rst || ctl_go) begin
            ev_ra_q <= 4'd0;
            ev_re_q <= 4'd0;
            ev_tx   <= 4'd0;
            ev_eop  <= 4'd0;
        end else if (ctl_fsm != C_IDLE) begin
            if (tx_done && ev_tx != 4'hF)
                ev_tx <= ev_tx + 4'd1;
            if (tx_eop && ev_eop != 4'hF)
                ev_eop <= ev_eop + 4'd1;
            if (rxcmd_valid && rxcmd[4] && ev_ra_q != 4'hF)
                ev_ra_q <= ev_ra_q + 4'd1;
            if (rxcmd_valid && rxcmd[5:4] == 2'b11 && ev_re_q != 4'hF)
                ev_re_q <= ev_re_q + 4'd1;
        end
    end

    // ------------------------------------------------------------ sequencer
    localparam
        P_SETTLE1 = 5'd0,  P_WR1    = 5'd1,  P_WR1W   = 5'd2,
        P_WR2     = 5'd3,  P_WR2W   = 5'd4,  P_ID     = 5'd5,
        P_IDW     = 5'd6,
        P_POST    = 5'd12, P_SPEED   = 5'd13,P_SPEEDW = 5'd14,
        P_ADDR    = 5'd15, P_ADDRW   = 5'd16,P_CFG    = 5'd17,
        P_PROTO   = 5'd18, P_LED     = 5'd19,P_LEDW   = 5'd20,
        P_RUN     = 5'd21, P_ERR     = 5'd22,
        P_WAITDEV = 5'd23, P_WAITDEV2= 5'd24,
        P_RSTWT   = 5'd25, P_OTG     = 5'd26, P_OTGW = 5'd27,
        P_RBFC    = 5'd28, P_RBFCW   = 5'd29,
        P_RBOT    = 5'd30, P_RBOTW   = 5'd31,
        P_SCW     = 6'd32, P_SCWW    = 6'd33,
        P_SCR     = 6'd34, P_SCRW    = 6'd35,
        P_RETRY   = 6'd36,
        P_SPEEDW2 = 6'd37,
        P_SPEEDR  = 6'd38,
        P_SPEED_FC = 6'd42, P_SPEED_FC_W = 6'd43;
        // 5'd7..5'd11 (old bus-reset states) and 6'd39..6'd41 are retired;
        // the numbers are left as holes so nothing else shifts.

        // real bus reset (SE0 via the HS row of Table 5-1)
    localparam
        P_RST_HS = 6'd44, P_RST_HSW = 6'd45, P_RST_RB = 6'd46,
        P_RST_HOLD = 6'd47, P_RST_LSW = 6'd48, P_RST_REC = 6'd49,
        P_ATTACH = 6'd50,                 // TATTDB debounce of a newly seen device
        P_RST_FCS = 6'd51;                // settle before the FC readback

    // FunctionControl: XcvrSel[1:0] | TermSel[2] | OpMode[4:3] | Reset[5] |
    //                  SuspendM[6].   (USB3317 Table 5-1 + ULPI 1.1)
    // Host rows of Table 5-1 all have DpPulldown=DmPulldown=1 (OTG Control,
    // default 0x06) and TermSel=1.  The bus reset is the HS row: writing
    // 0x50 (XcvrSel=00 Term=0, OpMode=10) does not produce SE0 on the board,
    // it only drops the terminators and switches the transceiver to HS, which
    // wedges the PHY.  Table 5-1 gives SE0 only for the HS row with
    // HSTERM_EN=1, which is 0x40 (see FC_HS below).
    localparam [7:0] FC_ATTACH = 8'h45,      // FS host       XcvrSel=01 Term=1
                     FC_LS     = 8'h47,      // FS4LS         XcvrSel=11 Term=1
                                             //   (PHY prepends the LS preamble)
                     FC_LS_RAW = 8'h46,      // pure LS       XcvrSel=10 Term=1
                                             //   (link sends 0x4C PRE itself)
                     FC_HS     = 8'h40,      // host Hi-Speed: XcvrSel=00 Term=0 OpMode=00 SuspendM=1
                                             //   Table 5-1: HSTERM_EN=1 -> 45 ohm on DP and DM
                                             //   = real SE0 (bus reset).  0x00 would clear
                                             //   SuspendM and drop the PHY into Low Power Mode.
                     FC_NDRV   = 8'h49,      // non-driving   XcvrSel=01 Term=0
                     FC_RST    = 8'h61,      // transceiver reset (self-clearing)
                     OTG_HOST  = 8'h06;      // Dp+Dm 15k pull-downs (no DRVVBUS)

    reg [5:0]  pst;
    reg [23:0] wcnt;
    reg [1:0]  linestate;
    reg [1:0]  vbus;                    // last RxCmd VBUS[1:0] (telemetry)
    reg [1:0]  spd_sel;                 // 0 = FS host, 1 = FS4LS, 2 = pure LS
    reg [3:0]  enum_try;                // enumeration attempt counter
    reg [4:0]  addr_try;                // SET_ADDRESS attempts since the reset
    reg [23:0] ctlw_to;                 // P_ADDRW watchdog: 100 ms without ctl_ok/ctl_err
    reg        run_reenum, run_fatal;
    reg        rst_done;                // last attached device went through a bus reset

    // ---- reset diagnostics ------------------------------------------------
    // The readback of Function Control says what the PHY thinks its mode is;
    // LINESTATE during the hold says what is actually on DP/DM.  Both are
    // needed: a PHY can report the mode and still drive nothing, and a stale
    // readback can hide a mode that did stick.
    reg        fc_hs_err;               // r_err of the FC=0x40 write
    reg        hold_se0;                // RXCMD said SE0 during the hold
    reg        hold_idle;               // RXCMD said idle J during the hold

    reg [7:0]  phy_pid_l_q, phy_pid_h_q;  // ULPI 0x02/0x03, logged bring-up
    reg        pid_seen;

    wire wt = (wcnt == 24'd0);

    always @(posedge ulpi_clk) begin
        if (rst) begin
            wcnt       <= INIT_SETTLE_CYCLES;  // keyboards power up late
            pst        <= P_SETTLE1;
            r_go       <= 1'b0;
            ctl_go     <= 1'b0;
            dev_addr   <= 7'd0;
            spd_sel    <= 2'd2;               // Direct low-speed keyboard first
            enum_try   <= 4'd0;
            addr_try   <= 5'd0;
            ctlw_to    <= 24'd0;
            dbg        <= 4'd0;
            ctl_su     <= 64'd0;
            ctl_has_out<= 1'b0;
            ctl_out    <= 64'd0;
            ctl_olen   <= 4'd0;
            phy_pid_l_q<= 8'h00;
            phy_pid_h_q<= 8'h00;
            pid_seen   <= 1'b0;
            r_we       <= 1'b1;               // register window defaults to write
            linestate  <= 2'b00;
            vbus       <= 2'b00;
            reg_fc_rb  <= 8'h00;
            fc_last    <= 8'h00;
            reg_otg_rb <= 8'h00;
            scratch_rb <= 8'h00;
            rst_done   <= 1'b0;
            fc_hs_err  <= 1'b0;
            hold_se0   <= 1'b0;
            hold_idle  <= 1'b0;
        end else begin
            r_go   <= 1'b0;
            ctl_go <= 1'b0;

            if (!wt) wcnt <= wcnt - 24'd1;

            if (rxcmd_valid) begin linestate <= rxcmd[1:0]; vbus <= rxcmd[3:2]; end

            case (pst)
            P_SETTLE1: begin dbg <= 4'd1;
                if (wt) pst <= P_WR1;
            end

            P_WR1: begin
                r_addr <= 6'h04; r_wd <= FC_RST; r_we <= 1'b1; r_go <= 1'b1; pst <= P_WR1W;
            end
            P_WR1W: if (r_done) begin pst <= P_RSTWT; wcnt <= 24'd120000; end        // 2 ms in reset

            P_RSTWT: if (wt) pst <= P_WR2;

            P_WR2: begin
                r_addr <= 6'h04; r_wd <= FC_ATTACH; r_we <= 1'b1; r_go <= 1'b1; pst <= P_WR2W;
            end
            P_WR2W: if (r_done) pst <= P_OTG;

            // 15k D+/D- pull-downs.  USB3317 puts OTG Control at 0x0A-0x0C
            // (0x0A write / 0x0B set / 0x0C clear); 0x08/0x09 belong to the
            // interface control register on this chip, so writing 0x06 there
            // would poke the serial-mode bits instead.
            P_OTG: begin
                r_addr <= 6'h0A; r_wd <= OTG_HOST; r_we <= 1'b1; r_go <= 1'b1; pst <= P_OTGW;
            end
            P_OTGW: if (r_done) pst <= P_RBFC;

            // Readback of the configuration we just wrote.  Without this a
            // write into a dead PHY looks exactly like a successful one: the
            // link reports done, the sequencer marches on, nothing works.
            P_RBFC: begin
                r_addr <= 6'h04; r_wd <= 8'h00; r_we <= 1'b0; r_go <= 1'b1;
                pst    <= P_RBFCW;
            end
            P_RBFCW: if (r_done) begin
                reg_fc_rb <= reg_rdata;
                pst <= P_RBOT;
            end
            // OTG Control readback.  USB3317 puts it at 0x0A-0x0C (0x0A read /
            // 0x0B set / 0x0C clear); 0x08/0x09 belong to the interface control
            // register on this chip.  Expect 0x06: DpPulldown + DmPulldown,
            // i.e. the PHY knows it is a host.
            P_RBOT: begin
                r_addr <= 6'h0A; r_wd <= 8'h00; r_we <= 1'b0; r_go <= 1'b1;
                pst    <= P_RBOTW;
            end
            P_RBOTW: if (r_done) begin
                reg_otg_rb <= reg_rdata;
                pst        <= P_ID;
                wcnt       <= 24'd1200000;
            end

            // Read Product ID low (0x02).  A working ULPI link returns the
            // PHY's vendor ID byte, so a non-zero value here proves the link,
            // the clock and the pads are alive -- separate from whether a
            // device is plugged in.
            P_ID: begin
                r_addr <= 6'h02; r_wd <= 8'h00; r_we <= 1'b0; r_go <= 1'b1; pst <= P_IDW;
            end
            P_IDW: if (r_done) begin
                phy_pid_l_q <= reg_rdata;
                pid_seen  <= 1'b1;
                pst       <= P_POST;
                wcnt      <= 24'd6000000;     // 100 ms after the ID read
            end

            P_POST: if (wt) pst <= P_RST_HS;

            // Nothing is known about the device's speed until the PHY is put
            // into Non-Driving mode: with the drivers and the PHY's own 1.5k
            // pull-up off, only the device's pull-up drives DP or DM, so
            // LINESTATE is the raw answer.  This is the charger-detect trick
            // from the USB3317 datasheet ("write 49h to tri-state DP/DM").
            P_SPEED: begin dbg <= 4'd3;
                r_addr <= 6'h04; r_wd <= FC_NDRV; r_we <= 1'b1; r_go <= 1'b1;
                pst    <= P_SPEEDW;
            end
            P_SPEEDW: if (r_done) begin
                wcnt <= 24'd120000;           // 2 ms settle
                pst  <= P_SPEEDR;
            end
            P_SPEEDR: if (wt) begin
                scratch_rb[1:0] <= linestate;
                if (linestate == 2'b00 || linestate == 2'b11) begin
                    // SE0/SE1 with no device pull-up: port is empty.  Do not
                    // give up -- the user may plug the keyboard in at any time.
                    // Just re-poll every 50 ms; writing Function Control would
                    // only wedge the PHY.  The next device that appears here is
                    // new, so it must be reset before it is configured.
                    rst_done <= 1'b0;
                    wcnt <= 24'd3000000;
                    pst  <= P_WAITDEV;          // just wait 50 ms, then re-probe
                end else if (!rst_done) begin
                    // TATTDB: a device that has just been seen is not reset on
                    // the very next clock.  Debounce 100 ms first, then reset.
                    rst_done <= 1'b1;           // one debounce per newly seen device
                    wcnt <= 24'd6000000;        // 100 ms TATTDB before the first reset
                    pst  <= P_ATTACH;
                end else begin
                    // Configure the transceiver for this attempt.  spd_sel
                    // walks the plausible host setups, so guessing the speed
                    // wrong costs 100 ms instead of another build:
                    //   0: FS host          (XcvrSel=01, TermSel=1)
                    //   1: FS4LS            (XcvrSel=11, PHY prepends the PRE)
                    //   2: pure LS          (XcvrSel=10, no PRE on a direct port)
                    case (spd_sel)
                    2'd0:    r_wd <= FC_ATTACH;
                    2'd1:    r_wd <= FC_LS;
                    default: r_wd <= FC_LS_RAW;
                    endcase
                    r_addr <= 6'h04; r_we <= 1'b1; r_go <= 1'b1;
                    pst    <= P_SPEEDW2;
                end
            end
            P_SPEEDW2: if (r_done) begin
                wcnt <= 24'd60000;            // 1 ms for the new transceiver setup
                pst  <= P_SPEED_FC;
            end
            P_SPEED_FC: if (wt) begin
                r_addr <= 6'h04; r_we <= 1'b0; r_go <= 1'b1;
                pst <= P_SPEED_FC_W;
            end
            P_SPEED_FC_W: if (r_done) begin
                scratch_rb[6] <= !r_err && reg_rdata == r_wd;
                pst  <= P_ADDR;
            end

            // ------------------------------------------------- real bus reset
            // A device that has never seen SE0 stays in the Powered state of
            // USB 2.0 9.1 and ignores every SETUP.  SE0 comes from the HS row
            // of Table 5-1 (FC_HS: XcvrSel=00, Term=0, OpMode=00, SuspendM=1,
            // HSTERM_EN=1 -> 45 ohm on both lines), not from 0x50.
            P_RST_HS: begin dbg <= 4'd2;
                addr_try <= 5'd0;
                r_addr <= 6'h04; r_wd <= FC_HS; r_we <= 1'b1; r_go <= 1'b1;
                pst    <= P_RST_HSW;
            end
            P_RST_HSW: if (r_done) begin
                fc_hs_err <= r_err;
                wcnt      <= 24'd60000;       // 1 ms: let the transceiver switch settle
                pst       <= P_RST_FCS;
            end
            // The readback used to be issued on the very next clock after the
            // write was accepted; a PHY that changes mode asynchronously can
            // answer with the old value there.  1 ms costs nothing next to the
            // 50 ms hold that follows.
            P_RST_FCS: if (wt) begin
                r_addr <= 6'h04; r_we <= 1'b0; r_go <= 1'b1; pst <= P_RST_RB;
            end
            P_RST_RB: if (r_done) begin
                // Raw readback of Function Control, 0xEE when the read itself
                // failed (a real FC byte can never be 0xEE: bit 7 is read-only 0).
                fc_last       <= r_err ? 8'hEE : reg_rdata;
                scratch_rb[7] <= !r_err && (reg_rdata == FC_HS);
                scratch_rb[3] <= fc_hs_err;
                hold_se0      <= 1'b0;        // measure this hold from here
                hold_idle     <= 1'b0;
                // The readback no longer gates the reset: what matters is SE0
                // on the wire during the hold, and that is measured directly.
                // A mismatch is reported in SC[7]/SC[3] and the attempt goes on.
                wcnt <= 24'd3000000;          // 50 ms continuous SE0 (TDRSTR)
                pst  <= P_RST_HOLD;
            end
            P_RST_HOLD: begin
                // Sample the whole hold, not one instant at the end: the PHY
                // only sends an RxCmd when LINESTATE changes, so a single
                // snapshot can miss the SE0 or the return to idle entirely.
                // Only fresh RxCmds count -- the latched linestate can be stale.
                if (rxcmd_valid) begin
                    if (rxcmd[1:0] == 2'b00) hold_se0  <= 1'b1;
                    if (rxcmd[1:0] == 2'b10) hold_idle <= 1'b1;
                end
                if (wt) begin
                    // SC[5] = SE0 was on DP/DM during the hold  -> reset is real
                    // SC[4] = idle J was there as well            -> bus recovered
                    scratch_rb[5] <= hold_se0;
                    scratch_rb[4] <= hold_idle;
                    r_addr <= 6'h04; r_wd <= FC_LS_RAW; r_we <= 1'b1; r_go <= 1'b1;
                    pst    <= P_RST_LSW;
                end
            end
            P_RST_LSW: if (r_done) begin
                scratch_rb[2] <= r_err;
                if (r_err) begin
                    wcnt <= 24'd6000000;      // PHY did not take the LS config: start over
                    pst  <= P_RETRY;
                end else begin
                    rst_done <= 1'b1;
                    // TRSTRCY = 10 ms (USB 2.0 7.1.7.5, minimum for LS).  The
                    // bus is not idle during it: the run engine is allowed to
                    // send a SOF every 1 ms while pst == P_RST_REC, and the
                    // PHY in 0x46 inserts the LS keep-alive (2 LS bit times of
                    // SE0) by itself, so the device does not reach the 3 ms of
                    // idle that would start suspend.
                    wcnt <= 24'd600000;           // 10 ms TRSTRCY
                    pst  <= P_RST_REC;
                end
            end
            // 10 ms after the reset ends, with a SOF every 1 ms on the wire and
            // the PHY's own LS keep-alive in between: leave only when the SIE is
            // free, otherwise the next SETUP can lose its start pulse.
            P_RST_REC: if (wt && (qf == Q_IDLE)) pst <= P_SPEEDR;

            // TATTDB debounce for a newly seen device (100 ms already elapsed).
            // The port is checked again: if the device was pulled during the
            // debounce, LINESTATE is back to SE0/SE1 and a bus reset must not
            // be started -- go back to polling instead.
            P_ATTACH: begin dbg <= 4'd2;
                if (wt) begin
                    if (linestate == 2'b00 || linestate == 2'b11) begin
                        rst_done <= 1'b0;
                        wcnt <= 24'd3000000;
                        pst  <= P_WAITDEV;      // gone again: keep polling
                    end else begin
                        pst <= P_RST_HS;
                    end
                end
            end

            // Nothing on the bus: wait here and re-poll.  An empty port is
            // re-probed roughly every 50 ms through this state; before the
            // Linestate read the PHY is put into Non-Driving (0x49: XcvrSel=01,
            // Term=0, OpMode=00, Reset bit clear), which is safe -- unlike
            // 0x50 (Host Chirp), which wedged the PHY on this board.
            P_WAITDEV: begin dbg <= 4'd9;
                if (wt) pst <= P_SPEED;
            end
            P_WAITDEV2: if (wt) pst <= P_SPEED;

            // SET_ADDRESS(1)
            P_ADDR: if (wt) begin dbg <= 4'd4;
                ctlw_to      <= 24'd0;        // arm the SET_ADDRESS watchdog
                ctl_su[7:0]   <= 8'h00;
                ctl_su[15:8]  <= 8'h05;
                ctl_su[23:16] <= 8'h01;
                ctl_su[31:24] <= 8'h00;
                ctl_su[39:32] <= 8'h00;
                ctl_su[47:40] <= 8'h00;
                ctl_su[55:48] <= 8'h00;
                ctl_su[63:56] <= 8'h00;
                ctl_has_out   <= 1'b0;
                ctl_go        <= 1'b1;
                pst           <= P_ADDRW;
            end
            P_ADDRW: begin
                // Watchdog: if ctl_ok/ctl_err never arrive (the start pulse was
                // lost because the SIE was busy), the sequencer used to hang
                // here forever and froze the telemetry.
                if (ctlw_to != 24'd5999999) ctlw_to <= ctlw_to + 24'd1;
                if (ctl_ok) begin
                    addr_try <= 5'd0;
                    dev_addr <= 7'd1;
                    wcnt     <= 24'd120000;       // 2 ms recovery
                    pst      <= P_CFG;
                end else if (ctl_err || (ctlw_to == 24'd5999999)) begin
                    if (addr_try != 5'd19) begin
                        addr_try <= addr_try + 5'd1;
                        wcnt     <= 24'd60000;    // 1 ms: keep the bus active, no suspend
                        pst      <= P_ADDR;       // resend SETUP at address 0
                    end else begin
                        addr_try <= 5'd0;
                        wcnt     <= 24'd6000000;
                        pst      <= P_RETRY;
                    end
                end
            end

            // SET_CONFIGURATION(1)
            P_CFG: begin dbg <= 4'd5;
                if (wt) begin
                    ctl_su[7:0]   <= 8'h00;
                    ctl_su[15:8]  <= 8'h09;
                    ctl_su[23:16] <= 8'h01;
                    ctl_su[31:24] <= 8'h00;
                    ctl_su[39:32] <= 8'h00;
                    ctl_su[47:40] <= 8'h00;
                    ctl_su[55:48] <= 8'h00;
                    ctl_su[63:56] <= 8'h00;
                    ctl_has_out   <= 1'b0;
                    ctl_go        <= 1'b1;
                    pst           <= P_PROTO;
                end
            end

            // SET_PROTOCOL(boot = 0)
            P_PROTO: begin dbg <= 4'd6;
                if (ctl_ok) begin
                    ctl_su[7:0]   <= 8'h21;
                    ctl_su[15:8]  <= 8'h0B;
                    ctl_su[23:16] <= 8'h00;
                    ctl_su[31:24] <= 8'h00;
                    ctl_su[39:32] <= 8'h00;
                    ctl_su[47:40] <= 8'h00;
                    ctl_su[55:48] <= 8'h00;
                    ctl_su[63:56] <= 8'h00;
                    ctl_has_out   <= 1'b0;
                    ctl_go        <= 1'b1;
                    pst           <= P_LED;
                end else if (ctl_err) begin
                    wcnt <= 24'd6000000;      // 100 ms, then retry enumeration
                    pst  <= P_RETRY;
                end
            end

            // SET_REPORT(output, 1 byte = NumLock on)
            P_LED: begin dbg <= 4'd7;
                if (ctl_ok) begin
                    ctl_su[7:0]   <= 8'h21;
                    ctl_su[15:8]  <= 8'h09;
                    ctl_su[23:16] <= 8'h00;       // wValue = 0x0200
                    ctl_su[31:24] <= 8'h02;
                    ctl_su[39:32] <= 8'h00;
                    ctl_su[47:40] <= 8'h00;
                    ctl_su[55:48] <= 8'h01;       // wLength = 1
                    ctl_su[63:56] <= 8'h00;
                    ctl_out       <= {56'd0, 8'h01};
                    ctl_olen      <= 4'd1;
                    ctl_has_out   <= 1'b1;
                    ctl_go        <= 1'b1;
                    wcnt          <= 24'd6000000; // guard: the LED step is optional
                    pst           <= P_LEDW;
                end else if (ctl_err) begin
                    wcnt <= 24'd6000000;      // 100 ms, then retry enumeration
                    pst  <= P_RETRY;
                end
            end
            P_LEDW: begin
                if (ctl_ok) pst <= P_RUN;
                else if (ctl_err) pst <= P_RUN;   // LED is optional: keep going
                else if (wt)      pst <= P_RUN;   // ... and never stall on it
            end

            P_RUN: begin dbg <= 4'd8; end

            P_ERR: begin dbg <= 4'd15; end

            // Enumeration failed: walk to the next host transceiver setup and
            // start over (FS host -> FS4LS -> pure LS).  One bitstream covers
            // all three, 100 ms each, so a wrong speed guess costs no rebuild.
            P_RETRY: begin dbg <= 4'd14;
                if (wt) begin
                    spd_sel  <= (spd_sel == 2'd2) ? 2'd0 : (spd_sel + 2'd1);
                    enum_try <= enum_try + 4'd1;
                    dev_addr <= 7'd0;         // the reset below puts it on address 0
                    pst      <= P_RST_HS;
                end
            end

            // An undeclared state must never wedge the host: restart instead.
            default: begin
                wcnt <= 24'd6000000;
                pst  <= P_RETRY;
            end
            endcase

            // single driver for pst: the run engine only requests transitions
            if (run_reenum) begin
                wcnt     <= 24'd0;
                dev_addr <= 7'd0;             // re-enumerate from address 0
                pst      <= P_RST_HS;
            end
            if (run_fatal) pst <= P_ERR;
        end
    end

    // SIE ownership: decided one cycle before the start pulse goes out
    always @(posedge ulpi_clk) begin
        if (rst)          own_c <= 1'b1;
        else if (ctl_go)  own_c <= 1'b1;
        else if (q_take)  own_c <= 1'b0;
    end

    assign ok = (pst == P_RUN);

    assign phy_pid_l  = phy_pid_l_q;
    assign phy_pid_h  = phy_pid_h_q;
    assign phy_pst    = pst;
    assign phy_ls     = linestate;
    assign phy_vbus   = vbus;
    assign key_mask_o = kb_mask;
    assign phy_rxcmd  = rxcmd;
    assign phy_bus    = ulpi_data;
    assign phy_nxt    = ulpi_nxt;

    // debug: how many RxCmd bytes the PHY has sent (a PHY that streams them
    // continuously holds DIR and blocks every register access)
    reg [7:0] rxcnt;
    always @(posedge ulpi_clk) begin
        if (rst)               rxcnt <= 8'd0;
        else if (rxcmd_valid)  rxcnt <= rxcnt + 8'd1;
    end
    assign phy_rxcnt = rxcnt;

    // ---- transaction telemetry -------------------------------------------
    // Why a transaction failed is invisible from the sequencer state alone:
    // "no answer", "device NAKed" and "the PHY stole the bus mid-packet" all
    // end up in the same error state.  These four values separate them.
    always @(posedge ulpi_clk) begin
        if (rst) begin
            last_sres <= 2'd0;
            last_rpid <= 8'h00;
            last_rlen <= 4'd0;
            abort_cnt <= 8'd0;
        end else begin
            if (sie_done) begin
                last_sres <= sie_result;
                // keep the PID/len of the last *failed* transaction: a successful
                // one only tells us the current stage, the failing one tells us
                // what the device said (NAK 5A, STALL 5E, nothing 00).
                if (sie_result != 2'd0) begin
                    last_rpid <= sie_rx_pid;
                    last_rlen <= sie_rx_len;
                end
            end
            if (tx_abort && (abort_cnt != 8'hFF))
                abort_cnt <= abort_cnt + 8'd1;
        end
    end

    // RE in the log: register accesses that ended in an error (link abort,
    // PHY refusing the command/data byte, or the 546 us host watchdog).
    // A non-zero and growing RE means the ULPI register window itself is in
    // trouble; a flat RE with a wrong readback means the PHY took the write
    // and returned something else.
    always @(posedge ulpi_clk) begin
        if (rst) begin
            reg_err_cnt <= 4'd0;
            reg_ok_cnt  <= 8'd0;
        end else begin
            if (r_done && r_err && reg_err_cnt != 4'hF)
                reg_err_cnt <= reg_err_cnt + 4'd1;
            if (r_done && !r_err && reg_ok_cnt != 8'hFF)
                reg_ok_cnt <= reg_ok_cnt + 8'd1;
        end
    end
    assign dbg_link   = link_st;
    assign dbg_sie    = sie_st;
    assign dbg_ctl    = ctl_fsm;
    assign dbg_g      = g_fsm;
    assign dbg_rp     = link_pend;
    assign phy_probe    = pr_val;
    assign phy_probe_ok = {pr_ok, pr_ok2};
    assign phy_loop     = pr_loop;
    assign ev_ra        = ev_ra_q;
    assign ev_re        = ev_re_q;

    // ------------------------------------------------- one-shot blind probe
    // The link refuses to touch the bus while DIR reads high, so if DIR is
    // sampled wrongly (or the PHY really holds it) *nothing* is ever driven and
    // the two cases look identical.  Sequence, all without looking at DIR:
    //   1 drive 0xA5 and read the pads back  -> are our data pins alive at all
    //   2 drive a read command for register 0x00, held until NXT -> does the PHY
    //     accept commands at all
    //   3 wait for the data phase and record the byte
    //   4 blind write OTG Control = 0x16 (15k pull-downs + charge pump / VBUS)
    reg        pr_oe;
    reg [7:0]  pr_o;
    reg [3:0]  pr_st;
    reg [15:0] pr_cnt;
    reg [7:0]  pr_val;
    reg [7:0]  pr_loop;
    reg        pr_ok, pr_ok2;
    reg        pr_go;
    wire       pr_fire = 1'b0;   // probe disabled: it fought the PHY for the bus

    always @(posedge ulpi_clk) begin
        if (rst) begin
            pr_oe <= 1'b0; pr_o <= 8'h00; pr_st <= 4'd0; pr_cnt <= 16'd0;
            pr_val <= 8'h00; pr_loop <= 8'h00; pr_ok <= 1'b0; pr_ok2 <= 1'b0;
            pr_go <= 1'b0;
        end else begin
            if (pr_fire) begin
                pr_go <= 1'b1;
                pr_st <= 4'd1;
                pr_cnt <= 16'd0;
            end
            case (pr_st)
            4'd1: begin                       // loopback on the data bus
                pr_oe   <= 1'b1;
                pr_o    <= 8'hA5;
                pr_loop <= ulpi_data;
                pr_cnt  <= pr_cnt + 16'd1;
                if (pr_cnt == 16'd31) begin pr_st <= 4'd2; pr_cnt <= 16'd0; end
            end
            4'd2: begin                       // read command, held until NXT
                pr_oe  <= 1'b1;
                pr_o   <= 8'hC0;
                pr_cnt <= pr_cnt + 16'd1;
                if (ulpi_nxt) begin
                    pr_ok <= 1'b1; pr_oe <= 1'b0; pr_st <= 4'd3; pr_cnt <= 16'd0;
                end else if (pr_cnt == 16'h01FF) begin
                    pr_oe <= 1'b0; pr_st <= 4'd4; pr_cnt <= 16'd0;
                end
            end
            4'd3: begin                       // data phase, PHY drives the bus
                pr_oe  <= 1'b0;
                pr_cnt <= pr_cnt + 16'd1;
                if (ulpi_nxt) begin
                    pr_val <= ulpi_data; pr_ok2 <= 1'b1; pr_st <= 4'd4; pr_cnt <= 16'd0;
                end else if (pr_cnt == 16'h03FF) begin
                    pr_st <= 4'd4; pr_cnt <= 16'd0;
                end
            end
            4'd4: begin                       // blind OTG write: command 0x88
                pr_oe  <= 1'b1;
                pr_o   <= 8'h88;
                pr_cnt <= pr_cnt + 16'd1;
                if (ulpi_nxt || (pr_cnt == 16'h00FF)) begin
                    pr_st <= 4'd5; pr_cnt <= 16'd0;
                end
            end
            4'd5: begin                       // ... data 0x16
                pr_oe  <= 1'b1;
                pr_o   <= 8'h16;
                pr_cnt <= pr_cnt + 16'd1;
                if (ulpi_nxt || (pr_cnt == 16'h00FF)) begin
                    pr_st <= 4'd6; pr_cnt <= 16'd0;
                end
            end
            default: pr_oe <= 1'b0;
            endcase
        end
    end

    // ------------------------------------------------------------ SOF / EP1 poll
    localparam [2:0] Q_IDLE = 3'd0, Q_SOF_LD = 3'd1, Q_SOF_GO = 3'd2,
                     Q_SOF_W = 3'd3, Q_POLL_LD = 3'd4, Q_POLL_GO = 3'd5,
                     Q_POLL_W = 3'd6;

    reg [2:0]  qf;
    reg [16:0] msdiv;
    reg [3:0]  poll_div;
    reg        ep1_tog;
    reg [2:0]  err_cnt;
    reg        q_take;

    wire run     = (pst == P_RUN) || (pst == P_RST_REC);   // SOF keep-alive during TRSTRCY
    wire ms_tick = (msdiv == 17'd59999);

    reg [63:0] rep_q;
    reg        rep_q_v, rep_d1;

    always @(posedge ulpi_clk) begin
        if (rst) begin
            qf <= Q_IDLE; msdiv <= 17'd0; poll_div <= 4'd0;
            ep1_tog <= 1'b0; err_cnt <= 3'd0; q_take <= 1'b0;
            ru_start <= 1'b0; rep_q <= 64'd0; rep_q_v <= 1'b0; rep_d1 <= 1'b0;
            frame <= 11'd0; run_reenum <= 1'b0; run_fatal <= 1'b0;
        end else begin
            ru_start   <= 1'b0;
            rep_q_v    <= 1'b0;
            rep_d1     <= rep_q_v;
            q_take     <= 1'b0;
            run_reenum <= 1'b0;
            run_fatal  <= 1'b0;

            if (!run) begin
                qf <= Q_IDLE;
            end else begin
                // a re-enumeration resets the device: EP1 toggle starts at DATA0
                if (run_reenum) ep1_tog <= 1'b0;
                if (ms_tick) msdiv <= 17'd0;
                else         msdiv <= msdiv + 17'd1;

                case (qf)
                Q_IDLE: begin
                    if (ms_tick) begin
                        q_take <= 1'b1;
                        qf     <= Q_SOF_LD;
                    end
                end

                Q_SOF_LD: begin
                    ru_kind  <= 2'd3;             // SOF
                    ru_ep    <= 4'd0;
                    ru_data1 <= 1'b0;
                    ru_buf   <= 64'd0;
                    ru_len   <= 4'd0;
                    qf       <= Q_SOF_GO;
                end
                Q_SOF_GO: begin
                    ru_start <= 1'b1;
                    frame    <= frame + 11'd1;
                    qf       <= Q_SOF_W;
                end
                Q_SOF_W: if (sie_done) begin
                    // EP1 is polled only in the working state.  The SOFs sent
                    // during P_RST_REC are keep-alive only, so the poll divider
                    // must not advance while pst != P_RUN either: otherwise the
                    // first poll after RUN can be 16 SOFs away, not 10.
                    if (poll_div == 4'd9 && (pst == P_RUN)) begin
                        poll_div <= 4'd0;
                        qf       <= Q_POLL_LD;
                    end else begin
                        if (pst == P_RUN) poll_div <= poll_div + 4'd1;
                        qf       <= Q_IDLE;
                    end
                end

                Q_POLL_LD: begin
                    ru_kind  <= 2'd2;             // IN, EP1
                    ru_ep    <= 4'd1;
                    ru_data1 <= ep1_tog;
                    ru_buf   <= 64'd0;
                    ru_len   <= 4'd0;
                    qf       <= Q_POLL_GO;
                end
                Q_POLL_GO: begin
                    ru_start <= 1'b1;
                    qf       <= Q_POLL_W;
                end
                Q_POLL_W: if (sie_done) begin
                    qf <= Q_IDLE;
                    case (sie_result)
                    2'd0: begin                    // data / ack
                        ep1_tog <= ~ep1_tog;
                        err_cnt <= 3'd0;
                        if (sie_rx_len != 4'd0) begin
                            rep_q   <= sie_in_buf;
                            rep_q_v <= 1'b1;
                        end
                    end
                    2'd1: err_cnt <= 3'd0;        // NAK: no change
                    2'd2: begin                   // STALL: wrong endpoint
                        if (err_cnt == 3'd3) run_fatal <= 1'b1;
                        else                 err_cnt <= err_cnt + 3'd1;
                    end
                    default: begin                // timeout -> re-enumerate
                        if (err_cnt == 3'd7) begin
                            err_cnt <= 3'd0;
                            run_reenum <= 1'b1;
                        end else err_cnt <= err_cnt + 3'd1;
                    end
                    endcase
                end
                default: qf <= Q_IDLE;
                endcase
            end
        end
    end

    // ------------------------------------------------------------ report -> matrix
    wire       shift_m = rep_q[1] | rep_q[5];
    wire       ctrl_m  = rep_q[0] | rep_q[4];
    wire       cl_key  = (rep_q[23:16] == 8'h39) | (rep_q[31:24] == 8'h39) |
                         (rep_q[39:32] == 8'h39) | (rep_q[47:40] == 8'h39) |
                         (rep_q[55:48] == 8'h39) | (rep_q[63:56] == 8'h39);

    reg        caps_lock, cl_prev, pend;
    wire [39:0] kb_mask;

    hid_kbd u_hid (
        .clk       (ulpi_clk),
        .rst       (rst),
        .rep_valid (rep_q_v),
        .rep       (rep_q),
        .shift     (shift_m),
        .ctrl      (ctrl_m),
        .caps_lock (caps_lock),
        .key_mask  (kb_mask)
    );

    always @(posedge ulpi_clk) begin
        if (rst) begin
            caps_lock  <= 1'b0;
            cl_prev    <= 1'b0;
            pend       <= 1'b0;
            hid_mask   <= 40'd0;
            hid_mask_v <= 1'b0;
        end else begin
            if (rep_q_v) begin
                if (cl_key && !cl_prev) caps_lock <= ~caps_lock;
                cl_prev <= cl_key;
            end

            if (rep_d1) pend <= 1'b1;
            if (pend && (hid_mask_v == hid_mask_ack)) begin
                hid_mask   <= kb_mask;
                hid_mask_v <= ~hid_mask_v;
                pend       <= 1'b0;
            end
        end
    end

endmodule

`default_nettype wire
