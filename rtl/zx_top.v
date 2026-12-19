// ============================================================================
// zx_top.v -- ZX Spectrum 48K top level, Sipeed Tang Primer 20K
//              (GW2A-LV18PG256) + HDMI output
// ----------------------------------------------------------------------------
// Clock tree (clkgen.v):
//   27 MHz -> rPLL 126 MHz serial_clk -> CLKDIV /5 -> video_clk 25.2 MHz
//   ce_7mn ~7.005 MHz ULA tick;  Z80 clk7 = 3.5025 MHz from ula.v (hc[0]).
//
// Reset tree:
//   rst_n (raw pin)  -> clkgen (CLKDIV RESETN = rst_n & tmds_lock),
//                       DVI I_rst_n = rst_n & tmds_lock
//   rst_n_sync (2FF) -> ula / tv80n_sync / zx_mem / render / keyboard / i2s
//
// CPU data-input mux (cpu_din):
//   ~nMREQ                -> mem_q          (memory read, warm q)
//   io_rd & kemp_sel      -> kemp_dout      (port $1F, Kempston)
//   io_rd & addr==$7FFD   -> page_rb        (7FFD readback)
//   io_rd & $FF3B         -> ulp_dout       (ULAplus palette readback)
//   ay_rd                 -> ay_dout        (port $FFFD, AY register)
//   io_rd & ~addr[0]      -> {1, ear, 1, kbd_dout}  (port $FE, keyboard)
//   else                  -> ff_data        (floating bus / port-FF)
//   io_rd/io_wr are M1-gated: ~nIORQ & ~nRD/nWR & m1_n.
//
// INTA / di:
//   tv80n_sync's mcycle[0] branch drives, for INTA M1 (intcycle_n=0):
//       iorq_n=0, mreq_n=1, rd_n=1   (normal M1: iorq_n=1, rd_n=0, mreq_n=0)
//   so "IORQ low during M1" is the unique INTA signature:
//       inta = ~nIORQ & ~m1_n;   di = inta ? $38 : cpu_din
//   IM1: core forces IR<=$FF internally (RST-38H mcode item), di ignored.
//   IM2/NMI: TmpAddr <= dinst = $38 at INTA M1 T2  ->  vector $0038 (I=$00).
//   Adapter detail: core .dinst(di) raw (opfetch/vector path), .di(di_reg)
//   latched at rise && tstate[2]&&wait_q (operand path: Save_Mux, ED flags).
//
// Video path:
//   render (25.2 MHz, 640x480@60) -> DVI_TX directly.  The ZX screen is
//   generated in the display pixel-clock domain (256x192 at 2x + border), so
//   no DDR3 frame buffer is needed: zero frame latency, no VFB DMA, no
//   DDR3 calibration dependency.  Same polarity as the old VFB path:
//     hs input = hsync  (CEA 640x480@60: HS negative, passthrough)
//     vs input = ~vsync (positive VS)
//     de input = den
//
// 7FFD write: strict addr==$7FFD, same as the readback in cpu_din.  The 48K
//   machine has no paging, so a stray OUT to an aliasing port must not touch
//   page_reg; the hardware-wide 128K decode (A14=1 aliases) is added with the
//   128K/Pentagon stage.
// ============================================================================

module zx_top #(
    parameter ROMFILE = "zx48.hex",     // bench can point at a patched image
    parameter DIVMMC_EN = 1'b1,         // bench: 0 = plain 48K (no overlay)
    parameter DBG_STAT  = 1'b0,         // 1 = binary stat_log on dbg_txd
    // Diagnostic only: one NMI after the BASIC keyboard loop is reached.
    parameter AUTO_NMI  = 1'b0,
    parameter TSFM_EN   = 1'b0,
    parameter MULTI     = 1'b0,
    // 1 = 48K BASIC ROM is derived from ROM1 (see rtl/zx_models.v)
    parameter COMPACT48 = 1'b0,
    // 1 = TR-DOS ROM (trdos.hex) occupies the freed BSRAM blocks and
    // $0000-$3FFF follows the Beta 128 M1 rules (see rtl/trdos_ovl.v)
    parameter TRDOS     = 1'b0,
    parameter TRD_EN    = 1'b0,
    parameter TRD_PRELOAD = 1'b1,
    parameter TRD_NMI = 1'b0,
    parameter PACK_INSTALL = 1'b0,
    // M3 bus-trace ring (rtl/dbg/trace_buf.v).  Diagnostic build only
    // (board/prepare_models.py --trace): it needs the DDR banks 192..255 and
    // ~500 extra LUTs, so it stays out of the release image.
    parameter TRACE_EN = 1'b0,
    // M9 G1b: 0 = legacy Low-Speed usb_hid_host on the 12 MHz CLKDIV clock,
    // 1 = Full-Speed usb_host_hub on the 60 MHz serial-mode PHY clock.
    parameter FS_USB   = 1'b0
) (
    input  wire        clk_27,          // board 27 MHz oscillator (H11)
    input  wire        rst_n,           // reset button, raw / async (T10)

    // ---- HDMI (TMDS LVDS pairs) ----
    output wire        tmds_clk_p,
    output wire        tmds_clk_n,
    output wire [2:0]  tmds_data_p,     // {r,g,b}
    output wire [2:0]  tmds_data_n,

    // ---- I2S (PT8211-S) + HP amp enable ----
    output wire        i2s_bck,
    output wire        i2s_ws,
    output wire        i2s_din,
    output wire        pa_en,           // HP amp enable, active high (R16)

    // ---- DivMMC: SD card in the core-board TF slot, SPI mode (M1) ----
    output wire        sd_clk,          // N10
    output wire        sd_mosi,         // R14 (CMD)
    output wire        sd_cs,           // N11 (DAT3), active low
    input  wire        sd_miso,         // M8  (DAT0)
    input  wire        btn_nmi,         // dock button 2 (C7), active low

    // ---- keyboard matrix (13 GPIO: 8 row drives + 5 col senses) ----
    output wire [7:0]  kbd_row_n,       // active low
    input  wire [4:0]  kbd_col_n,       // active low, ext. PULLUP in .cst

    // ---- USB host (dock USB-OTG port, USB3317 ULPI PHY in HOST mode) ----
    input  wire        ulpi_clk,        // 60 MHz CLKOUT from the PHY (T15)
    inout  wire [7:0]  ulpi_data,       // ULPI data bus
    input  wire        ulpi_dir,
    input  wire        ulpi_nxt,
    output wire        ulpi_stp,
    output wire        ulpi_rst_n,      // PHY RESETB (active low)

    // ---- debug UART to the BL702 (dock "USB-JTAG&UART" COM port) ----
    output wire        dbg_txd,         // M11 -> BL702 RX

    // ---- DDR3 (128 MB on the core board): DivMMC RAM, see div_ram.v ----
    // ddr_ck_n / ddr_dqs_n must stay top-level ports even though the .cst only
    // places the P halves (J1,J3 and the SSTL15D pairs): the MIG instantiates
    // ELVDS buffers whose second half has to be bonded, otherwise PnR fails
    // with PA2014 "Pin(IOB/OB) does not connect to port" (as in the Sipeed
    // reference, where both halves are top-level).
    output wire [13:0] ddr_addr,
    output wire [2:0]  ddr_bank,
    output wire        ddr_cs,
    output wire        ddr_ras,
    output wire        ddr_cas,
    output wire        ddr_we,
    output wire        ddr_ck,
    output wire        ddr_ck_n,
    output wire        ddr_cke,
    output wire        ddr_odt,
    output wire        ddr_reset_n,
    output wire [1:0]  ddr_dm,
    inout  wire [15:0] ddr_dq,
    inout  wire [1:0]  ddr_dqs,
    inout  wire [1:0]  ddr_dqs_n,

    // ---- audio input (unused; beeper now drives the I2S DAC) ----
    input  wire [15:0] audio_l,
    input  wire [15:0] audio_r,

    // ---- LEDs: {rst_n_sync, tmds_lock, heartbeat, USB/SD status} ----
    output wire [3:0]  user_led
);

    // --------------------------------------------------------------- clkgen
    wire serial_clk, tmds_lock, video_clk, ce_7mn;

    clkgen u_clkgen (
        .clk_27     (clk_27),
        .rst_n      (rst_n),          // raw: CLKDIV RESETN = rst_n & lock
        .serial_clk (serial_clk),
        .tmds_lock  (tmds_lock),
        .video_clk  (video_clk),
        .ce_7mn     (ce_7mn)
    );

    // HDMI logic runs in the video_clk domain, so its reset must not be
    // released asynchronously: tmds_lock is an rPLL status output with no
    // defined phase relative to video_clk (it also gates video_clk through
    // CLKDIV RESETN), and an asynchronous release lets hdmi_tx, hdmi_packets
    // and the three TMDS encoders leave reset on different clocks -- the
    // first island after lock/relock would then carry a packet assembled from
    // half-reset state.  Assert asynchronously (also on lock loss), release
    // through two flops clocked by video_clk.
    wire hdmi_arst_n = rst_n & tmds_lock;
    reg  hdmi_rst_s1 = 1'b0, hdmi_rst_s2 = 1'b0;
    always @(posedge video_clk or negedge hdmi_arst_n) begin
        if (!hdmi_arst_n) begin
            hdmi_rst_s1 <= 1'b0;
            hdmi_rst_s2 <= 1'b0;
        end else begin
            hdmi_rst_s1 <= 1'b1;
            hdmi_rst_s2 <= hdmi_rst_s1;
        end
    end
    wire hdmi4_rst_n = hdmi_rst_s2;

    // --------------------------------------------------- reset synchroniser
    // async assert, 2-clk synchronous release
    reg rst_s1 = 1'b0, rst_s2 = 1'b0;
    always @(posedge video_clk or negedge rst_n) begin
        if (!rst_n) begin rst_s1 <= 1'b0; rst_s2 <= 1'b0; end
        else        begin rst_s1 <= 1'b1; rst_s2 <= rst_s1; end
    end
    wire [1:0] model;
    wire model_halt, switching, tick128;
    wire machine_n = rst_n && !switching;
    wire rst_n_sync = rst_s2 && !switching;
    wire ula_tick = model==1 ? tick128 : ce_7mn;

    // ------------------------------------------------------------- CPU bus
    wire        clk7;                  // Z80 CLK from ula.v
    wire [15:0] addr;
    wire [7:0]  cpu_dout;
    wire        m1_n, nMREQ, nIORQ, nRD, nWR;
    wire        ula_wait_n;             // contention, from ula.v
    wire        div_ram_wait_n;         // DDR3-backed DivMMC RAM (div_ram.v)
    wire        nINT;
    wire        wait_n = ula_wait_n & div_ram_wait_n;

    // DDR3 MIG clocks/status: clk_out ~99.6 MHz, calib = init_calib_complete
    wire        tstate2;
    wire        nmi_n_cpu;              // driven by the NMI block (DivMMC)
    wire [7:0]  div_dout;               // DivMMC $EB read data
    // TR-DOS window latch: `eff` covers the entry fetch itself and masks the
    // peripherals whose ports the FDC claims (see rtl/trdos_ovl.v).  The plain
    // register output `on` is not used by the top: the window is selected by
    // the level, so nothing else needs the registered copy.
    wire        trdos_eff;
    localparam HAS_TRD = MULTI && TRDOS && TRD_EN;
    wire trd_done, disk_valid;
    wire fdc_sel = HAS_TRD && trdos_eff && (&addr[4:0]);
    wire [7:0] fdc_dout;
    wire [7:0] mount_status;
    wire mount_ctrl;

    wire io_rd = ~nIORQ & ~nRD & m1_n;
    wire io_wr = ~nIORQ & ~nWR & m1_n;

    // ------------------------------------------------- feature register $EF
    // bit0: SAA1099 decoded at $FF (data) / $1FF (address).  While it is on,
    //       the Covox no longer claims $FF (it keeps $FB/$3F/$5F/$7F).
    // bits 7:1: reserved (General Sound, trace).
    // Reset value 0 keeps the old behaviour exactly: Covox still owns $FF and
    // the SAA stays silent until software runs `OUT 239,1`.  $E7 cannot be
    // used here: DivMMC already decodes it as the SD card select (active low).
    // $EF collides with nothing in this design: page_wr needs A1=0, the AY
    // needs A15=1 and A1=0, Covox uses $FB/$3F/$5F/$7F/$FF, DivMMC $E3/$E7/$EB.
    reg  [7:0] feat_q;
    wire       feat_wr = io_wr & (addr[7:0] == 8'hEF);
    reg        feat_wr_d;
    // Commands act on the write edge: feat_wr is a level for the whole I/O
    // cycle and the registered copy would otherwise re-arm every video_clk.
    wire       feat_pulse = feat_wr & ~feat_wr_d;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) feat_q <= 8'h00;
        else if (feat_wr) feat_q <= cpu_dout;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) feat_wr_d <= 1'b0;
        else             feat_wr_d <= feat_wr;
    wire       saa_en = feat_q[0];

    // -------------------------------------------------- trace ring (M3)
    // $EF bit1 START, bit2 STOP, bit3 DUMP, bit4 FULL (the level is latched
    // into the ring's capture mode only at START).  The readback below reports
    // the real mode {FULL, LOST, DUMPING, ACTIVE} so software can poll without
    // keeping its own copy.  TRACE_EN = 0 keeps the whole block out of the
    // image and reads those bits back as 0.
    localparam TRACE = (TRACE_EN != 0);
    wire trace_start = TRACE && feat_pulse && cpu_dout[1];
    wire trace_stop  = TRACE && feat_pulse && cpu_dout[2];
    wire trace_dump  = TRACE && feat_pulse && cpu_dout[3];
    wire trace_full  = cpu_dout[4];
    wire trace_active, trace_dumping, trace_lost, trace_hold, trace_txd;
    wire trace_full_mode;               // capture mode latched at START
    wire trace_busy;                    // stat_log is inside a frame
    wire tr_valid, tr_ready, tr_write, tr_done;
    wire [14:0]  tr_line;
    wire [127:0] tr_wdata, tr_rdata;

    // ------------------------------------------------------- Covox DAC
    // 8-bit unsigned sample on the usual aliases.  Scaled to +-4096 so the
    // beeper + both AYs + Covox still fit the signed 16-bit mixer.
    // While TR-DOS is in the window the FDC owns $3F/$5F/$7F/$FF (A7=0,
    // A4..A0=11111), so a stray OUT to those addresses must not write a
    // sample: the disk code writes them on purpose.  $FB is NOT an FDC port
    // ($2B, $4B, ... $EB aliases give A4..A0=11011), so the Covox keeps it.
    wire covox_wr = io_wr &
                            ((addr[7:0] == 8'hFB) |
                             (~trdos_eff & ((addr[7:0] == 8'h3F) |
                                            (addr[7:0] == 8'h5F) |
                                            (addr[7:0] == 8'h7F) |
                                            ((addr[7:0] == 8'hFF) & ~saa_en))));
    reg  [7:0] covox_d = 8'h80;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) covox_d <= 8'h80;
        else if (covox_wr) covox_d <= cpu_dout;
    wire signed [15:0] covox_s =
        ($signed({1'b0, covox_d}) - 16'sd128) <<< 5;

    // ------------------------------------------------------- ULAplus v1.1
    // $BF3B = register select, $FF3B = data (decoded in ulp_ports.v, which
    // owns the group register).  None of the other devices decode these
    // addresses: Covox needs a full $FF/$FB/... low byte, the AY needs A1=0,
    // the $7FFD latch needs A15=0.
    wire        ulp_pal_wr, ulp_mode_wr;
    wire [5:0]  ulp_pal_addr;
    wire [7:0]  ulp_pal_data;
    wire        ulp_mode_bit;
    wire [7:0]  ulp_rd_q;               // palette entry selected by $BF3B
    wire        ulp_en_out;             // palette-on bit
    wire [7:0]  ulp_dout;               // $FF3B read data
    wire        ulp_rd = io_rd & addr[15] & (addr[13:0] == 14'h3F3B) & addr[14];
    ulp_ports u_ulp_ports (
        .clk       (video_clk),
        .rst_n     (rst_n_sync),
        .io_wr     (io_wr),
        .addr      (addr),
        .din       (cpu_dout),
        .pal_wr    (ulp_pal_wr),
        .pal_addr  (ulp_pal_addr),
        .pal_data  (ulp_pal_data),
        .mode_wr   (ulp_mode_wr),
        .mode_data (ulp_mode_bit),
        .pal_q     (ulp_rd_q),
        .mode_en   (ulp_en_out),
        .dout      (ulp_dout)
    );

    // ------------------------------------------------------- ULA window
    // low while hc<=255 && vc<=191 (~921 video clks; the renderer's 64-step
    // fetch burst fits inside it, the ULA port-B fetches live inside it too)
    wire [8:0]  hc_dbg, vc_dbg;
    wire ula_window = ~(hc_dbg[8] | vc_dbg[8] | (vc_dbg[7] & vc_dbg[6]));

    // ------------------------------------------------------- vq8 (1-clk reg)
    wire [7:0] mem_q;
    reg  [7:0] vq8 = 8'h00;
    always @(posedge video_clk) vq8 <= mem_q;

    // ------------------------------------------------------- Kempston
    // USB gamepad (if one is plugged in) drives the Kempston port.  The
    // keyboard stays the primary input; with no pad the port reads $00 as
    // before.  game_* are level signals in the 12 MHz USB domain, so two
    // synchroniser stages are enough (reports arrive every ~10 ms).
    wire [1:0] hid_typ;          // declared here: the pad gate below uses it
    // M9 G2.3: independent presence levels per HID class (a hub can carry a
    // keyboard, a mouse and a gamepad at the same time) and per-class report
    // strobes; only the keyboard report feeds hid_bridge/model_select/F12.
    wire        fs_kbd_on, fs_mouse_on, fs_game_on;
    wire        fs_kbd_report, fs_mouse_report;
    wire        fs_fs_kbd_on, fs_fs_mouse_on, fs_fs_game_on;
    wire        fs_fs_kbd_report, fs_fs_mouse_report;
    wire        hid_report, hid_conerr;
    assign fs_kbd_on       = FS_USB ? fs_fs_kbd_on       : (hid_typ == 2'd1);
    assign fs_mouse_on     = FS_USB ? fs_fs_mouse_on     : (hid_typ == 2'd2);
    assign fs_game_on      = FS_USB ? fs_fs_game_on      : (hid_typ == 2'd3);
    assign fs_kbd_report   = FS_USB ? fs_fs_kbd_report   : (hid_report && (hid_typ == 2'd1));
    assign fs_mouse_report = FS_USB ? fs_fs_mouse_report : (hid_report && (hid_typ == 2'd2));
    // USB gamepad levels, 12 MHz USB domain (0 when no pad is present).
    wire        game_l, game_r, game_u, game_d, game_a, game_b;
    reg m_on_s1 = 1'b0, m_on_s2 = 1'b0;
    reg g_on_s1 = 1'b0, g_on_s2 = 1'b0;
    always @(posedge video_clk or negedge rst_n)
        if (!rst_n) begin m_on_s1 <= 1'b0; m_on_s2 <= 1'b0;
                          g_on_s1 <= 1'b0; g_on_s2 <= 1'b0; end
        else        begin m_on_s1 <= fs_mouse_on; m_on_s2 <= m_on_s1;
                          g_on_s1 <= fs_game_on;  g_on_s2 <= g_on_s1; end
    wire pad_on = g_on_s2;
    reg [3:0] pad_s1 = 4'd0, pad_s2 = 4'd0;
    always @(posedge video_clk or negedge rst_n)
        if (!rst_n) begin pad_s1 <= 4'd0; pad_s2 <= 4'd0; end
        else        begin pad_s1 <= {game_d, game_u, game_r, game_l};
                          pad_s2 <= pad_s1; end
    reg  game_a_s = 1'b0, game_b_s = 1'b0, game_a_s1 = 1'b0, game_b_s1 = 1'b0;
    always @(posedge video_clk or negedge rst_n)
        if (!rst_n) begin game_a_s <= 1'b0; game_b_s <= 1'b0;
                          game_a_s1 <= 1'b0; game_b_s1 <= 1'b0; end
        else        begin game_a_s1 <= game_a; game_b_s1 <= game_b;
                          game_a_s <= game_a_s1; game_b_s <= game_b_s1; end
    wire pad_fire = game_a_s | game_b_s;
    // Kempston bit order: 0=right 1=left 2=down 3=up 4=fire.
    wire [5:0] joy_pad = {1'b0, pad_fire, pad_s2[2], pad_s2[3],
                          pad_s2[0], pad_s2[1]};
    // keyboard.v overlay stays disabled: JSEL=0.  Pull-up levels must never
    // reach the matrix (see the auto-placement note this block replaced).
    localparam [2:0] JSEL = 3'd0;
    wire [5:0] JOY0 = pad_on ? joy_pad : 6'd0;
    wire [5:0] JOY1 = 6'd0;

    // ------------------------------------------------------- Kempston mouse
    // Exact addresses.  All three have addr[5:0] == 6'h1F, the same alias
    // set the joystick decodes, so the mouse selects must exclude a read of
    // $FADF/$FBDF/$FFDF from the joystick path (mist ZX-Spectrum.sv:1092).
    //
    // The registers are ABSOLUTE 8-bit counters, as on the real interface
    // (Spectrofon #20, Velesoft K-MOUSE): software diffs consecutive reads
    // and wraps at 0/255.  They must not be zeroed by a read.  Power-up
    // values differ (31/85) because drivers treat X == Y as "no mouse".
    wire [7:0]        mouse_btn;
    wire signed [7:0] mouse_dx, mouse_dy;
    reg  [7:0] ms_x = 8'd31, ms_y = 8'd85;
    reg  [2:0] ms_btn = 3'd0;
    // Only while a USB mouse is actually attached (typ=2): without one the
    // $xxDF aliases must keep answering as the Kempston joystick.
    wire mouse_present = m_on_s2;
    wire mouse_btn_sel = io_rd & mouse_present & (addr == 16'hFADF);
    wire mouse_x_sel   = io_rd & mouse_present & (addr == 16'hFBDF);
    wire mouse_y_sel   = io_rd & mouse_present & (addr == 16'hFFDF);
    wire mouse_sel     = mouse_btn_sel | mouse_x_sel | mouse_y_sel;

    // FDC aliases: while TR-DOS owns the window, $1F/$3F/$5F/$7F/$FF belong to
    // the disk controller (A7=0, A4..A0=11111), so the joystick must not answer.
    wire kemp_sel = (addr[5:0] == 6'h1F) & ~mouse_sel & ~trdos_eff;
    wire [5:0] joyk = (JSEL == 3'd0) ? (JOY0 | JOY1) : 6'd0;
    reg  [7:0] kemp_dout = 8'h00;
    always @(posedge video_clk) kemp_dout <= {2'b00, joyk};
    // FADF: bit0=right, bit1=left, bit2=middle, bits7..3=1; pressed reads 0.
    wire [7:0] mouse_btn_dout =
        8'hF8 | {5'b00000, ~ms_btn[2], ~ms_btn[0], ~ms_btn[1]};

    // ------------------------------------------------------- 7FFD write
    // Exactly $7FFD, matching the read decode below.  The earlier A15=0,A1=0
    // form also caught $00xx/$20xx/$40xx/$60xx (e.g. any OUT (n),A with such
    // an n): a stray write would clear page_reg[4] (ROM at 0x0000-0x3FFF) or
    // set page_reg[3] (shadow paging at 0xC000) and corrupt the machine.
    wire page_wr = io_wr & (MULTI ? (model!=0 && !addr[15] && !addr[1])
                                    : (addr == 16'h7FFD));

    // ------------------------------------------------------- DFFD (Pentagon 1024)
    // OUT ($DFFD) carries the three high page bits, so the physical page is
    // {dpage, page[2:0]} = 64 x 16K = 1 MB.  Pentagon only, full 16-bit
    // compare: $DFFD has A15=1, so the wide $7FFD decode (!A15 & !A1) cannot
    // alias into it.  It also falls into the non-strict AY decode
    // (ay_sel = A15 & ~A1 & A0, same as $FFFD/$BFFD), so OUT ($DFFD),n
    // additionally latches the AY register number (rtl/ay38910.v:
    // addr <= din[3:0]) and a value of $FE/$FF also toggles the TurboSound
    // chip (rtl/turbosound.v).  That is what real hardware does: the AY is
    // decoded by A15=1, A1=0 and answers $DFFD too.  AY data is written only
    // when ~A0, so $DFFD alone does not change a register; it matters only
    // when the register is selected on one port and the data written on
    // another ($FFFD,7 / $DFFD,0 / $BFFD,$38 writes register 0, not 7).
    // Do not gate this decode by dpage_wr -- that would differ from the
    // machine.
    // The $7FFD lock bit (page[5]) deliberately does not cover $DFFD: on a
    // Pentagon it locks only the $7FFD latch.  Models 0/1 never get dpage.
    wire dpage_wr = io_wr & MULTI & (model == 2) & (addr == 16'hDFFD);
    reg [2:0] dpage;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) dpage <= 3'd0;
        else if (dpage_wr) dpage <= cpu_dout[2:0];

    // ------------------------------------------------------- cpu_din mux
    wire [7:0] page_rb;
    wire [4:0] kbd_dout;
    wire       ear;
    wire [7:0] ff_data;
    wire [7:0] ay_dout;                     // AY register readback ($FFFD)
    wire       ay_rd;

    wire [7:0] gs_host_data;
    wire gs_host_sel;
    // GS BIOS preload ports: $B7 = data/status, $BF = control.
    wire gs_pre_sel;
    wire [7:0] gs_pre_data;
    wire [7:0] cpu_din =
        io_rd && gs_pre_sel       ? gs_pre_data                 :
        io_rd && gs_host_sel      ? gs_host_data                :
        ~nMREQ                    ? mem_q                       :
        io_rd & fdc_sel           ? fdc_dout                    :
        io_rd & mount_ctrl        ? mount_status                :
        io_rd & kemp_sel          ? kemp_dout                   :
        io_rd & mouse_btn_sel     ? mouse_btn_dout              :
        io_rd & mouse_x_sel       ? ms_x                         :
        io_rd & mouse_y_sel       ? ms_y                         :
        io_rd & (addr == 16'h7FFD)? page_rb                     :
        io_rd & (addr[7:0] == 8'hEF)?
            {feat_q[7:5], trace_full_mode, trace_lost, trace_dumping,
             trace_active, feat_q[0]} :
        io_rd & (addr[7:0] == 8'hEB) ? div_dout                 :
        io_rd & ulp_rd            ? ulp_dout                    :
        ay_rd                     ? ay_dout                     :
        io_rd & ~addr[0]          ? {1'b1, ear, 1'b1, kbd_dout} :
                                    ff_data;

    // ------------------------------------------------------- INTA / di
    wire [7:0] di = (~nIORQ & ~m1_n) ? 8'h38 : cpu_din;

    // ------------------------------------------------------- ULA
    wire [12:0] off_b;
    wire [4:0]  flash;
    wire [3:0]  border;
    wire        mic;

    ula #(.MULTI(MULTI)) u_ula (
        .model      (model),
        .ram_page   (page_rb[2:0]),
        .clk        (video_clk),
        .rst_n      (rst_n_sync),
        .ce_7mn     (ula_tick),
        .addr       (addr),
        .nMREQ      (nMREQ),
        .nIORQ      (nIORQ),
        .nWR        (nWR),
        .io_wr      (io_wr),
        .din        (cpu_dout),
        .vq8        (vq8),
        .hc_dbg     (hc_dbg),
        .vc_dbg     (vc_dbg),
        .off_b      (off_b),
        .clk7       (clk7),
        .wait_n     (ula_wait_n),
        .nINT       (nINT),
        .ff_data    (ff_data),
        .flash      (flash),
        .border     (border),
        .ear        (ear),
        .mic        (mic),
        .HSync_dbg  (),
        .VSync_dbg  (),
        .HBlank_dbg (),
        .VBlank_dbg ()
    );

    // ------------------------------------------------------- Z80
    // The CPU may not run until the DDR3 side has wiped the DivMMC RAM (see
    // div_ram.v cold_ready): otherwise the esxDOS boot marker at $3B1D is a
    // leftover from the previous image and the ROM takes the short path into
    // RAM code that was never installed.
    wire ddr_cold_ready;
    // Decide once, before releasing TV80. Late calibration must never
    // switch a running plain 48K machine into the esxDOS overlay.
    wire dr_dbg_ddr_ok;
    reg [25:0] cold_tmo = 26'd0;
    reg boot_div = 1'b0;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) begin
            cold_tmo <= 0;
            boot_div <= 0;
        end else if (!boot_div && (MULTI || (DIVMMC_EN && !cold_tmo[25]))) begin
            if (ddr_cold_ready && dr_dbg_ddr_ok) boot_div <= 1;
            else cold_tmo <= cold_tmo + 26'd1; // 1.33 s at 25.2 MHz
        end
    // Unlike the all-BSRAM 48K build, a MULTI build cannot run without DDR.
    wire cpu_rst_n = rst_n_sync && !model_halt && trd_done &&
                     (MULTI ? boot_div : (!DIVMMC_EN || boot_div || cold_tmo[25]));

    wire opcode_accept;
    wire nmi_sampled_n;
    tv80n_sync #(
        .Mode    (0),
        .T2Write (0),
        .IOWait  (1)
    ) u_cpu (
        .opcode_accept(opcode_accept),
        .nmi_sampled_n(nmi_sampled_n),
        .clk_sys  (video_clk),
        .clk      (clk7),
        .reset_n  (cpu_rst_n),
        .wait_n   (wait_n),
        .int_n    (nINT),
        .nmi_n    (nmi_n_cpu),
        .busrq_n  (1'b1),
        .di       (di),
        .m1_n     (m1_n),
        .mreq_n   (nMREQ),
        .iorq_n   (nIORQ),
        .rd_n     (nRD),
        .wr_n     (nWR),
        .rfsh_n   (),
        .halt_n   (),
        .busak_n  (),
        .A        (addr),
        .dout     (cpu_dout),
        .tstate2  (tstate2)
    );

    // ---------------------------------------------- DivMMC nets used early
    // Declared before the TR-DOS latch, which needs both romcs (mmc_map) and
    // the sticky condition (mmc_armed) as inputs.
    wire        div_map;                // romcs: $0000-$3FFF = DivMMC
    wire        div_mapcond;            // sticky automap condition (divmmc)
    wire        div_automap;            // romcs reason latched by the entry fetch
    // The bus, automap and memory mux all use video_clk. No second delay:
    // divmmc already applies the previous M1's mapcond to the current fetch.
    //
    // DO NOT gate this with an "armed" latch.  The reference CPLD
    // (ref/tang20k-speccy/src/divmmc/divmmc.vhd, romcs = conmem | automap)
    // needs the overlay to open by itself right after the $0000 fetch so the
    // esxDOS init at $0101 runs, and to close again at the $1FF8-$1FFF exit.
    // A latch that keeps the mux closed until the first NMI leaves `automap`
    // set from the reset vector while the ZX ROM runs; the first NMI then
    // rips $0000-$3FFF out from under the main loop and the machine dies in
    // the $0107 delay loop with BC never loaded (measured 12.12.2026).
    wire div_map_v = boot_div & div_map;
    wire div_mapram_v = div_mapram;
    wire div_conmem_v = div_conmem;

    // ------------------------------------------------- TR-DOS window (M1)
    // Beta 128: an M1 fetch at $3D00-$3DFF maps the TR-DOS ROM into
    // $0000-$3FFF, an M1 fetch outside does the opposite (rtl/trdos_ovl.v).
    // Priority: while DivMMC is armed (sticky mapcond), its overlay is up, or
    // it owns the window by register (conmem | automap), DivMMC keeps $3Dxx
    // and this latch stays frozen -- esxDOS must not lose its on-demand paging
    // to a TR-DOS entry attempt (speccy_top.vhd:733-736 does the same with
    // divmmc_on).  Otherwise TR-DOS wins, and divmmc.v suppresses its own
    // $3Dxx automap for that fetch.
    // `eff` (level on|arming) is what zx_models uses to select the window and
    // what masks the FDC ports below, so the entry fetch itself already reads
    // the TR-DOS byte (speccy_top.vhd:793-794 muxes the ROM address
    // combinationally from the dos_act register).
    // enable also needs MULTI: without the multi-model ROM set there is no
    // zx_models and no trdos.hex, so the latch must not claim anything.
    trdos_ovl u_trdos_ovl (
        .clk       (video_clk),
        .rst_n     (rst_n_sync),
        .addr      (addr),
        .m1_n      (m1_n),
        .mreq_n    (nMREQ),
        .rom48     (page_rb[4]),
        .mmc_armed (DIVMMC_EN && div_mapcond),
        .mmc_map   (DIVMMC_EN && div_map_v),
        // esxDOS 0.9.0 RST $18 ($0CCF) returns from Spectrum ROM via
        // RET at $3DFD in DivMMC RAM. Reserve this entry even after unmap.
        // An already open Beta window keeps its own $3DFD delay routine.
        .mmc_own   (DIVMMC_EN && (div_conmem | div_automap || addr == 16'h3dfd)),
        // ROM-only configurations retain the stage-2 entry diagnostic.
        .enable    (TRDOS && MULTI && (!HAS_TRD || disk_valid)),
        .eff       (trdos_eff),
        // `on` has no consumer in the top anymore: the window select and the
        // port masks all use the level `eff`, and the only other user of the
        // register was the wire the reviewer flagged as dead.
        .on        ()
    );

    // ------------------------------------------------------- DivMMC (M1)
    // DivMMC sits on the Z80 bus and is clocked by clk7, exactly like the
    // original CPLD: the SPI bit clock is the gated Z80 clock, so the esxDOS
    // driver's OUT $EB / IN $EB byte transfer keeps its timing.  The memory
    // side is: $0000-$1FFF (ROM) in zx_mem.v, $2000-$3FFF (RAM, 512K, 64 banks
    // of 8K) in div_ram.v on the external DDR3.
    wire [5:0]  div_bank;               // $E3 bank
    wire        div_mapram;             // $E3 bit 6, sticky
    wire        div_conmem;             // $E3 bit 7
    wire        div_sd_clk, div_sd_mosi, div_sd_cs;

    divmmc #(.MULTI(MULTI)) u_divmmc (
        .editor_rom (model!=0 && !page_rb[4]),
        .bus_clk  (video_clk),
        .clk      (clk7),
        .rst_n    (machine_n),
        .addr     (addr),
        .din      (cpu_dout),
        .m1_n     (m1_n),
        .mreq_n   (nMREQ),
        .iorq_n   (nIORQ),
        .rd_n     (nRD),
        .wr_n     (nWR),
        .map      (div_map),
        .trdos    (trdos_eff),
        .mapcond_o(div_mapcond),
        .automap_o(div_automap),
        .bank_o   (div_bank),
        .mapram_o (div_mapram),
        .conmem_o (div_conmem),
        .sd_miso  (sd_miso),
        .sd_cs    (div_sd_cs),
        .sd_clk   (div_sd_clk),
        .sd_mosi  (div_sd_mosi),
        .dout     (div_dout)
    );

    // CPU stays in reset until the host has parked SCK low with CS high.
    // DivMMC is idle at that point. No further handoff until machine reset.
    wire svc_valid, svc_ready, svc_write, svc_done;
    wire [10:0] svc_bank;
    wire [8:0] svc_line;
    wire [127:0] svc_wdata, svc_rdata;
    wire mount_io = HAS_TRD && DIVMMC_EN && div_map_v && trd_done;
    assign mount_ctrl = mount_io && addr[7:0] == 8'hf3;
    generate if (HAS_TRD) begin : g_trd
        wire start_sd, release_sd, ready, failed, released, read_req;
        wire byte_valid, block_done, sck, cs, mosi, image_ok, pause_data;
        wire [31:0] read_lba;
        wire [7:0] byte_data;
        // clk7 is derived from video_clk. Sample the gated DivMMC SCK after
        // clk7 and its falling-edge counter have settled. Delay CS and MOSI
        // equally. MISO is sampled by DivMMC before the external falling edge.
        // Keep the fast boot master's pin timing unchanged.
        reg mmc_sck_q, mmc_cs_q, mmc_mosi_q;
        always @(posedge video_clk or negedge rst_n_sync) begin
            if (!rst_n_sync) begin
                mmc_sck_q <= 0; mmc_cs_q <= 1; mmc_mosi_q <= 1;
            end else begin
                mmc_sck_q <= div_sd_clk;
                mmc_cs_q <= div_sd_cs;
                mmc_mosi_q <= div_sd_mosi;
            end
        end
        assign sd_clk = trd_done ? mmc_sck_q : sck;
        assign sd_cs = trd_done ? mmc_cs_q : cs;
        assign sd_mosi = trd_done ? mmc_mosi_q : mosi;

        // A timed-out boot writer may still have a stalled offer. Keep its
        // priority and tag each acceptance until the corresponding ACK.
        wire wr_offer, rd_offer;
        wire [10:0] wr_bank, rd_bank;
        wire [8:0] wr_line, rd_line;
        wire [127:0] boot_data, mount_data;
        wire [10:0] mount_bank;
        wire [8:0] mount_line;
        wire slot, mounted, mount_offer, fdc_busy, act;
        reg outstanding, was_read, was_mount;
        wire use_mount = !wr_offer && !rd_offer && mount_offer;
        assign disk_valid = trd_done && (image_ok || mounted);
        assign svc_write = wr_offer || use_mount;
        assign svc_valid = !dr_stat[7] && (wr_offer || rd_offer || mount_offer);
        assign svc_bank = wr_offer ? wr_bank : rd_offer ?
                          (rd_bank + (slot ? 11'd80 : 11'd0)) : mount_bank;
        assign svc_line = wr_offer ? wr_line : rd_offer ? rd_line : mount_line;
        assign svc_wdata = wr_offer ? boot_data : mount_data;
        always @(posedge video_clk or negedge rst_n_sync) begin
            if (!rst_n_sync) begin
                outstanding <= 0; was_read <= 0; was_mount <= 0;
            end else if (svc_valid && svc_ready) begin
                outstanding <= 1; was_read <= !svc_write; was_mount <= use_mount;
            end else if (svc_done || dr_stat[7]) outstanding <= 0;
        end
        trd_mount mount(.clk(video_clk),.rst_n(rst_n_sync),
            .ctrl(mount_ctrl && io_wr),.data_wr(mount_io && io_wr && addr[7:0]==8'hf7),
            .din(cpu_dout),.idle(!fdc_busy && !act && !svc_valid && !outstanding && dr_dbg_ddr_ok),
            .ready(use_mount && svc_ready),.done((svc_done && was_mount) || dr_stat[7]),
            .fault(dr_stat[7]),
            .status(mount_status),.slot(slot),.mounted(mounted),.offer(mount_offer),
            .bank(mount_bank),.line(mount_line),.data(mount_data));
        if (TRD_PRELOAD) begin : g_preload
            sd_host host(.clk(video_clk),.rst_n(rst_n_sync),.start(start_sd),
                .release_bus(release_sd),.sd_miso(sd_miso),.sd_clk(sck),.sd_cs(cs),
                .sd_mosi(mosi),.ready(ready),.failed(failed),.released(released),
                .read_req(read_req),.read_lba(read_lba),.byte_valid(byte_valid),
                .byte_data(byte_data),.block_done(block_done),.pause_data(pause_data));
            trd_boot #(.PRELOAD(TRD_PRELOAD)) loader(.clk(video_clk),.rst_n(rst_n_sync),.start(boot_div),
                .ready(ready),.failed(failed),.released(released),.host_start(start_sd),
                .release_bus(release_sd),.read_req(read_req),.read_lba(read_lba),
                .byte_valid(byte_valid),.byte_data(byte_data),.block_done(block_done),
                .svc_valid(wr_offer),.svc_ready(svc_ready),
                .svc_done(!was_read && !was_mount && svc_done),.svc_bank(wr_bank),.svc_line(wr_line),
                .svc_wdata(boot_data),.disk_valid(image_ok),.done(trd_done),.pause_data(pause_data));
        end else begin : g_park
            sd_park park(video_clk, rst_n_sync, boot_div, sck, trd_done);
            assign cs = 1'b1;
            assign mosi = 1'b1;
            assign start_sd = 1'b0;
            assign image_ok = 1'b0;
            assign wr_offer = 1'b0;
            assign wr_bank = 11'd0;
            assign wr_line = 9'd0;
            assign boot_data = 128'd0;
        end

        wire req, ack, found, err, valid;
        wire [11:0] lba;
        wire [7:0] data;
        trd_reader reader(.clk(video_clk),.rst_n(rst_n_sync),
            .disk_ready(disk_valid && dr_dbg_ddr_ok),.sec_req(req),.sec_act(act),
            .sec_ack(ack),.sec_lba(lba),.sec_ok(found),.sec_err(err),
            .sec_valid(valid),.sec_data(data),.svc_valid(rd_offer),
            .svc_ready(!wr_offer && svc_ready),.svc_done((was_read && svc_done) || dr_stat[7]),
            .svc_rdata(svc_rdata),.svc_bank(rd_bank),.svc_line(rd_line));
        vg93 fdc(.clk(video_clk),.rst_n(cpu_rst_n),.sel(fdc_sel),
            .io_rd(io_rd),.io_wr(io_wr),.port(addr[7:0]),.din(cpu_dout),
            .dout(fdc_dout),.disk_valid(disk_valid),.ddr_ok(dr_dbg_ddr_ok),
            .sec_req(req),.sec_act(act),.sec_ack(ack),.sec_lba(lba),.sec_ok(found),
            .sec_err(err),.sec_valid(valid),.sec_data(data),.drq(),.intrq(),
            .busy(fdc_busy),.xfer_active());
    end else begin : g_no_trd
        assign mount_status = 8'hff;
        assign trd_done = 1'b1;
        assign disk_valid = 1'b0;
        assign fdc_dout = 8'hff;
        assign sd_clk = div_sd_clk;
        assign sd_mosi = div_sd_mosi;
        assign sd_cs = div_sd_cs;
        assign svc_valid = 1'b0;
        assign svc_write = 1'b0;
        assign svc_bank = 11'd0;
        assign svc_line = 9'd0;
        assign svc_wdata = 128'd0;
    end endgenerate

    // div_map_v / div_mapram_v / div_conmem_v are declared next to the TR-DOS
    // latch above (they are its inputs).  RAM bank 3 replaces the DivMMC ROM
    // at $0000-$1FFF (divmmc.vhd:159-167).
    // Gate with div_map_v, the CPLD term is "(automap and mapram) or conmem":
    // with no overlay mapped the ZX ROM owns $0000-$1FFF again.
    wire div_ramwin_v = div_map_v & div_mapram_v & ~div_conmem_v;

    // ------------------------------------------------------- keyboard
    // The USB keyboard is merged into the ZX matrix: the HID mask has one bit
    // per {row,col}, so while keyboard.v drives row r low we force the columns
    // of the keys held in that row low as well.  A real ZX key (kbd_col_n) ORs
    // in with the USB one because both are active low.
    wire [39:0] hid_mask;
    wire        hid_mask_v;
    wire        hid_mask_ack;
    wire [39:0] hid_mask_vid;
    wire        hid_tog_vid;

    // LUNA drives the whole ULPI side from the inverted CLKOUT: link outputs
    // then change on the falling edge, half a cycle before the PHY samples
    // them on the rising edge.  Drive and sample on the same edge leaves the
    // PHY no setup time at all.  Declared before its first use -- a later
    // declaration makes Verilog create an undriven implicit net.
    wire ulpi_clk_usb = ~ulpi_clk;

    // 12 MHz clock for usb_hid_host: CLKOUT / 5.  Declared here because the
    // HID-key CDC (cdc_mask) below already uses it, and zx_top has no
    // `default_nettype none` to catch an implicit net.  Driven by the CLKDIV
    // in the USB section.  ser_active is declared here for the same reason:
    // the RESETB supervisor above reads it.
    wire usb_clk12;
    wire ser_active;
    // M9 G1b: common domain for the HID consumers.  FS_USB=0 keeps the
    // original 12 MHz usb_hid_host clock; FS_USB=1 uses the 60 MHz serial-mode
    // domain shared with usb3317_ser / usb_host_hub / ser_log.
    wire usb_hid_clk = FS_USB ? ulpi_clk_usb : usb_clk12;

    cdc_mask u_hid_cdc (
        .rst      (~rst_n),
        .clk_src  (usb_hid_clk),
        .src_data (hid_mask),
        .src_tog  (hid_mask_v),
        .src_ack  (hid_mask_ack),
        .clk_dst  (video_clk),
        .dst_data (hid_mask_vid),
        .dst_tog  (hid_tog_vid)
    );

    reg [4:0] hid_col;                  // HID columns of the driven row
    always @(*) begin
        case (kbd_row_n)
        8'b1111_1110: hid_col = hid_mask_vid[ 4: 0];
        8'b1111_1101: hid_col = hid_mask_vid[ 9: 5];
        8'b1111_1011: hid_col = hid_mask_vid[14:10];
        8'b1111_0111: hid_col = hid_mask_vid[19:15];
        8'b1110_1111: hid_col = hid_mask_vid[24:20];
        8'b1101_1111: hid_col = hid_mask_vid[29:25];
        8'b1011_1111: hid_col = hid_mask_vid[34:30];
        8'b0111_1111: hid_col = hid_mask_vid[39:35];
        default:      hid_col = 5'b00000;     // no row driven
        endcase
    end

    wire [4:0] kbd_col_eff = kbd_col_n & ~hid_col;

    // ------------------------------------------ key-scan probe (bring-up)
    // See rtl/usb/kbd_probe.v: it reports which half-rows the CPU scans, the
    // word and raw pins of row $FD, and whether a key ever appeared there.
    wire        pfe_ev;
    wire [7:0]  probe_rows, probe_key, probe_col;
    wire [4:0]  probe_plow;
    wire        probe_seen;
    wire [39:0] probe_mask;

    kbd_probe u_probe (
        .video_clk    (video_clk),
        .rst_n_v      (rst_n_sync),
        .io_rd        (io_rd),
        .tstate2      (tstate2),
        .addr         (addr),
        .kbd_dout     (kbd_dout),
        .col_n        (kbd_col_n),
        .hid_mask_vid (hid_mask_vid),
        .usb_clk12    (usb_clk12),
        .usb12_rst_n  (usb12_rst[1]),
        .fe_ev        (pfe_ev),
        .vid_mask     (probe_mask),
        .seen_rows    (probe_rows),
        .fd_key       (probe_key),
        .fd_col       (probe_col),
        .fd_hit       (probe_seen),
        .pins_low     (probe_plow)
    );

    keyboard u_kbd (
        .clk      (video_clk),
        .addr     (addr),
        .nIORQ    (nIORQ),
        .col      (kbd_col_eff),
        .jsel     (JSEL),
        .joy0     (JOY0),
        .joy1     (JOY1),
        .row_n    (kbd_row_n),
        .kbd_dout (kbd_dout)
    );

    // ------------------------------------------------------- USB host
    // RESETB (F10) is driven from the always-on 27 MHz domain.  It must NOT be
    // driven from the ULPI clock domain: the PHY may stop CLKOUT while RESETB
    // is asserted, and then a counter that would release it never ticks.
    //
    // RESETB has to be pulsed, not strapped high.  Measured on this very dock
    // by another Tang Primer 20K project with the same USB3317
    // (kami4ka/tang_computer, docs/bringup_log.md, M4/M5):
    //   * with RESETB tied high the PHY comes out of FPGA configuration in an
    //     undefined state;
    //   * as soon as a full-speed device is attached the PHY floods RxCmds
    //     (DIR high), and it occasionally latches up holding DIR high with an
    //     illegal linestate.  No register write gets out of that state -- the
    //     only recovery is a RESETB pulse;
    //   * their bus was 2.5 V/3.3 V insensitive; the fix was exactly this.
    // So: 1 ms low pulse at power-up, and the same pulse whenever DIR has been
    // high without a single low cycle for 200 ms (never legitimate: an idle
    // full-speed bus only has short RxCmd bursts).
    localparam [17:0] RST_LOW_CLKS = 18'd27000;        // 1 ms at 27 MHz
    localparam [23:0] DIR_STUCK    = 24'd5400000;      // 200 ms at 27 MHz

    reg        phy_rst_n_r = 1'b0;
    reg [17:0] rst_low_cnt = 18'd0;
    reg [23:0] dir_hi_cnt  = 24'd0;
    reg        dir_s1      = 1'b0;
    reg        dir_s2      = 1'b0;
    reg        ser_act_s1  = 1'b0;
    reg        ser_act_s2  = 1'b0;

    always @(posedge clk_27 or negedge rst_n)
        if (!rst_n) begin
            phy_rst_n_r <= 1'b0;
            rst_low_cnt <= 18'd0;
            dir_hi_cnt  <= 24'd0;
            dir_s1      <= 1'b0;
            dir_s2      <= 1'b0;
            ser_act_s1  <= 1'b0;
            ser_act_s2  <= 1'b0;
        end else begin
            dir_s1 <= ulpi_dir;
            dir_s2 <= dir_s1;
            ser_act_s1 <= ser_active;
            ser_act_s2 <= ser_act_s1;

            if (!phy_rst_n_r) begin
                // keep RESETB asserted for a full millisecond
                dir_hi_cnt <= 24'd0;
                if (rst_low_cnt == RST_LOW_CLKS - 18'd1) begin
                    rst_low_cnt <= 18'd0;
                    phy_rst_n_r <= 1'b1;
                end else begin
                    rst_low_cnt <= rst_low_cnt + 18'd1;
                end
            end else if (dir_s2 && !ser_act_s2) begin
                // ULPI only.  In 6-pin serial mode DIR is expected to stay
                // high, so the stuck-bus recovery must be out of the way.
                if (dir_hi_cnt == DIR_STUCK - 24'd1) begin
                    dir_hi_cnt  <= 24'd0;
                    phy_rst_n_r <= 1'b0;   // PHY latched: pulse RESETB again
                end else begin
                    dir_hi_cnt <= dir_hi_cnt + 24'd1;
                end
            end else begin
                dir_hi_cnt <= 24'd0;
            end
        end

    assign ulpi_rst_n = phy_rst_n_r;

    // usb_host and usb_log live in the ULPI clock domain: bring RESETB over
    // there and use it as their reset.  usb_host waits for its own 200 ms
    // settle before touching the PHY, so every RESETB pulse restarts the whole
    // sequencer from scratch.
    reg phy_rst_s1 = 1'b0;
    reg phy_rst_s2 = 1'b0;
    always @(posedge ulpi_clk_usb or negedge phy_rst_n_r)
        if (!phy_rst_n_r) begin
            phy_rst_s1 <= 1'b0;
            phy_rst_s2 <= 1'b0;
        end else begin
            phy_rst_s1 <= 1'b1;
            phy_rst_s2 <= phy_rst_s1;
        end

    wire usb_rst_n = rst_n & phy_rst_s2;

    // FS_USB=1 host reset: asynchronous assert from usb_rst_n, two-clock
    // synchronous release in the 60 MHz domain, and held asserted until the
    // PHY has entered serial mode (ser_active is synchronous to ulpi_clk_usb).
    reg [1:0] usb_fs_rst_q = 2'b00;
    always @(posedge ulpi_clk_usb or negedge usb_rst_n)
        if (!usb_rst_n) usb_fs_rst_q <= 2'b00;
        else            usb_fs_rst_q <= {usb_fs_rst_q[0], 1'b1};
    wire usb_fs_rst_n = usb_fs_rst_q[1] & ser_active;

    // ------------------------------------------------- USB3317 serial host
    // The ULPI transport never completed a packet on this board: after a few
    // register accesses NXT stopped coming and every TXCMD was aborted (see
    // doc/USB_ULPI_OPEN.md).  Register access right after RESETB does work, so
    // the PHY is configured over ULPI and then switched to 6-pin FS/LS serial
    // mode.  There DATA[0..2] carry tx_enable / tx_data / tx_se0 and DATA[3..6]
    // return interrupt, rx_dp, rx_dm, rx_rcv (datasheet DS00002366A, Table
    // 6-6), which removes the 60 MHz bus timing from the USB path entirely.
    // The old usb_host / usb_sie / ulpi_link stack is kept in the tree but no
    // longer instantiated.
    wire        usb_tx_en;              // link drives DP/DM
    wire        usb_tx_dp, usb_tx_dm;   // levels the link wants
    wire        ser_rx_dp, ser_rx_dm, ser_rx_rcv, ser_irq;
    wire [7:0]  ser_dout;
    wire        ser_oeall;
    wire [2:0]  ser_o;
    wire        ser_oe;
    wire [3:0]  ser_st, ser_err;
    wire [7:0]  ser_nxtcnt;

    usb3317_ser #(.FUNC_CTL(FS_USB ? 8'h45 : 8'h46)) u_ser (
        .clk         (ulpi_clk_usb),
        .rst_n       (usb_rst_n),
        .dir_i       (ulpi_dir),
        .nxt_i       (ulpi_nxt),
        .data_i      (ulpi_data),
        .data_o      (ser_dout),
        .data_oe_all (ser_oeall),
        .ser_o       (ser_o),
        .ser_oe      (ser_oe),
        .stp_o       (ulpi_stp),
        .tx_en       (usb_tx_en),
        .tx_data     (usb_tx_dp),
        .tx_dm       (usb_tx_dm),
        .rx_dp       (ser_rx_dp),
        .rx_dm       (ser_rx_dm),
        .rx_rcv      (ser_rx_rcv),
        .phy_irq     (ser_irq),
        .st          (ser_st),
        .err         (ser_err),
        .ser_active  (ser_active),
        .nxt_cnt     (ser_nxtcnt)
    );

    // per-bit pad direction: the whole byte during the ULPI register writes,
    // DATA[2:0] only once the PHY has left ULPI
    genvar gp;
    generate
        for (gp = 0; gp < 8; gp = gp + 1) begin : g_ulpi_pad
            assign ulpi_data[gp] = ser_oeall                ? ser_dout[gp] :
                                   (ser_oe && (gp < 3))     ? ser_o[gp]   : 1'bz;
        end
    endgenerate

    // ------------------------------------------------------ 12 MHz for HID
    // usb_hid_host is a 12 MHz design; CLKOUT is 60 MHz, so divide by 5.  The
    // result is a real clock net, not a fabric-generated one, so the tool can
    // time the HID core properly.
    CLKDIV u_usbdiv (
        .RESETN (rst_n & phy_rst_n_r),
        .HCLKIN (ulpi_clk),
        .CLKOUT (usb_clk12),
        .CALIB  (1'b1)
    );
    defparam u_usbdiv.DIV_MODE = "5";
    defparam u_usbdiv.GSREN    = "false";

    reg [1:0] usb12_rst = 2'b00;
    always @(posedge usb_clk12 or negedge rst_n)
        if (!rst_n) usb12_rst <= 2'b00;
        else        usb12_rst <= {usb12_rst[0], 1'b1};

    // the HID core only starts once the PHY is in serial mode.  ser_active is
    // a 60 MHz-domain level; it is brought over with a 2FF first, because a
    // metastable level on a reset gate is the one crossing here that could
    // actually disturb usb_hid_host.
    reg [1:0] ser_act_12 = 2'b00;
    always @(posedge usb_clk12 or negedge rst_n)
        if (!rst_n) ser_act_12 <= 2'b00;
        else        ser_act_12 <= {ser_act_12[0], ser_active};

    wire ser_act_sync = ser_act_12[1];
    wire usb12_rst_n  = usb12_rst[1] & ser_act_sync;
    // FS_USB=1 gate: usb_fs_rst_n already includes ser_active, so this mux
    // does not need the 12 MHz synchronizer.
    wire usb_hid_rst_n = FS_USB ? usb_fs_rst_n : usb12_rst_n;

    wire [7:0]  hid_mods, hid_k1, hid_k2, hid_k3, hid_k4;
    wire [63:0] hid_dbg;
    wire        game_x, game_y, game_sel, game_sta;

    // ----------------------------------- NMI for the DivMMC: C7 button + F12
    // esxDOS is entered by NMI: the Z80 fetches $0066, the DivMMC automap
    // fires on that M1 cycle and the vector comes from the esxDOS ROM.
    // Two sources: the dock's second button (C7, active low) and F12 on the
    // USB keyboard.  F12 is deliberately absent from hid_kbd's table, so it
    // never lands in the ZX matrix (no key press in BASIC).
    // Key slots update byte by byte. A held F12 can move between slots;
    // publish only the completed keyboard report to the clk7 synchronizer.
    reg f12_usb = 1'b0;
    always @(posedge usb_hid_clk) begin
        if (!usb_hid_rst_n || !fs_kbd_on)
            f12_usb <= 1'b0;
        else if (fs_kbd_report)
            f12_usb <= (hid_k1 == 8'h45) | (hid_k2 == 8'h45) |
                       (hid_k3 == 8'h45) | (hid_k4 == 8'h45);
    end

    generate if (MULTI) begin : g_keys
        model_select select_model (
            .usb_clk(usb_hid_clk), .usb_rst_n(usb_hid_rst_n),
            .keyboard(fs_kbd_on), .report(fs_kbd_report),
            .k1(hid_k1), .k2(hid_k2), .k3(hid_k3), .k4(hid_k4),
            .clk(video_clk), .rst_n(rst_n), .model(model),
            .halt(model_halt), .switching(switching), .tick128(tick128)
        );
    end else begin : g_fixed
        assign model=0;
        assign model_halt=0;
        assign switching=0;
        assign tick128=0;
    end endgenerate
    // A late calibration after a plain 48K boot must not enable F12.
    reg  [2:0] cal_ff = 3'b000;
    always @(posedge clk7 or negedge machine_n)
        if (!machine_n) cal_ff <= 3'b000;
        else        cal_ff <= {cal_ff[1:0], boot_div & dr_dbg_ddr_ok & trd_done};
    wire ddr_ready = cal_ff[2];

    reg  [1:0]  btn_ff    = 2'b11;      // btn_nmi: active low, idle high
    reg  [1:0]  f12_ff    = 2'b00;
    reg         f12_d     = 1'b0;
    reg  [16:0] btn_dbc   = 17'd0;      // ~20 ms debounce at 3.5 MHz
    reg         btn_dbn   = 1'b0;       // debounced button, 1 = pressed
    reg         btn_dbn_d = 1'b0;
    reg  [3:0]  nmi_hold  = 4'd0;       // one NMI per press, 8 clk7 wide
    // The first 2.4 seconds can still be esxDOS cold init. Start the timer
    // at the 48K keyboard loop instead and saturate after one event.
    reg basic_seen = 1'b0;
    always @(posedge video_clk or negedge machine_n)
        if (!machine_n) basic_seen <= 1'b0;
        else if (opcode_accept && boot_div && !div_map_v && addr == 16'h10B4)
            basic_seen <= 1'b1;
    reg [1:0] basic_sync = 0;
    reg [22:0] auto_cnt = 0;
    wire auto_tick = basic_sync[1] && (auto_cnt == 23'h3FFFFF);

    always @(posedge clk7 or negedge machine_n) begin
        if (!machine_n) begin
            btn_ff <= 2'b11; f12_ff <= 2'b00; f12_d <= 1'b0;
            btn_dbc <= 17'd0; btn_dbn <= 1'b0; btn_dbn_d <= 1'b0;
            nmi_hold <= 4'd0; auto_cnt <= 23'd0; basic_sync <= 0;
        end else begin
            btn_ff <= {btn_ff[0], btn_nmi};
            f12_ff <= {f12_ff[0], f12_usb};
            f12_d  <= f12_ff[1];

            // hold a level for ~20 ms before accepting it (button only)
            if ((~btn_ff[1]) == btn_dbn)
                btn_dbc <= 17'd0;
            else if (btn_dbc == 17'd70000) begin
                btn_dbn <= ~btn_ff[1];
                btn_dbc <= 17'd0;
            end else
                btn_dbc <= btn_dbc + 17'd1;
            btn_dbn_d <= btn_dbn;

            // AUTONOMOUS BRING-UP: the board presses F12 by itself.
            basic_sync <= {basic_sync[0],basic_seen};
            if (AUTO_NMI && basic_sync[1] && ddr_ready && !auto_cnt[22])
                auto_cnt <= auto_cnt + 23'd1;

            // tv80n_sync samples /NMI on the clk7 falling edge, so keep it
            // low for a full clk7 period at least; 8 is comfortable.
            // A press before DDR3 calibration finished is dropped: the overlay
            // would run out of an all-$FF RAM.
            // A press while TR-DOS owns the window is DELIVERED, exactly like
            // the Magic button on a real Beta 128: the TR-DOS ROM carries its
            // own NMI handler ($0066: C3 56 2A = JP $2A56 -> JP $0A1A, push af,
            // R refresh, "DSC" signature check), so the NMI must reach the CPU.
            // The esxDOS stub is kept out of $0066 by the zx_models nmi_fetch
            // gate (`&& !trdos_eff`), not by blocking the request here.
            if (ddr_ready &
                ((btn_dbn & ~btn_dbn_d) | (f12_ff[1] & ~f12_d) |
                 (AUTO_NMI & auto_tick))) begin
                nmi_hold <= 4'd8;
            end
            else if (nmi_hold != 4'd0)
                nmi_hold <= nmi_hold - 4'd1;
        end
    end

    // /NMI is generated from `nmi_hold` alone.  It used to be ORed with
    // trdos_eff, which dropped the pulse on the entry fetch and could swallow a
    // request the CPU had already latched (F12 on the last T-state of JP $3D00).
    // Trimming the pulse is not possible from this side, so the request simply
    // goes through and TR-DOS answers it with its own handler.
    assign nmi_n_cpu = (nmi_hold == 4'd0);

    // Count falling edges of the level presented to TV80. The pulse lasts
    // eight CPU ticks (~62 UART clocks); only one bit crosses to clk_27.
    reg [2:0] nmi_sync = 3'b111;
    reg [3:0] nmi_cnt = 4'd0;
    always @(posedge clk_27 or negedge rst_n) begin
        if (!rst_n) begin
            nmi_sync <= 3'b111;
            nmi_cnt <= 4'd0;
        end else begin
            nmi_sync <= {nmi_sync[1:0], nmi_sampled_n};
            if (nmi_sync[2] && !nmi_sync[1]) nmi_cnt <= nmi_cnt + 4'd1;
        end
    end

    generate
    if (FS_USB) begin : g_usb_fs
        // M9 G1b/G2.2: Full-Speed host on the 60 MHz serial-mode PHY
        // interface.  The PHY is configured as FS host (FUNC_CTL=0x45); reset
        // is held until ser_active is set.  G2.2 enumerates a root hub,
        // drives its ports and a single boot keyboard (LS behind the hub via
        // PRE, or a direct FS keyboard).
        usb_host_hub #(
            .MS_CYCLES            (60000),     // 1 ms @60MHz
            .BUS_RESET_CYCLES     (3000000),   // 50 ms
            .RESET_REC_CYCLES     (600000),    // 10 ms TRSTRCY
            .ADDR_REC_CYCLES      (120000),    // 2 ms after SET_ADDRESS
            .DEBOUNCE_MS          (100),
            .PORT_RESET_MS        (10),
            .SOF_CYCLES           (60000),     // 1 ms
            .POLL_MS              (10),
            .HUB_POLL_MS          (20),
            .CTL_RETRY_MS         (2),
            .FRAME_GUARD_CYCLES   (27000),     // > worst LS transaction
            .QUARANTINE_RETRY_MS  (500),
            .QUARANTINE_TRIES     (2)
        ) u_fs_host (
            .clk            (ulpi_clk_usb),
            .rst            (~usb_fs_rst_n),
            .rx_dp          (ser_rx_dp),
            .rx_dm          (ser_rx_dm),
            .rx_rcv         (ser_rx_rcv),
            .tx_en          (usb_tx_en),
            .tx_dp          (usb_tx_dp),
            .tx_dm          (usb_tx_dm),
            .typ            (hid_typ),
            .kbd_on         (fs_fs_kbd_on),
            .mouse_on       (fs_fs_mouse_on),
            .game_on        (fs_fs_game_on),
            .report         (hid_report),
            .kbd_report     (fs_fs_kbd_report),
            .mouse_report   (fs_fs_mouse_report),
            .conerr         (hid_conerr),
            .key_modifiers  (hid_mods),
            .key1           (hid_k1),
            .key2           (hid_k2),
            .key3           (hid_k3),
            .key4           (hid_k4),
            .mouse_btn      (mouse_btn),
            .mouse_dx       (mouse_dx),
            .mouse_dy       (mouse_dy),
            .game_l         (game_l),
            .game_r         (game_r),
            .game_u         (game_u),
            .game_d         (game_d),
            .game_a         (game_a),
            .game_b         (game_b),
            .game_x         (game_x),
            .game_y         (game_y),
            .game_sel       (game_sel),
            .game_sta       (game_sta),
            .dbg_hid_report (hid_dbg),
            .dbg            (),
            .ok             (),
            .dbg_ctl        (),
            .dbg_sie        (),
            .dbg_link       (),
            .dbg_stage      ()
        );
    end else begin : g_usb_ls
        usb_hid_host u_hidhost (
            .usbclk        (usb_clk12),
            .usbrst_n      (usb12_rst_n),
            .usb_dp        (ser_rx_dp),
            .usb_dm        (ser_rx_dm),
            .usb_oe        (usb_tx_en),
            .usb_dp_o      (usb_tx_dp),
            .usb_dm_o      (usb_tx_dm),
            .typ           (hid_typ),
            .report        (hid_report),
            .conerr        (hid_conerr),
            .key_modifiers (hid_mods),
            .key1          (hid_k1),
            .key2          (hid_k2),
            .key3          (hid_k3),
            .key4          (hid_k4),
            .mouse_btn     (mouse_btn),
            .mouse_dx      (mouse_dx),
            .mouse_dy      (mouse_dy),
            .game_l        (game_l),
            .game_r        (game_r),
            .game_u        (game_u),
            .game_d        (game_d),
            .game_a        (game_a),
            .game_b        (game_b),
            .game_x        (game_x),
            .game_y        (game_y),
            .game_sel      (game_sel),
            .game_sta      (game_sta),
            .dbg_hid_report(hid_dbg)
        );
    end
    endgenerate

    hid_bridge u_hid_bridge (
        .clk          (usb_hid_clk),
        .rst          (~usb_hid_rst_n),
        .report       (fs_kbd_report),
        .mods         (hid_mods),
        .k1           (hid_k1),
        .k2           (hid_k2),
        .k3           (hid_k3),
        .k4           (hid_k4),
        .typ          ({1'b0, fs_kbd_on}),
        .hid_mask     (hid_mask),
        .hid_mask_v   (hid_mask_v),
        .hid_mask_ack (hid_mask_ack)
    );

    // ------------------------------------------------ Kempston mouse CDC
    // mouse_dx/dy are cleared by usb_hid_host after each report, so the
    // counters are accumulated here and the 24-bit state crosses on the same
    // toggle handshake as the key mask.  X grows to the right, Y grows
    // upwards (Kempston), while HID dy is positive downwards: subtract it.
    // Same power-up values as the video-domain copies: the first report must
    // continue the absolute counter, not snap it back to the HID origin.
    reg signed [8:0] macc_x = 9'sd31, macc_y = 9'sd85;
    reg [2:0] mbtn = 3'd0;
    reg [23:0] mouse_src = 24'd0;
    reg mouse_tog = 1'b0;
    always @(posedge usb_hid_clk or negedge rst_n) begin
        if (!rst_n) begin
            macc_x <= 9'sd31; macc_y <= 9'sd85;
            mbtn <= 3'd0; mouse_tog <= 1'b0;
        end else if (fs_mouse_report) begin
            macc_x <= macc_x + mouse_dx;
            macc_y <= macc_y - mouse_dy;
            mbtn   <= mouse_btn[2:0];
            mouse_tog <= ~mouse_tog;
        end
    end
    always @* mouse_src = {macc_x[7:0], macc_y[7:0], mbtn, 5'b00000};

    wire        mouse_src_ack;
    wire [23:0] mouse_dst;
    wire        mouse_dst_tog;
    cdc_mask #(.WIDTH(24)) u_mouse_cdc (
        .rst      (~rst_n),
        .clk_src  (usb_hid_clk),
        .src_data (mouse_src),
        .src_tog  (mouse_tog),
        .src_ack  (mouse_src_ack),
        .clk_dst  (video_clk),
        .dst_data (mouse_dst),
        .dst_tog  (mouse_dst_tog)
    );

    reg mouse_dst_d = 1'b0;
    // The absolute counters are the interface's own state: they survive a
    // machine reset (model switch), exactly as macc_* in the USB domain,
    // which only sees rst_n.  Tying this block to rst_n_sync would re-seed
    // ms_* to 31/85 on every F1/F2/F3 while macc_* keeps its position, and
    // the next report would then hand the fresh driver a large jump.
    always @(posedge video_clk or negedge rst_s2)
        if (!rst_s2) begin
            ms_x <= 8'd31; ms_y <= 8'd85; ms_btn <= 3'd0;
            mouse_dst_d <= 1'b0;
        end else begin
            mouse_dst_d <= mouse_dst_tog;
            if (mouse_dst_tog != mouse_dst_d) begin
                ms_x <= mouse_dst[23:16];
                ms_y <= mouse_dst[15:8];
                ms_btn <= mouse_dst[7:5];
            end
            // do not leave a button stuck after unplug
            if (!m_on_s2) ms_btn <= 3'd0;
        end

    // ------------------------------------------------------- bring-up log
    // One ASCII line every 250 ms on the dock UART (COM port on the PC).
    // The probe supplies one edge pulse per port-$FE access plus coherent
    // toggle+data words; nothing here samples a bus across the clock domains.
    wire ser_txd;
    wire stat_txd;

    ser_log #(
        .DIV    (FS_USB ? 521 : 104),
        .MS_CLK (FS_USB ? 60000 : 12000)
    ) u_log (
        .clk        (FS_USB ? ulpi_clk_usb : usb_clk12),
        // NOT gated by ser_active: if the bring-up fails this log is the only
        // way to see why, so it has to run before the PHY is in serial mode.
        .rst        (FS_USB ? ~usb_rst_n : ~usb12_rst[1]),
        .st         (ser_st),
        .err        (ser_err),
        .ser_active (FS_USB ? ser_active : ser_act_sync),
        .nxt_cnt    (ser_nxtcnt),
        .typ        (hid_typ),
        .conerr     (hid_conerr),
        .rx_dp      (ser_rx_dp),
        .rx_dm      (ser_rx_dm),
        .report     (hid_report),
        .keys       (hid_mask),
        .vid_mask   (probe_mask),
        .fe_rd      (pfe_ev),
        .fe_row     (probe_rows),
        .fe_key     (probe_key),
        .fe_col     (probe_col),
        .pins_low   (probe_plow),
        .fe_any     (probe_seen),
        .txd        (ser_txd)
    );

    // ------------------------------------------------ bring-up log (27 MHz)
    // ser_log above lives in the usb_clk12 domain, so it is dead whenever the
    // PHY stops CLKOUT -- exactly the failure that looks like "no keyboard and
    // no log".  stat_log runs on the always-on 27 MHz oscillator and sends a
    // binary frame; DBG_STAT=1 routes it to the dock UART instead.
    // ~21.8 ms square wave from the 12 MHz domain: any edge proves the PHY
    // clock (and therefore the whole USB link) is running.
    reg [21:0] beat_div = 22'd0;
    always @(posedge usb_clk12 or negedge usb12_rst[1])
        if (!usb12_rst[1]) beat_div <= 22'd0;
        else               beat_div <= beat_div + 22'd1;
    wire usb_beat = beat_div[19];

    // ---- boot-stage / first-NMI sticky flags ----------------------------
    // One hardware run has to answer one question: did the esxDOS cold init
    // ($0101) ever run, or does the first F12 jump into uninitialised DDR3?
    // Everything here latches once and holds until a board reset, so a short
    // overlay burst cannot be missed by the 10 ms telemetry sampling.
    // ---------------------------------------------------------- sticky flags
    // Opcode landmarks use the TV80 data acceptance edge, after WAIT.
    reg        boot_0101 = 1'b0;       // M1 fetch at $0101, overlay open
    reg        boot_013b = 1'b0;       // bank-clear loop of the cold init
    reg        nmi_0066d = 1'b0;       // NMI vector $0066 from the OVERLAY ROM
    reg        nmi_0066r = 1'b0;       // NMI vector $0066 from the ZX ROM
    reg        fetch_0068 = 1'b0;      // handler entry after the $0066 vector
    reg        fetch_3415 = 1'b0;      // M1 fetch at $3415 in the DDR window
    reg        exit_1ff  = 1'b0;       // M1 fetch at $1FF8-$1FFF (overlay exit)

    // ---- what brings the CPU back to $0101 (image zx_auto7) --------------
    // Measured on zx_auto6: the init re-enters $0101 every ~11.7 frames
    // (117 ms = the $0107 delay loop at the measured 3.93 MHz), and it never
    // fetches $012A.  So each pass ends in the "RAM already initialised"
    // short path ($0122) and something jumps back to the reset vector.
    //   pred_0101 : the M1 fetch IMMEDIATELY BEFORE the $0101 fetch.  $0004
    //               means the overlay's "LD SP,$5E00 / JP $0101" ran (the
    //               $1FF8-$1FFF exit did not leave the overlay closed), a
    //               $39xx-$3Cxx value means "JP $0101" inside the RAM core.
    //   d_3b1d    : the byte the CPU reads at $3B1D.  $AA selects the short
    //               path; anything else sends it to the full init at $012A.
    //   flags2    : which landmarks of the hand-off were reached at all.
    reg [15:0] prev_m1    = 16'h0000;   // previous M1 fetch address
    reg [15:0] pred_0101  = 16'h0000;   // ... before the last $0101 fetch
    reg [7:0]  pass_cnt   = 8'd0;       // M1 fetches at $0101 (init passes)
    // The marker at $3B1D is served out of the DDR3 line cache: the first
    // ~nMREQ & ~nRD sample is taken while wait_n still holds the CPU and the
    // byte has not arrived (zx_auto7 read 00 there).  Keep overwriting for
    // as long as the read lasts, so the latched value is the one the CPU got.
    reg [7:0]  d_3b1d     = 8'h00;      // byte read from $3B1D
    reg        d_3b1d_act = 1'b0;       // that read is in progress
    reg        d_3b1d_set = 1'b0;

    reg        hit_0000 = 1'b0;         // M1 fetch at $0000 (reset vector)
    reg        hit_0001 = 1'b0;         // M1 fetch at $0001
    reg        hit_0122 = 1'b0;         // M1 fetch at $0122 (marker == $AA)
    reg        hit_012a = 1'b0;         // M1 fetch at $012A (full init)
    reg        hit_013b = 1'b0;         // M1 fetch at $013B (bank clear loop)
    reg        hit_016c = 1'b0;         // M1 fetch at $016D (LD ($3B1D),$AA)
    reg        hit_0196 = 1'b0;         // M1 fetch at $0196 (system vars done)
    reg        hit_0ca2 = 1'b0;         // M1 fetch at $0CA2 (hook install call)
    reg        hit_046a = 1'b0;         // M1 fetch at $046A (init tail call)
    reg        hit_0261 = 1'b0;         // M1 fetch at $0261 (space-key path)
    reg        hit_394c = 1'b0;         // M1 fetch at $394C (RAM-resident core)
    reg        hit_11cb = 1'b0;         // M1 fetch at $11CB (48K ROM boot)
    reg        hit_1ffb = 1'b0;         // M1 fetch at $1FF8-$1FFF (exit window)
    reg        stk_seen = 1'b0;         // write to $5D00-$5DFF (stack)
    reg        mapram_seen = 1'b0;      // $E3 written with bit 6 (mapram) set

    // ---- boot-path telemetry (zx_auto15) ---------------------------------
    // The frame now answers two questions that the auto13/14 derail left open:
    //   * which byte the CPU actually got at the FIRST $0038 fetch (carried in
    //     the low nibble of the status byte).  $xF -> the 48K ROM served the
    //     vector (the DivMMC "one fetch lag" works); $1 -> the overlay served
    //     it (`JR $001F` -> `EI;RET`), which leaves the overlay mapped and
    //     replaces the 48K ISR mid-run -- this is the derail;
    //   * which M1 fetch of a DivMMC entry point opened the overlay again
    //     after the cold init had closed it (`mt_addr`, $FFFF = none yet).
    //     That is the address that armed mapcond: $0000 means the 48K ROM
    //     restarted, $0038 an IM1, $04C6/$0562/$3Dxx something else.
    reg [7:0]  first38    = 8'h00;      // byte the CPU read at the first $0038
    reg        first38_v  = 1'b0;
    reg [15:0] mt_addr    = 16'hFFFF;   // 1st entry-point fetch with overlay off
    reg        mt_seen    = 1'b0;

    // The overlay turning off is only visible for a couple of fetches, so the
    // 10 ms sampler would miss it: latch "was on, then went off" here.
    reg        map_on_seen  = 1'b0;
    reg        map_before_cycle = 1'b0;
    always @(posedge video_clk or negedge rst_n)
        if (!rst_n) map_before_cycle <= 0;
        else if (nMREQ) map_before_cycle <= div_map_v;
    reg        map_off_seen = 1'b0;
    always @(posedge video_clk or negedge rst_n)
        if (!rst_n) begin
            map_on_seen  <= 1'b0;
            map_off_seen <= 1'b0;
        end else begin
            if (div_map_v)      map_on_seen  <= 1'b1;
            else if (map_on_seen) map_off_seen <= 1'b1;
        end

    // $EB bookkeeping: I/O cycles keep /MREQ high, so io_rd/io_wr (M1-gated)
    // are the strobes.  io_rd is only high outside an M1 fetch (m1_n high),
    // which is exactly the IN ($EB) cycle.
    reg [7:0]  spi_bytes = 8'd0;
    reg [7:0]  spi_dat   = 8'hFF;
    reg        eb_act_d  = 1'b0;
    reg        eb_rd_d   = 1'b0;
    wire       eb_rd     = io_rd & (addr[7:0] == 8'hEB);
    wire       eb_act    = (io_rd | io_wr) & (addr[7:0] == 8'hEB);
    reg nmi_seen = 0, spi_after = 0, spi_rx = 0, spi_boot = 0;
    reg [7:0] nmi_byte = 0;
    reg got_3df9 = 0;

    always @(posedge video_clk or negedge rst_n) begin
        if (!rst_n) begin
            boot_0101 <= 1'b0; boot_013b <= 1'b0;
            nmi_0066d <= 1'b0; nmi_0066r <= 1'b0; fetch_0068 <= 1'b0;
            fetch_3415 <= 1'b0; exit_1ff <= 1'b0;
            prev_m1 <= 16'h0000; pred_0101 <= 16'h0000;
            pass_cnt <= 8'd0;
            d_3b1d <= 8'h00; d_3b1d_act <= 1'b0; d_3b1d_set <= 1'b0;
            hit_0000 <= 1'b0; hit_0001 <= 1'b0; hit_0122 <= 1'b0;
            hit_012a <= 1'b0; hit_013b <= 1'b0; hit_016c <= 1'b0;
            hit_0196 <= 1'b0; hit_0ca2 <= 1'b0; hit_046a <= 1'b0;
            hit_0261 <= 1'b0; hit_394c <= 1'b0; hit_11cb <= 1'b0;
            hit_1ffb <= 1'b0; stk_seen <= 1'b0; mapram_seen <= 1'b0;
            first38 <= 8'h00; first38_v <= 1'b0;
            mt_addr <= 16'hFFFF; mt_seen <= 1'b0;
            spi_bytes <= 8'd0; spi_dat <= 8'hFF;
            eb_act_d <= 1'b0; eb_rd_d <= 1'b0;
            nmi_seen <= 0; spi_after <= 0; spi_rx <= 0; spi_boot <= 0;
            nmi_byte <= 0; got_3df9 <= 0;
        end else begin
            if (!nmi_sampled_n) nmi_seen <= 1;
            if (eb_act && !nmi_seen) spi_boot <= 1;
            if (nmi_seen && eb_act) spi_after <= 1;
            if (nmi_seen && eb_rd && div_dout != 8'hFF) spi_rx <= 1;
            if (nmi_seen && div_map_v && !nMREQ && !nRD && addr == 16'h3DF9)
                got_3df9 <= 1;
            eb_act_d <= eb_act;
            eb_rd_d  <= eb_rd;
            if (eb_act & ~eb_act_d)
                spi_bytes <= spi_bytes + 8'd1;
            if (eb_rd & ~eb_rd_d)
                spi_dat   <= div_dout;

            if (opcode_accept) begin
                if (div_map  && (addr == 16'h0101)) boot_0101 <= 1'b1;
                if (div_map  && (addr == 16'h013B)) boot_013b <= 1'b1;
                if (nmi_seen && addr == 16'h0066 && !nmi_0066d && !nmi_0066r) begin
                    nmi_byte <= di;
                    if (div_map_v) nmi_0066d <= 1'b1;
                    else         nmi_0066r <= 1'b1;
                end
                if (nmi_seen && div_map_v && (addr == 16'h0068)) fetch_0068 <= 1'b1;
                if (div_map  && (addr[15:3] == 13'h03FF)) exit_1ff <= 1'b1;
                if (nmi_seen && div_map_v && (addr == 16'h3415)) fetch_3415 <= 1'b1;
                prev_m1 <= addr;
                if (addr == 16'h0101) pred_0101 <= prev_m1;
                if (addr == 16'h0101) pass_cnt <= pass_cnt + 8'd1;
                if (addr == 16'h0000) hit_0000 <= 1'b1;
                if (addr == 16'h0001) hit_0001 <= 1'b1;
                if (addr == 16'h0122) hit_0122 <= 1'b1;
                if (addr == 16'h012A) hit_012a <= 1'b1;
                if (addr == 16'h013B) hit_013b <= 1'b1;
                if (addr == 16'h016D) hit_016c <= 1'b1;
                if (addr == 16'h0196) hit_0196 <= 1'b1;
                if (addr == 16'h0CA2) hit_0ca2 <= 1'b1;
                if (addr == 16'h046A) hit_046a <= 1'b1;
                if (addr == 16'h0261) hit_0261 <= 1'b1;
                if (addr == 16'h394C) hit_394c <= 1'b1;
                if (addr == 16'h11CB) hit_11cb <= 1'b1;
                if (addr[15:3] == 13'h03FF) hit_1ffb <= 1'b1;
                if (!first38_v && (addr == 16'h0038)) begin
                    first38   <= di;   // data the CPU actually sampled
                    first38_v <= 1'b1;
                end
                // First DivMMC entry-point fetch served while the overlay is
                // closed: that is the fetch whose lagging automap reopens it.
                if (!mt_seen && boot_div && map_off_seen && !map_before_cycle &&
                    (!div_map_v || addr[15:8] == 8'h3D) &&
                    ((addr == 16'h0000) | (addr == 16'h0008) |
                     (addr == 16'h0038) | (addr == 16'h0066) |
                     (addr == 16'h04C6) | (addr == 16'h0562) |
                     (addr[15:8] == 8'h3D))) begin
                    mt_addr <= addr;
                    mt_seen <= 1'b1;
                end
            end

            // The value the CPU actually gets when the init reads the boot
            // marker: $AA sends it into the "already initialised" short path.
            // Overwrite while the read lasts (wait_n holds the CPU until the
            // DDR3 line arrives), freeze on the first clear of ~nMREQ.
            if (~nMREQ & ~nRD & (addr == 16'h3B1D) & ~d_3b1d_set) begin
                d_3b1d     <= di;
                d_3b1d_act <= 1'b1;
            end else if (d_3b1d_act) begin
                d_3b1d_act <= 1'b0;
                d_3b1d_set <= 1'b1;
            end
            if (~nMREQ & ~nWR & (addr[15:8] == 8'h5D)) stk_seen <= 1'b1;
            if (div_mapram) mapram_seen <= 1'b1;
        end
    end

    // Landmarks of the hand-off from the esxDOS init to the BASIC ROM (frame
    // layout zx_auto15).  hit_012a = the full cold init ($012A) ran, which is
    // what a second esxDOS pass after the 48K RAM test looks like.
    wire [7:0] flags2 = {map_off_seen, hit_012a, first38_v, mt_seen,
                         boot_0101, hit_1ffb, mapram_seen, ddr_calib};
    // 0122 marker==$AA short path; 0196/0CA2/046A = tail of the FULL init
    // ($0196 system vars done, $0CA2 RST-hook install, $046A last call);
    // 0000/0001 = reset vector; stack = a write to $5Dxx; 394C = RAM core.
    wire [7:0] flags3 = {hit_0122, hit_0196, hit_0ca2, hit_046a,
                         stk_seen, hit_394c, hit_0001, hit_0000};
    // Low nibble of the status byte: the byte the CPU sampled at the first
    // $0038 fetch.  $F = 48K ROM vector (correct lag), $1 = overlay stub
    // (derail), any other value = something unexpected drove the bus.
    wire [3:0] flags_lo = first38[7:4];

    // Seven diagnostic bytes carried in the stat_log frame (zx_auto11).  The
    // frame's address field is the last M1 fetch address (prev_m1), i.e. the
    // Z80 PC at the last opcode fetch.  auto10 proved the DivMMC RAM window was
    // dead from the first frame on (st_rd_req = st_wr_req = 0, tag_v = 0, reads
    // $FF) while the esxDOS ROM was executing, i.e. div_ram's ddr_ok never
    // went high because the cold wipe never completed.  These bytes expose the
    // DDR side handshake instead of the (always zero) request counters:
    //   [55:48] {ddr_fault, tag_v, bank[5:0]}   div_ram line-cache state
    //   [47:40] {cold_done, pres, calib, dstate[2:0], cmd_rdy, wrdy}
    //   [39:32] mt_addr[15:8]      first entry-point fetch with overlay off
    //   [31:24] mt_addr[7:0]       ($FFFF = none after the cold-init exit)
    //   [23:16] {ddr_ok, cal_v1, cold_ready, st_wr_req[4:0]}
    //   [15:8]  flags2 {mapOff, 012A, first38v, mt_seen, 0101, 1FF8exit,
    //                   mapram, calib}
    //   [7:0]   {4'h8, nmi_cnt} frame signature ($80..$8F)
    // mt_addr replaces the wipe counter in the frame once the wipe is done: the
    // first DivMMC entry-point fetch served with the overlay closed.  $0000
    // means the 48K ROM restarted, $0038 an IM1 arrived before the automap was
    // armed -- exactly what we need to see after the auto13/14 derail.
    // $9x (AUTO_NMI): b4 = first $0066 opcode after NMI; b3 = sticky flags.
    // The diagnostic frame wins over the MULTI model/page byte, otherwise the
    // AUTO_NMI build (which is also MULTI=1) still reports $Bx and the NMI
    // fields never reach the port.
    wire [15:0] nmi_diag = {nmi_byte, nmi_0066r, nmi_0066d, fetch_0068,
                            got_3df9, fetch_3415, spi_boot, spi_after, spi_rx};
    wire [15:0] prog_dbg = AUTO_NMI ? nmi_diag :
                           MULTI ? {5'b10110,disk_valid,model,page_rb} :
                           (ddr_cold_ready ? mt_addr : dr_dbg_prog[15:0]);
    wire [55:0] stat_tele = {dr_stat, dr_dbg_cold, prog_dbg[15:8],
                             prog_dbg[7:0],
                             {dr_dbg_ddr_ok, dr_dbg_cal_v1, ddr_cold_ready,
                              dr_wr_req[4:0]},
                             flags2, {(AUTO_NMI ? 4'h9 : 4'h8), nmi_cnt[3:0]}};

    stat_log u_stat (
        .clk      (clk_27),
        .rst_n    (rst_n),
        .addr     (prev_m1),
        .mreq_n   (nMREQ),
        .map      (DIVMMC_EN ? div_map_v : 1'b0),
        .tmds_lock(tmds_lock),
        .rst_sync (rst_n_sync),
        .flags_lo (flags_lo),
        .usb_beat (usb_beat),
        .hold     (trace_hold),
        .sending  (trace_busy),
        .tele     (stat_tele),
        .txd      (stat_txd)
    );

    // While a trace dump owns the wire both transmitters idle high, so the
    // switch is glitch free: it is taken only once stat_log has finished the
    // frame it was in (hold stops it from starting a new one), and trace_buf
    // waits 64 idle clocks before its first byte.
    assign dbg_txd = DBG_STAT ? ((TRACE && trace_hold && !trace_busy)
                                 ? trace_txd : stat_txd)
                              : ser_txd;


    // ------------------------------------------------------- memory
    wire        render_fetch;
    wire [12:0] render_addr;
    wire [7:0]  render_q;
    wire [2:0]  region_b;              // debug only (used inside zx_mem)

    // ------------------------------------------- DivMMC RAM in DDR3 (M1)
    // 512K (64 x 8K banks, port $E3) through the Gowin DDR3 MIG.  The module
    // keeps a 16-byte line cache in the video_clk domain and hands single
    // bursts to the MIG in the clk_out (~99.6 MHz) domain; see div_ram.v.
    wire        ddr_clk, ddr_calib;
    wire [7:0]  div_ram_q;
    wire [27:0] ddr_app_addr;
    wire [2:0]  ddr_app_cmd;
    wire        ddr_app_cmd_en, ddr_app_cmd_rdy;
    wire [127:0] ddr_app_wdata;
    wire [15:0]  ddr_app_wmask;
    wire        ddr_app_wen, ddr_app_wend, ddr_app_wrdy;
    wire [127:0] ddr_app_rdata;
    wire        ddr_app_rvalid, ddr_app_rend;

    // ---- div_ram diagnostics (video_clk domain) -------------------------
    // Saturating counters of the DDR3-backed DivMMC RAM.  They separate
    // "the CPU never used the window" (SD/boot problem) from "the window
    // was used but DDR3 never answered" (MIG/address problem).
    wire [7:0]  dr_wr_req;             // writes enqueued by the CPU
    wire [7:0]  dr_stat;               // {ddr_fault, tag_v, bank[5:0]}
    wire [7:0]  dr_dbg_cold;           // cold wipe / MIG handshake state
    wire [17:0] dr_dbg_prog;           // wipe line counter {cold_a,1'b0}
    wire        dr_dbg_cal_v1;         // calib in the CPU domain

    // ---- DDR3 clock: 27 MHz -> 398.25 MHz (the Sipeed DDR test PLL).
    // Kept at this level so constraints/zx_primer20k.sdc can name the net.
    wire        memory_clk;
    wire        mem_pll_lock;

    rPLL mem_pll (
        .CLKOUT   (memory_clk),
        .LOCK     (mem_pll_lock),
        .CLKOUTP  (),
        .CLKOUTD  (),
        .CLKOUTD3 (),
        .RESET    (1'b0),
        .RESET_P  (1'b0),
        .CLKIN    (clk_27),
        .CLKFB    (1'b0),
        .FBDSEL   (6'd0),
        .IDSEL    (6'd0),
        .ODSEL    (6'd0),
        .PSDA     (4'd0),
        .DUTYDA   (4'd0),
        .FDLY     (4'd0)
    );

    defparam mem_pll.FCLKIN          = "27";
    defparam mem_pll.DYN_IDIV_SEL    = "false";
    defparam mem_pll.IDIV_SEL        = 3;       // /4 -> PFD 6.75 MHz
    defparam mem_pll.DYN_FBDIV_SEL   = "false";
    defparam mem_pll.FBDIV_SEL       = 58;      // x59 -> 398.25 MHz CLKOUT
    defparam mem_pll.DYN_ODIV_SEL    = "false";
    defparam mem_pll.ODIV_SEL        = 2;       // VCO = 796.5 MHz
    defparam mem_pll.PSDA_SEL        = "0000";
    defparam mem_pll.DYN_DA_EN       = "true";
    defparam mem_pll.DUTYDA_SEL      = "1000";
    defparam mem_pll.CLKOUT_FT_DIR   = 1'b1;
    defparam mem_pll.CLKOUTP_FT_DIR  = 1'b1;
    defparam mem_pll.CLKOUT_DLY_STEP = 0;
    defparam mem_pll.CLKOUTP_DLY_STEP = 0;
    defparam mem_pll.CLKFB_SEL       = "internal";
    defparam mem_pll.CLKOUT_BYPASS   = "false";
    defparam mem_pll.CLKOUTP_BYPASS  = "false";
    defparam mem_pll.CLKOUTD_BYPASS  = "false";
    defparam mem_pll.DYN_SDIV_SEL    = 2;
    defparam mem_pll.CLKOUTD_SRC     = "CLKOUT";
    defparam mem_pll.CLKOUTD3_SRC    = "CLKOUT";
    defparam mem_pll.DEVICE          = "GW2A-18C";

    wire sys_sel;
    wire [6:0] sys_bank;
    generate if (MULTI) begin : g_models
        zx_models #(.ROMFILE(ROMFILE), .COMPACT48(COMPACT48),
                    .MULTI(MULTI), .TRDOS(TRDOS && MULTI), .PACK_INSTALL(PACK_INSTALL),
                    .TRD_NMI(TRD_NMI && HAS_TRD && DIVMMC_EN)) memory (
            .opcode_accept(opcode_accept),
            .clk(video_clk), .rst_n(rst_n_sync), .model(model),
            .dpage(dpage),
            .addr(addr), .tstate2(tstate2), .nMREQ(nMREQ), .nWR(nWR),
            // TR-DOS has its own JP at $0066: while it owns the window the
            // esxDOS NMI stub must not replace the byte.
            .nmi_fetch(DIVMMC_EN && boot_div && !m1_n && addr==16'h0066 &&
                       !trdos_eff),
            .din(cpu_dout), .ula_window(ula_window), .off_b(off_b),
            .render_fetch(render_fetch), .render_addr(render_addr),
            .page_wr(page_wr), .page_rb(page_rb),
            .div_map(DIVMMC_EN && div_map_v),
            .div_ramwin(DIVMMC_EN && div_ramwin_v),
            .trdos(trdos_eff),
            .ddr_q(div_ram_q), .mem_q(mem_q), .render_q(render_q),
            .sys_sel(sys_sel), .sys_bank(sys_bank)
        );
    end else begin : g_48
    assign sys_sel=0;
    assign sys_bank=0;
    zx_mem #(.ROMFILE(ROMFILE)) u_mem (
        .clk          (video_clk),
        .rst_n        (rst_n_sync),
        .addr         (addr),
        .tstate2      (tstate2),
        .nMREQ        (nMREQ),
        .nWR          (nWR),
        .din          (cpu_dout),
        .ula_window   (ula_window),
        .off_b        (off_b),
        .render_fetch (render_fetch),
        .render_addr  (render_addr),
        .region_b     (region_b),
        .page_wr      (page_wr),
        .page_din     (cpu_dout),
        .page_rb      (page_rb),
        .divmmc_map   (DIVMMC_EN ? div_map_v : 1'b0),
        .div_ramwin   (DIVMMC_EN ? div_ramwin_v : 1'b0),
        .div_ram_q    (div_ram_q),
        .mem_q        (mem_q),
        .render_q     (render_q)
    );

    end endgenerate

    // The cold wipe covers the ZX banks only in a MULTI build: a 48K+DivMMC
    // build never addresses DDR3 banks 64..191 (div_ram ties sys_hit low when
    // MULTI=0), so wiping them would just add ~1.3 ms to the cold start and
    // wrap the 16-bit {cold_a,1'b0} progress field of the telemetry frame.
    // Simulation only. GS_CPU_SIM requires the bench to preload BIOS in DDR.
`ifdef GS_SERVICE_SIM
    localparam GS_EN = 1'b1;
`elsif GS_HW_SIM
    // Simulation-only switch: define GS_HW_SIM to elaborate the hardware
    // loader branch below without editing the file or running the board
    // preparation script (the FPGA build gets GS_EN=1 from
    // board/prepare_models.py --gs instead).
    localparam GS_EN = 1'b1;
`else
    // Hardware GS build: board/prepare_models.py --gs writes 1'b1 here.
    localparam GS_EN = 1'b0;
`endif
    wire ram_valid, ram_ready, ram_write, ram_done;
    wire [10:0] ram_bank;
    wire [8:0] ram_line;
    wire [127:0] ram_wdata, ram_rdata;

    // General Sound DAC outputs: bipolar and centred, so the mixer adds them
    // after its DC blocker.  Both stay 0 unless the GS CPU is built in
    // (prepare_models.py --gs), so a build without it keeps the classic mix.
    // Unity gain: a full-volume GS pair (two channels x -128..127 x 63 =
    // -16128..16002) maps to -32256..32004, i.e. near the 16-bit full scale, so
    // a module plays as loud as on a PC tracker.  With AY/beeper also sounding
    // the mixer clips cleanly on the rails (audio_mix/tsfm_mix saturate).  This
    // shift is the single gain constant to tune on hardware.
    wire signed [14:0] gs_left, gs_right;
    wire signed [15:0] gs_l = $signed({{1{gs_left[14]}}, gs_left}) <<< 1;
    wire signed [15:0] gs_r = $signed({{1{gs_right[14]}}, gs_right}) <<< 1;

    generate if (GS_EN) begin : g_gs
        wire stall, error, bridge_idle;
        wire [7:0] dout;
`ifdef GS_CPU_SIM
        // The bench preloads the BIOS into the DDR model itself, so the GS CPU
        // runs from reset and no preload client is built here.
        wire req, write;
        wire [20:0] offset;
        wire [7:0] din;
        assign gs_host_sel = (addr[7:0]==8'hbb || addr[7:0]==8'hb3);
        assign gs_pre_sel=1'b0;
        assign gs_pre_data=8'hff;
        gs_cpu sound(.clk(video_clk),.rst_n(cpu_rst_n && !dr_stat[7]),
            .host_wr(gs_host_sel && io_wr),
            .host_rd(gs_host_sel && io_rd),
            .host_a3(addr[3]),.host_din(cpu_dout),.host_dout(gs_host_data),
            .req(req),.wr(write),.addr(offset),.wdata(din),.rdata(dout),
            .stall(stall),.left(gs_left),.right(gs_right));
`elsif GS_SERVICE_SIM
        // The bench drives the bridge itself, without a GS CPU.
        assign gs_host_sel=0;
        assign gs_host_data=8'hff;
        assign gs_pre_sel=1'b0;
        assign gs_pre_data=8'hff;
        assign gs_left=15'sd0;
        assign gs_right=15'sd0;
        reg req=0, write=0;
        reg [20:0] offset=0;
        reg [7:0] din=0;
`else
        // FPGA build (and its GS_HW_SIM twin).  The GS CPU stays in reset
        // until the ZX side has streamed the 32 KiB BIOS into page 0 through
        // $BF/$B7 (board/gs_load.asm); until then the bridge serves the
        // loader.  bios_ok lives in gs_load and is not cleared by rst_n: the
        // DDR copy survives a ZX reset, so the GS does not need a reload.
        wire bios_ok;
        wire [20:0] cpu_addr, ld_addr;
        wire [7:0] cpu_wdata, ld_wdata, ld_status;
        wire cpu_req, cpu_wr, ld_req;
        wire req, write;
        wire [20:0] offset;
        wire [7:0] din;
        // One owner per bridge request.  bios_ok alone cannot select the
        // payload: a $51 that lands while the GS CPU is waiting for a read
        // miss drops cpu_req (the CPU reset is part of $51), and the bridge
        // would finish somebody else's fetch with the loader's payload.  The
        // bridge latches its own copy of the payload (rtl/gs_service.v), and
        // ld_own additionally keeps the loader out until the bridge is idle,
        // so no byte is ever counted without reaching the DDR.
        reg ld_own;
        assign gs_host_sel = (addr[7:0]==8'hbb || addr[7:0]==8'hb3);
        // $BF/$B7 fall inside the Beta 128 port mask (&addr[4:0], track
        // register in rtl/vg93.v:131).  The loader must not shadow them while
        // a TR-DOS overlay is active -- same rule as kemp_sel and the SAA1099.
        assign gs_pre_sel = !trdos_eff && ((addr[7:0] == 8'hbf) || (addr[7:0] == 8'hb7));
        assign gs_pre_data = ld_status;
        gs_cpu sound(.clk(video_clk),.rst_n(cpu_rst_n && !dr_stat[7] && bios_ok),
            .host_wr(gs_host_sel && io_wr),
            .host_rd(gs_host_sel && io_rd),
            .host_a3(addr[3]),.host_din(cpu_dout),.host_dout(gs_host_data),
            .req(cpu_req),.wr(cpu_wr),.addr(cpu_addr),.wdata(cpu_wdata),
            .rdata(dout),.stall(stall || ld_own),.left(gs_left),.right(gs_right));
        // !ld_own is folded into gs_wait: while the bridge serves the CPU the
        // loader must not treat "no wait" as "my byte landed" and advance
        // count.  gs_error is gated the same way: it belongs to the owner.
        gs_load loader(.clk(video_clk),.rst_n(rst_n_sync),
            .cmd_sel(io_wr && !trdos_eff && addr[7:0] == 8'hbf),.cmd(cpu_dout),
            .data_sel(io_wr && !trdos_eff && addr[7:0] == 8'hb7),.din(cpu_dout),
            .gs_wait(stall || !ld_own),.gs_error(error && ld_own),
            .req(ld_req),.addr(ld_addr),.wdata(ld_wdata),
            .status(ld_status),.bios_ok(bios_ok));
        always @(posedge video_clk or negedge rst_n_sync)
            if (!rst_n_sync) ld_own <= 1'b0;
            else if (!req && bridge_idle) ld_own <= ld_req;
        assign req    = ld_own ? ld_req   : cpu_req;
        assign write  = ld_own ? 1'b1     : cpu_wr;
        assign offset = ld_own ? ld_addr  : cpu_addr;
        assign din    = ld_own ? ld_wdata : cpu_wdata;
`endif
        gs_service bridge(.clk(video_clk),.rst_n(rst_n_sync),.ddr_fault(dr_stat[7]),
            .gs_req(req),.gs_write(write),.gs_addr(offset),.gs_din(din),
            .gs_wait(stall),.gs_error(error),.gs_dout(dout),
            .gs_idle(bridge_idle),
            .tr_valid(svc_valid),.tr_ready(svc_ready),.tr_write(svc_write),
            .tr_bank(svc_bank),.tr_line(svc_line),.tr_wdata(svc_wdata),
            .tr_done(svc_done),.tr_rdata(svc_rdata),
            .svc_valid(ram_valid),.svc_ready(ram_ready),.svc_write(ram_write),
            .svc_bank(ram_bank),.svc_line(ram_line),.svc_wdata(ram_wdata),
            .svc_done(ram_done),.svc_rdata(ram_rdata));
    end else begin : g_direct_service
        assign gs_host_sel=0;
        assign gs_host_data=8'hff;
        assign gs_pre_sel=1'b0;
        assign gs_pre_data=8'hff;
        assign gs_left=15'sd0;
        assign gs_right=15'sd0;
        assign ram_valid=svc_valid;
        assign ram_write=svc_write;
        assign ram_bank=svc_bank;
        assign ram_line=svc_line;
        assign ram_wdata=svc_wdata;
        assign svc_ready=ram_ready;
        assign svc_done=ram_done;
        assign svc_rdata=ram_rdata;
    end endgenerate
    // ------------------------------------------------- trace ring (M3)
    // Banks 192..255 only, so it cannot collide with the DivMMC (0..63), the
    // ZX RAM (64..191), the .TRD slots (256..415) or the GS image (416..511).
    generate if (TRACE) begin : g_trace
        reg nmi_s_d;
        always @(posedge video_clk or negedge rst_n_sync)
            if (!rst_n_sync) nmi_s_d <= 1'b1;
            else             nmi_s_d <= nmi_sampled_n;
        wire nmi_evt = nmi_s_d & ~nmi_sampled_n;   // one pulse per NMI

        // The CPU releases /WAIT before it accepts the opcode, so the level at
        // opcode_accept is almost always high and the record would always show
        // WAIT=0.  Latch instead whether /WAIT was ever low since the previous
        // accepted M1, and hand that to the tracer.
        reg wait_seen;
        always @(posedge video_clk or negedge rst_n_sync)
            if (!rst_n_sync)        wait_seen <= 1'b0;
            else if (opcode_accept) wait_seen <= 1'b0;
            else if (!wait_n)       wait_seen <= 1'b1;
        wire wait_any = wait_seen | ~wait_n;

        trace_buf #(.RING_LINES(16'd32768), .DUMP_LINES(16'd2048),
                    .UART_DIV(219)) u_trace (
            .clk       (video_clk),
            .rst_n     (rst_n_sync),
            .m1        (opcode_accept),
            .pc        (addr),
            .op        (di),
            .page      (page_rb),
            .bank      ({sys_sel, div_mapram, div_bank}),
            .ctx       ({div_conmem, div_automap, trdos_eff, div_map_v}),
            .wait_now  (wait_any),
            .int_req   (~nINT),
            .nmi       (nmi_evt),
            .start     (trace_start),
            .stop      (trace_stop),
            .dump_req  (trace_dump),
            .full      (trace_full),
            .active    (trace_active),
            .dumping   (trace_dumping),
            .lost      (trace_lost),
            .full_mode (trace_full_mode),
            .tx_hold   (trace_hold),
            .txd       (trace_txd),
            .stat_busy (trace_busy),
            .ddr_fault (dr_stat[7]),
            .tr_valid  (tr_valid),
            .tr_ready  (tr_ready),
            .tr_write  (tr_write),
            .tr_line   (tr_line),
            .tr_wdata  (tr_wdata),
            .tr_done   (tr_done),
            .tr_rdata  (tr_rdata)
        );
    end else begin : g_no_trace
        assign trace_active  = 1'b0;
        assign trace_dumping = 1'b0;
        assign trace_lost    = 1'b0;
        assign trace_full_mode = 1'b0;
        assign trace_hold    = 1'b0;
        assign trace_txd     = 1'b1;
        assign tr_valid      = 1'b0;
        assign tr_write      = 1'b1;
        assign tr_line       = 15'd0;
        assign tr_wdata      = 128'd0;
    end endgenerate

    div_ram #(.MULTI(MULTI), .SVC_EN(HAS_TRD || GS_EN), .GS_EN(GS_EN),
              .TRACE_EN(TRACE_EN),
              .COLD_LAST(TRACE_EN ? 17'd131071 :
                         (MULTI ? 17'd98303 : 17'd32767))) u_div_ram (
        .sys_sel     (sys_sel && cpu_rst_n),
        .sys_bank    (sys_bank),
        .clk         (video_clk),
        .rst_n       (rst_n_sync),
        .sel         (DIVMMC_EN ? div_map_v : 1'b0),
        .mapram      (DIVMMC_EN ? (div_mapram_v & ~div_conmem_v) : 1'b0),
        .addr        (addr),
        .bank        (div_bank),
        .nMREQ       (nMREQ),
        .nRD         (nRD),
        .nWR         (nWR),
        .din         (cpu_dout),
        .q           (div_ram_q),
        .wait_n      (div_ram_wait_n),
        .calib       (ddr_calib),
        .cold_ready  (ddr_cold_ready),
        .svc_valid   (ram_valid), .svc_ready (ram_ready), .svc_write (ram_write),
        .svc_bank    (ram_bank), .svc_line (ram_line), .svc_wdata (ram_wdata),
        .svc_done    (ram_done), .svc_rdata (ram_rdata),
        .tr_valid    (tr_valid), .tr_ready (tr_ready), .tr_write (tr_write),
        .tr_line     (tr_line), .tr_wdata (tr_wdata),
        .tr_done     (tr_done), .tr_rdata (tr_rdata),
        .st_wr_req   (dr_wr_req),
        .st_stat     (dr_stat),
        .dbg_cold    (dr_dbg_cold),
        .dbg_prog    (dr_dbg_prog),
        .dbg_ddr_ok  (dr_dbg_ddr_ok),
        .dbg_cal_v1  (dr_dbg_cal_v1),
        .dc          (ddr_clk),
        .dc_rst_n    (machine_n),
        .app_addr    (ddr_app_addr),
        .app_cmd     (ddr_app_cmd),
        .app_cmd_en  (ddr_app_cmd_en),
        .app_cmd_rdy (ddr_app_cmd_rdy),
        .app_wdata   (ddr_app_wdata),
        .app_wmask   (ddr_app_wmask),
        .app_wen     (ddr_app_wen),
        .app_wend    (ddr_app_wend),
        .app_wrdy    (ddr_app_wrdy),
        .app_rdata   (ddr_app_rdata),
        .app_rvalid  (ddr_app_rvalid)
    );

    ddr3_mem u_ddr3 (
        .clk_27      (clk_27),
        .memory_clk  (memory_clk),
        .pll_lock    (mem_pll_lock),
        .rst_n       (machine_n),
        .clk_out     (ddr_clk),
        .calib       (ddr_calib),
        .app_addr    (ddr_app_addr),
        .app_cmd     (ddr_app_cmd),
        .app_cmd_en  (ddr_app_cmd_en),
        .app_cmd_rdy (ddr_app_cmd_rdy),
        .app_wdata   (ddr_app_wdata),
        .app_wmask   (ddr_app_wmask),
        .app_wen     (ddr_app_wen),
        .app_wend    (ddr_app_wend),
        .app_wrdy    (ddr_app_wrdy),
        .app_rdata   (ddr_app_rdata),
        .app_rvalid  (ddr_app_rvalid),
        .app_rend    (ddr_app_rend),
        .ddr_addr    (ddr_addr),
        .ddr_bank    (ddr_bank),
        .ddr_cs      (ddr_cs),
        .ddr_ras     (ddr_ras),
        .ddr_cas     (ddr_cas),
        .ddr_we      (ddr_we),
        .ddr_ck      (ddr_ck),
        .ddr_ck_n    (ddr_ck_n),
        .ddr_cke     (ddr_cke),
        .ddr_odt     (ddr_odt),
        .ddr_reset_n (ddr_reset_n),
        .ddr_dm      (ddr_dm),
        .ddr_dq      (ddr_dq),
        .ddr_dqs     (ddr_dqs),
        .ddr_dqs_n   (ddr_dqs_n)
    );

    // ------------------------------------------------------- renderer
    wire        den, hsync, vsync;
    wire [9:0]  h, v;
    wire [15:0] rgb;                   // {R5,G6,B5}

    render u_render (
        .clk          (video_clk),
        .rst_n        (rst_n_sync),
        .tstate2      (tstate2),
        .ula_window   (ula_window),
        .render_fetch (render_fetch),
        .render_addr  (render_addr),
        .render_q     (render_q),
        .flash        (flash),
        .border       (border),
        .ulp_wr       (ulp_pal_wr),
        .ulp_addr     (ulp_pal_addr),
        .ulp_data     (ulp_pal_data),
        .ulp_mode_wr  (ulp_mode_wr),
        .ulp_mode     (ulp_mode_bit),
        .ulp_rd_q     (ulp_rd_q),
        .ulp_en_out   (ulp_en_out),
        .h            (h),
        .v            (v),
        .den          (den),
        .hsync        (hsync),
        .vsync        (vsync),
        .rgb          (rgb)
    );

    // ------------------------------------------------------ AY-3-8910 (RTL)
    // ZX 128 ports: $FFFD (A15=1, A14=1, A1=0, A0=1) latches the register
    // number, $BFFD (same with A14=0) writes it, and a read of $FFFD returns
    // the selected register (that is the only read the AY drives: BC2 is high
    // for A14=1).  Reading $BFFD is not decoded, as on the real machine.
    // io_wr stays high for the whole IORQ cycle, so strobe once: the shape
    // write toggles reset_req, and a repeated strobe would restart the
    // envelope on every clock.
    wire ay_sel = io_wr & addr[15] & ~addr[1] & addr[0];
    reg  ay_sel_q = 1'b0;
    always @(posedge video_clk) ay_sel_q <= ay_sel;
    wire ay_wr  = ay_sel & ~ay_sel_q;
    wire ay_reg = addr[14];
    assign ay_rd = io_rd & addr[15] & ~addr[1] & addr[0] & addr[14];

    // AY clock: ce_7mn / 4 = 1.75125 MHz, a one-clk enable in this domain.
    reg [1:0] ay_div = 2'd0;
    reg       ce_ay  = 1'b0;
    always @(posedge video_clk) begin
        ce_ay <= 1'b0;
        if (!rst_n_sync) begin
            ay_div <= 2'd0;
        end else if (ce_7mn) begin
            ay_div <= ay_div + 2'd1;
            if (ay_div == 2'd3) ce_ay <= 1'b1;
        end
    end

    // Hardware smoke test: three channels, 440 Hz <-> 880 Hz every 0.5 s.
    // Compile-time only -- with `AY_TEST=0` the module is not instantiated and
    // the AY is driven by the CPU ports again.  Set it to 1 for one build when
    // there is no tape to play a tune from (see rtl/ay_test.v).
    localparam AY_TEST = 1'b0;

    wire       tst_adr;
    wire       tst_dat;
    wire [7:0] tst_din;

    generate
        if (AY_TEST) begin : g_ay_test
            ay_test u_ay_test (
                .clk   (video_clk),
                .rst_n (rst_n_sync),
                .adr   (tst_adr),
                .dat   (tst_dat),
                .din   (tst_din)
            );
        end else begin : g_no_ay_test
            assign tst_adr = 1'b0;
            assign tst_dat = 1'b0;
            assign tst_din = 8'h00;
        end
    endgenerate

    wire signed [15:0] pcm, pcm_r;
    wire [15:0] aud_l, aud_r;
    wire aud_wr;

    // ------------------------------------------------------- SAA1099
    // 8 MHz tick from the 25.2 MHz pixel clock (20 pulses per 63 cycles).
    // $1FF selects the register index, $FF writes the data, enabled by $EF
    // bit 0.  The 8-bit unsigned outputs are added unipolar and scaled to
    // 0..16320, i.e. the same weight the MiST core gives them.
    reg  [6:0] saa_acc;
    reg        saa_ce;
    wire [6:0] saa_acc_n = saa_acc + 7'd20;
    always @(posedge video_clk or negedge rst_n_sync)
        if (!rst_n_sync) begin
            saa_acc <= 7'd0;
            saa_ce  <= 1'b0;
        end else if (saa_acc_n >= 7'd63) begin
            saa_acc <= saa_acc_n - 7'd63;
            saa_ce  <= 1'b1;
        end else begin
            saa_acc <= saa_acc_n;
            saa_ce  <= 1'b0;
        end

    wire [7:0] saa_l, saa_r;
    saa1099 u_saa (
        .clk_sys (video_clk),
        .ce      (saa_ce),
        .rst_n   (rst_n_sync),
        // $FF is the FDC system register while TR-DOS owns the window.
        .cs_n    (~(io_wr & saa_en & (addr[7:0] == 8'hFF) & ~trdos_eff)),
        .a0      (addr[8]),
        .wr_n    (~io_wr),
        .din     (cpu_dout),
        .out_l   (saa_l),
        .out_r   (saa_r)
    );

    // The chip output is a current sink: 0 = silent, 255 = loudest, the same
    // unipolar convention the MiST core mixes.  Scaling by 64 gives 0..16320,
    // a little below the AY's 0..24480; the DC term is removed by the high
    // pass in audio_mix/tsfm_side, so no fixed mid-scale is subtracted here.
    // `saa_en` also mutes it, so `OUT 239,0` really stops the chip instead of
    // leaving the last programmed tone playing behind a closed port.
    wire signed [15:0] saa_sl = saa_en ? {1'b0, saa_l, 6'b000000} : 16'sd0;
    wire signed [15:0] saa_sr = saa_en ? {1'b0, saa_r, 6'b000000} : 16'sd0;
    wire signed [15:0] saa_sm = (saa_sl >>> 1) + (saa_sr >>> 1);

    generate if (TSFM_EN) begin : g_tsfm
        wire signed [15:0] fm0, fm1;
        wire [9:0] psg0, psg1;
        tsfm u_tsfm (
            .clk(video_clk), .rst_n(rst_n_sync), .ce_7mn(ce_7mn),
            .addr_wr(ay_wr & ay_reg), .data_wr(ay_wr & ~ay_reg),
            .din(cpu_dout), .dout(ay_dout),
            .fm0(fm0), .fm1(fm1), .psg0(psg0), .psg1(psg1)
        );
        tsfm_mix u_mix (
            .clk(video_clk), .rst_n(rst_n_sync), .ear(ear),
            .fm0(fm0), .fm1(fm1), .psg0(psg0), .psg1(psg1),
            .left(pcm), .right(pcm_r), .aud_l(aud_l), .aud_r(aud_r),
            .aud_wr(aud_wr), .covox(covox_s),
            .saa_l(saa_sl), .saa_r(saa_sr),
            .gs_l(gs_l), .gs_r(gs_r)
        );
    end else begin : g_classic
    wire [8:0] ay_a, ay_b, ay_c;

    turbosound u_ay (
        .clk     (video_clk),
        .rst_n   (rst_n_sync),
        .ena     (ce_ay),
        .addr_wr (AY_TEST ? tst_adr : (ay_wr &  ay_reg)),
        .data_wr (AY_TEST ? tst_dat : (ay_wr & ~ay_reg)),
        .din     (AY_TEST ? tst_din : cpu_dout),
        .dout    (ay_dout),
        .out_a   (ay_a),
        .out_b   (ay_b),
        .out_c   (ay_c)
    );

    // ------------------------------------------------------------ audio mix
    // Beeper (1 bit) + both AYs, DC-blocked, 48 kHz copy for HDMI.  The GS
    // pair, when built in, adds an independent term to each side.
    audio_mix u_mix (
        .clk    (video_clk),
        .rst_n  (rst_n_sync),
        .ear    (ear),
        .ay_a   (ay_a),
        .ay_b   (ay_b),
        .ay_c   (ay_c),
        .pcm    (pcm),
        .pcm_r  (pcm_r),
        .aud_l  (aud_l),
        .aud_r  (aud_r),
        .aud_wr (aud_wr),
        .covox  (covox_s),
        .saa    (saa_sm),
        .gs_l   (gs_l),
        .gs_r   (gs_r)
    );

    end endgenerate

    i2s_pt8211 u_i2s (
        .clk    (video_clk),
        .rst_n  (rst_n_sync),
        .left   (pcm),
        .right  (pcm_r),
        .io_bck (i2s_bck),
        .io_ws  (i2s_ws),
        .io_din (i2s_din)
    );

    // ------------------------------------------------------- HDMI / DVI TX
    // HDMI_OWN_TX = 1 : own TMDS transmitter with data islands (audio in HDMI).
    // HDMI_OWN_TX = 0 : the encrypted Gowin DVI_TX_Top IP -- video only, kept as
    //                   a rollback if the sink does not like our stream.
    // The renderer already produces the 640x480@60 CEA stream in the video_clk
    // domain, so there is no frame buffer / DDR3 in the path.
    localparam HDMI_OWN_TX = 1'b1;

    generate
        if (HDMI_OWN_TX) begin : g_hdmi
            hdmi_tx u_hdmi (
                .clk        (video_clk),
                .clk_x5     (serial_clk),
                .rst_n      (hdmi4_rst_n),
                .h          (h),
                .v          (v),
                .den        (den),
                .hsync      (hsync),
                .vsync      (vsync),
                .rgb        (rgb),
                .aud_l      (aud_l),
                .aud_r      (aud_r),
                .aud_wr     (aud_wr),
                .tmds_p     (tmds_data_p),
                .tmds_n     (tmds_data_n),
                .tmds_clk_p (tmds_clk_p),
                .tmds_clk_n (tmds_clk_n)
            );
        end else begin : g_dvi
            DVI_TX_Top u_dvi (
                .I_rst_n       (hdmi4_rst_n),
                .I_serial_clk  (serial_clk),
                .I_rgb_clk     (video_clk),
                .I_rgb_vs      (~vsync),
                .I_rgb_hs      (hsync),
                .I_rgb_de      (den),
                .I_rgb_r       ({rgb[15:11], 3'd0}),
                .I_rgb_g       ({rgb[10:5],  2'd0}),
                .I_rgb_b       ({rgb[4:0],   3'd0}),
                .O_tmds_clk_p  (tmds_clk_p),
                .O_tmds_clk_n  (tmds_clk_n),
                .O_tmds_data_p (tmds_data_p),
                .O_tmds_data_n (tmds_data_n)
            );
        end
    endgenerate

    // ------------------------------------------------------- LEDs / PA
    // [3] rst_n_sync  [2] tmds_lock  [1] heartbeat / SD traffic
    // [1] heartbeat / SD traffic: blinks ~0.75 Hz when idle and turns steady
    //     on while the DivMMC shifts bytes to/from the card (see the SD traffic
    //     block below), so "SD is being read right now" is visible without
    //     spending a pin.
    // [0] USB: steady = a HID device (keyboard) was recognised, otherwise the
    //     serial-mode init error count blinks (0 = off, 3 = fast).  Both come
    //     from the 12 MHz domain, so they go through the same 2FF as the rest
    //     of the debug ring: hid_typ takes two bits, the error high nibble two.
    reg [24:0] led_div = 25'd0;
    always @(posedge video_clk)
        if (!rst_n) led_div <= 25'd0;
        else        led_div <= led_div + 25'd1;

    reg [3:0] dbg_s1 = 4'd0, dbg_s2 = 4'd0;
    always @(posedge video_clk) begin
        dbg_s1 <= {ser_err[3:2], hid_typ};
        dbg_s2 <= dbg_s1;
    end

    wire led_usb = (dbg_s2[1:0] != 2'd0) ? 1'b1 :
                   (dbg_s2[3:2] == 2'd3) ? led_div[22] :      // many errors: fast
                   (led_div[24:21] < {2'b00, dbg_s2[3:2]});   // n blinks

    // ------------------------------------------------- SD traffic indicator
    // sd_clk is the SPI bit clock: the gated 3.5 MHz Z80 clock, so it toggles
    // only while the DivMMC shifts a byte (8 pulses per $EB access).  It is
    // sampled here, in the 25.2 MHz video domain: a 3.5 MHz square wave gives
    // ~7 samples per period, plenty to see the edges.  Every detected edge
    // reloads a ~83 ms hold counter, so one byte makes a visible flash and a
    // file load makes the LED glow steadily.  ~sd_cs also counts as activity:
    // if esxDOS selects the card and the SPI clock never runs, the LED shows
    // "selected" instead of staying dark, which separates "no card traffic at
    // all" from "traffic, but the card does not answer".
    //
    // The dock's LED5/LED6 (A13/C13) are not wired to user_led at all: bank 3
    // is declared 1.8 V in constraints/zx_primer20k.cst, and Gowin refuses a
    // LVCMOS25 output there (CT1136: Bank 3 vccio(1.8) vs LVCMOS25).  That
    // declaration is conservative -- the board runs bank 3 at 3.3 V -- but it
    // is what the working bitstream was built and verified with, so it stays.
    // The activity is shown by holding the heartbeat LED on instead: steady
    // light = SD traffic, slow blink = idle.
    reg [2:0] sd_ff = 3'b000;
    always @(posedge video_clk)
        if (!rst_n) sd_ff <= 3'b000;
        else        sd_ff <= {sd_ff[1:0], sd_clk};

    // sd_cs is a level from the clk7 domain: two flops, so a transition that
    // lands on the sampling edge cannot make the counter decision metastable.
    reg [1:0] sd_cs_ff = 2'b11;
    always @(posedge video_clk)
        if (!rst_n) sd_cs_ff <= 2'b11;
        else        sd_cs_ff <= {sd_cs_ff[0], sd_cs};

    wire sd_edge   = sd_ff[2] ^ sd_ff[1];
    wire sd_act_in = sd_edge | ~sd_cs_ff[1];

    reg [20:0] sd_hold = 21'd0;
    always @(posedge video_clk)
        if (!rst_n)                sd_hold <= 21'd0;
        else if (sd_act_in)        sd_hold <= 21'h1FFFFF;
        else if (sd_hold != 21'd0) sd_hold <= sd_hold - 21'd1;

    // 2^21 clocks at 25.2 MHz ~ 83 ms of hold: one $EB byte is a visible
    // flash, a file load keeps the LED lit.  The heartbeat is only restored
    // once the hold counter has fully run out, so a burst of bytes ("selected"
    // without a running clock, or a read in progress) reads as steady light.
    wire led_hb = (sd_hold != 21'd0) ? 1'b1 : led_div[24];

    assign user_led = {rst_n_sync, tmds_lock, led_hb, led_usb};
    assign pa_en    = 1'b1;             // PT8211 HP amp always on (pt8211_top ref)

endmodule
