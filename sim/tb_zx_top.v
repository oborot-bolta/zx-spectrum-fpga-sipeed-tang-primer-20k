// ============================================================================
// tb_zx_top.v -- Icarus bench for the real zx_top (black-box IP stubs)
// ----------------------------------------------------------------------------
// Run from the sim/ directory so that the $readmemh files resolve:
//     iverilog -o zx.vvp blackbox.v ../rtl/*.v ../rtl/cpu/tv80n_sync.v \
//              ../rtl/cpu/tv80/*.v tb_zx_top.v
//     vvp zx.vvp +frames=10
// Options: +frames=N (default 10), +vcd (dump to tb_zx_top.vcd)
//
// What is checked:
//   * M1 opcode trace matches the 48K ROM boot path
//       F3 AF 11 C3 47 3E D3 3E ED 00 00 (ROM 0x0000/0x11CB)
//   * the ULA INT path: an INTA (M1 with /IORQ low) returns $38, and the
//     first interrupt lands on PC=$0038 (IM1 RST 38h)
//   * the floating-bus keyboard: ROM KSCAN sweeps all 8 row masks, and key
//     "F" (row 1, col 3) reads as 0 on D3
//   * renderer timing: 640x480 active pixels, 96-clk hsync, 2-line vsync
//   * video content after CLS: border is white, the display contains black
//     glyph pixels (copyright banner) on white paper
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module tb_zx_top;

  // ------------------------------------------------------------ clock / reset
  reg clk_27 = 1'b0;
  always #50 clk_27 = ~clk_27;          // 10 MHz; rPLL stub passes it through

  reg rst_n = 1'b0;
  initial begin
    rst_n = 1'b0;
    #4000;                               // let the rPLL stub lock (1.5 us)
    rst_n = 1'b1;
  end

  // --------------------------------------------------------------- DUT nets
  wire        tmds_clk_p, tmds_clk_n;
  wire [2:0]  tmds_data_p, tmds_data_n;

  wire [13:0] ddr_addr;
  wire [2:0]  ddr_ba;
  wire        ddr_cs_n, ddr_ras_n, ddr_cas_n, ddr_we_n;
  wire        ddr_ck, ddr_ck_n, ddr_cke, ddr_odt, ddr_reset_n;
  wire [1:0]  ddr_dm;
  wire [15:0] ddr_dq;
  wire [1:0]  ddr_dqs, ddr_dqs_n;

  wire        i2s_bck, i2s_ws, i2s_din, pa_en;
wire        sd_clk, sd_mosi, sd_cs;

  wire [7:0]  kbd_row_n;
  wire [4:0]  kbd_col_n;
  wire [3:0]  user_led;

  // ULPI PHY is not modelled in the ZX bench: no clock at all keeps usb_host
  // idle (it stays in reset), so the USB path costs no simulation time here.
  wire        ulpi_clk = 1'b0;
  wire [7:0]  ulpi_data;
  wire        ulpi_stp, ulpi_rst_n;

  reg  [4:0]  col_drive;
  assign kbd_col_n = col_drive;

`ifdef FASTROM
  // Boot-RAM-test bypass image (0x11DC: JP 0x11EF) for fast bench iteration.
  localparam ROMFILE = "zx48_fast.hex";
`else
  localparam ROMFILE = "zx48.hex";
`endif

  zx_top #(.ROMFILE(ROMFILE), .DIVMMC_EN(1'b0)) dut (
    .clk_27       (clk_27),
    .rst_n        (rst_n),
    .tmds_clk_p   (tmds_clk_p),
    .tmds_clk_n   (tmds_clk_n),
    .tmds_data_p  (tmds_data_p),
    .tmds_data_n  (tmds_data_n),
    .i2s_bck      (i2s_bck),
    .i2s_ws       (i2s_ws),
    .i2s_din      (i2s_din),
    .pa_en        (pa_en),
    .kbd_row_n    (kbd_row_n),
    .kbd_col_n    (kbd_col_n),
    .ulpi_clk     (ulpi_clk),
    .ulpi_data    (ulpi_data),
    .ulpi_dir     (1'b0),
    .ulpi_nxt     (1'b1),
    .ulpi_stp     (ulpi_stp),
    .ulpi_rst_n   (ulpi_rst_n),
    .audio_l      (16'd0),
    .audio_r      (16'd0),
    .sd_clk       (sd_clk),
    .sd_mosi      (sd_mosi),
    .sd_cs        (sd_cs),
    .sd_miso      (1'b1),         // empty slot reads 1s
    .btn_nmi      (1'b1),         // button idle (active low)
    .user_led     (user_led)
  );

  // ------------------------------------------------------- keyboard model
  // Pull-ups are modelled as 1; a key shorts its (low) row to its column.
  // Layout (row*5 + col): r0 CAPS Z X C V | r1 A S D F G | r2 Q W E R T
  //                       r3 1 2 3 4 5  | r4 0 9 8 7 6 | r5 P O I U Y
  //                       r6 ENTER L K J H | r7 SPACE SYM M N B
  reg [39:0] keys = 40'd0;
  integer kr, kc;
  always @* begin
    col_drive = 5'b11111;
    for (kr = 0; kr < 8; kr = kr + 1)
      if (!kbd_row_n[kr])
        for (kc = 0; kc < 5; kc = kc + 1)
          if (keys[kr*5 + kc])
            col_drive[kc] = 1'b0;
  end

  // ------------------------------------------------------------ M1 trace
  localparam integer TRACE_N = 24;
  reg [15:0] m1_addr [0:TRACE_N-1];
  reg [7:0]  m1_data [0:TRACE_N-1];
  integer    m1_cnt   = 0;
  integer    m1_total = 0;
  integer    n_start = 0, n_fill_exit = 0, n_ret_121c = 0;
  integer    c_ce = 0, c_rise = 0, c_fill = 0, c_ver = 0;
  reg [15:0] ring_a [0:31];
  reg [7:0]  ring_d [0:31];
  integer    ring_p = 0;
  integer    inta_cnt = 0;
  reg        inta_di_ok = 1'b1;
  reg        saw_0038   = 1'b0;

  // ROM boot M1 stream (address, opcode)
  reg [15:0] exp_a [0:11];
  reg [7:0]  exp_d [0:11];
  initial begin
    exp_a[0] = 16'h0000; exp_d[0] = 8'hF3;   // DI
    exp_a[1] = 16'h0001; exp_d[1] = 8'hAF;   // XOR A
    exp_a[2] = 16'h0002; exp_d[2] = 8'h11;   // LD DE,nn
    exp_a[3] = 16'h0005; exp_d[3] = 8'hC3;   // JP L11CB
    exp_a[4] = 16'h11CB; exp_d[4] = 8'h47;   // LD B,A
    exp_a[5] = 16'h11CC; exp_d[5] = 8'h3E;   // LD A,7
    exp_a[6] = 16'h11CE; exp_d[6] = 8'hD3;   // OUT ($FE),A
    exp_a[7] = 16'h11D0; exp_d[7] = 8'h3E;   // LD A,$3F
    exp_a[8] = 16'h11D2; exp_d[8] = 8'hED;   // LD I,A
    exp_a[9] = 16'h11D3; exp_d[9] = 8'h47;   // ED prefix second byte (M1)
    exp_a[10]= 16'h11D4; exp_d[10]= 8'h00;   // NOP (x6)
    exp_a[11]= 16'h11D5; exp_d[11]= 8'h00;
  end

  always @(posedge dut.video_clk) begin
    if (dut.u_cpu.rise && dut.tstate2 && dut.u_cpu.mcycle[0]) begin
      m1_total = m1_total + 1;
      if (m1_cnt < TRACE_N) begin
        m1_addr[m1_cnt] = dut.addr;
        m1_data[m1_cnt] = dut.di;
        m1_cnt = m1_cnt + 1;
      end
      // INTA: M1 machine cycle with /IORQ asserted
      if (!dut.u_cpu.i_tv80_core.intcycle_n) begin
        inta_cnt = inta_cnt + 1;
        if (dut.di !== 8'h38) inta_di_ok = 1'b0;
      end
      if (dut.addr == 16'h0038 && dut.di == 8'hF5) saw_0038 = 1'b1;
      ring_a[ring_p] = dut.addr;
      ring_d[ring_p] = dut.di;
      ring_p = (ring_p + 1) & 31;
      if (dut.addr == 16'h0000) n_start = n_start + 1;
      if (dut.addr == 16'h11E2) n_fill_exit = n_fill_exit + 1;
      if (dut.addr == 16'h121C) n_ret_121c = n_ret_121c + 1;
      if (dut.addr == 16'h11DC) c_fill = c_fill + 1;
      if (dut.addr == 16'h11E2) c_ver = c_ver + 1;
    end
    if (dut.ce_7mn)   c_ce   = c_ce + 1;
    if (dut.u_cpu.rise) c_rise = c_rise + 1;
  end

  // --------------------------------------------------- keyboard port monitor
  reg [255:0] masks_seen = 256'd0;
  reg         key_f_seen = 1'b0;

  always @(posedge dut.video_clk)
    if (dut.io_rd && dut.tstate2 && (dut.addr[7:0] == 8'hFE)) begin
      masks_seen[dut.addr[15:8]] = 1'b1;
      // row 1 (mask $FD), column 3 == "F"
      if ((dut.addr[15:8] == 8'hFD) && (dut.di[3] == 1'b0))
        key_f_seen = 1'b1;
    end

  // ------------------------------------------------------------- debug probe
  integer dbg = 0;
  always @(posedge dut.video_clk) begin
    dbg = dbg + 1;
    if ($test$plusargs("dbg") && ((dbg % 50000) == 0))
      $display("DBG %0t: hc=%0d vc=%0d ce=%b clk7=%b rst=%b ts2=%b mcy=%b pc=%04h A=%04h int=%b",
               $time, dut.u_ula.hc, dut.u_ula.vc, dut.ce_7mn, dut.clk7,
               dut.rst_n_sync, dut.tstate2, dut.u_cpu.mcycle,
               dut.u_cpu.i_tv80_core.PC, dut.addr, dut.nINT);
  end

  // ------------------------------------------------------- frame accounting
  localparam integer EXPECT_DEN = 640*480;   // 307200
  localparam integer EXPECT_HS  = 96*525;    // 50400
  localparam integer EXPECT_VS  = 2*800;     // 1600

  integer frame      = 0;
  integer max_frames = 10;
  integer cnt_den = 0, cnt_hs = 0, cnt_vs = 0;
  integer cnt_black = 0, cnt_white = 0, cnt_clk = 0;
  integer cnt_lcd_de = 0;
  integer last_blk = 0, last_wht = 0;
  integer blk_vmin = 9999, blk_vmax = 0;
  integer last_vmin = 0, last_vmax = 0;
  reg     vsync_d = 1'b1;
  reg     i2s_prev = 1'b0;
  integer i2s_edges = 0;
  integer errors = 0;
  integer i, f;

  initial begin
    if (!$value$plusargs("frames=%d", max_frames)) max_frames = 10;
    if ($test$plusargs("vcd")) begin
      $dumpfile("tb_zx_top.vcd");
      $dumpvars(0, tb_zx_top);
    end
  end

  always @(posedge dut.video_clk) begin
    i2s_prev <= i2s_bck;
    if (i2s_bck !== i2s_prev) i2s_edges = i2s_edges + 1;

    // frame boundary = renderer vsync falling edge (active low)
    if (vsync_d && !dut.vsync) begin
      if (frame > 0) begin
        f = frame - 1;
        $display("FRAME %0d: clk=%0d den=%0d lcd_de=%0d hs=%0d vs=%0d blk=%0d wht=%0d border=%h pc=%04h sp=%04h",
                 f, cnt_clk, cnt_den, cnt_lcd_de, cnt_hs, cnt_vs,
                 cnt_black, cnt_white, dut.border,
                 dut.u_cpu.i_tv80_core.PC, dut.u_cpu.i_tv80_core.SP);
        $display("         sysvar: CHARS=%04h,$5C78=%02h  ce=%0d rise=%0d fill=%0d ver=%0d HL=%02h%02h DE=%02h%02h",
                 {dut.g_48.u_mem.g_ram[0].mem[13'h1C37], dut.g_48.u_mem.g_ram[0].mem[13'h1C36]},
                 dut.g_48.u_mem.g_ram[0].mem[13'h1C78],
                 c_ce, c_rise, c_fill, c_ver,
                 dut.u_cpu.i_tv80_core.i_reg.H, dut.u_cpu.i_tv80_core.i_reg.L,
                 dut.u_cpu.i_tv80_core.i_reg.D, dut.u_cpu.i_tv80_core.i_reg.E);
        $display("         ram: R0[4000]=%02h R0[5800]=%02h ATTR_T=%02h  buf bits=%02h attr=%02h sel=%b",
                 dut.g_48.u_mem.g_ram[0].mem[13'h0000],
                 dut.g_48.u_mem.g_ram[0].mem[13'h1800],
                 dut.g_48.u_mem.g_ram[0].mem[13'h1C8F],
                 dut.u_render.bits_buf[{dut.u_render.sel, 5'd0}],
                 dut.u_render.attr_buf[{dut.u_render.sel, 5'd0}],
                 dut.u_render.sel);
        $display("         black rows: v=%0d..%0d (2x picture: banner 400..431)", blk_vmin, blk_vmax);
        if (cnt_clk != 800*525) begin
          $display("  ERROR frame length %0d != %0d", cnt_clk, 800*525);
          errors = errors + 1;
        end
        if (f >= 3) begin
          if (cnt_den != EXPECT_DEN) begin
            $display("  ERROR den=%0d != %0d", cnt_den, EXPECT_DEN);
            errors = errors + 1;
          end
          if (cnt_hs != EXPECT_HS) begin
            $display("  ERROR hsync low=%0d != %0d", cnt_hs, EXPECT_HS);
            errors = errors + 1;
          end
          if (cnt_vs != EXPECT_VS) begin
            $display("  ERROR vsync low=%0d != %0d", cnt_vs, EXPECT_VS);
            errors = errors + 1;
          end
          if (cnt_lcd_de != EXPECT_DEN) begin
            $display("  ERROR lcd_de=%0d != %0d", cnt_lcd_de, EXPECT_DEN);
            errors = errors + 1;
          end
        end
        if (f >= 2 && dut.border !== 4'h7) begin
          $display("  ERROR border=%h, expected 7 (white)", dut.border);
          errors = errors + 1;
        end
      end
      last_blk = cnt_black; last_wht = cnt_white;
      last_vmin = blk_vmin; last_vmax = blk_vmax;
      cnt_clk = 0; cnt_den = 0; cnt_hs = 0; cnt_vs = 0;
      cnt_black = 0; cnt_white = 0; cnt_lcd_de = 0;
      blk_vmin = 9999; blk_vmax = 0;
      c_ce = 0; c_rise = 0; c_fill = 0; c_ver = 0;
      frame = frame + 1;
      // press "F" at the start of frame 6 and hold it
      if (frame == 6) keys[1*5 + 3] = 1'b1;
      if (frame > max_frames) begin
        final_report;
        $finish;
      end
    end
    vsync_d = dut.vsync;

    cnt_clk = cnt_clk + 1;
    if (dut.den) begin
      cnt_den = cnt_den + 1;
      if (dut.rgb == 16'h0000) begin
        cnt_black = cnt_black + 1;
        if (dut.u_render.v < blk_vmin) blk_vmin = dut.u_render.v;
        if (dut.u_render.v > blk_vmax) blk_vmax = dut.u_render.v;
      end
      if (dut.rgb == 16'hCE79) cnt_white = cnt_white + 1;
    end
    if (!dut.hsync) cnt_hs = cnt_hs + 1;
    if (!dut.vsync) cnt_vs = cnt_vs + 1;
    if (dut.den) cnt_lcd_de = cnt_lcd_de + 1;
  end

  // ------------------------------------------------------------ final report
  task final_report;
    begin
      $display("--------------------------------------------------------------");
      $display("SIM end: %0d frames, %0d M1 cycles, INTA=%0d, starts=%0d, filler=%0d, vec=%0d",
               frame-1, m1_total, inta_cnt, n_start, n_fill_exit, n_ret_121c);
      $display("last M1 (ring):");
      for (i = 0; i < 32; i = i + 1)
        $display("  [%0d] %04h %02h", (ring_p + i) & 31,
                 ring_a[(ring_p + i) & 31], ring_d[(ring_p + i) & 31]);
      $display("M1 trace:");
      for (i = 0; i < m1_cnt && i < TRACE_N; i = i + 1)
        $display("  %0d: %04h %02h", i, m1_addr[i], m1_data[i]);

      for (i = 0; i < m1_cnt && i < 12; i = i + 1)
        if (m1_addr[i] !== exp_a[i] || m1_data[i] !== exp_d[i]) begin
          $display("  ERROR M1[%0d]=%04h %02h expected %04h %02h",
                   i, m1_addr[i], m1_data[i], exp_a[i], exp_d[i]);
          errors = errors + 1;
        end

      if (!saw_0038) begin
        $display("  ERROR no M1 fetch at $0038 (IM1 vector)");
        errors = errors + 1;
      end
      if (inta_cnt == 0) begin
        $display("  ERROR no INTA observed (ULA INT path)");
        errors = errors + 1;
      end
      if (!inta_di_ok) begin
        $display("  ERROR INTA data bus was not $38");
        errors = errors + 1;
      end

      if (!masks_seen[8'hFE] || !masks_seen[8'hFD] || !masks_seen[8'hFB] ||
          !masks_seen[8'hF7] || !masks_seen[8'hEF] || !masks_seen[8'hDF] ||
          !masks_seen[8'hBF] || !masks_seen[8'h7F]) begin
        $display("  ERROR KSCAN did not sweep all 8 masks (seen=%b...)",
                 masks_seen[8'h7F]);
        errors = errors + 1;
      end
      if (!key_f_seen) begin
        $display("  ERROR key F (row 1, col 3) was not seen");
        errors = errors + 1;
      end
      // displayed screen (last frame): banner ink on white paper
      if (last_blk < 1000 || last_blk > 10000) begin
        $display("  ERROR last frame black=%0d (expected ~1746 banner pixels)", last_blk);
        errors = errors + 1;
      end
      if (last_vmin < 350 || last_vmax > 460 || last_vmin > last_vmax) begin
        $display("  ERROR black rows v=%0d..%0d (2x banner must sit at 400..431)",
                 last_vmin, last_vmax);
        errors = errors + 1;
      end
      if (last_wht < 200000) begin
        $display("  ERROR last frame white=%0d (CLS/paper path?)", last_wht);
        errors = errors + 1;
      end
      if (i2s_edges < 100) begin
        $display("  ERROR I2S bck not running (%0d edges)", i2s_edges);
        errors = errors + 1;
      end
      if (dut.pa_en !== 1'b1) begin
        $display("  ERROR pa_en != 1");
        errors = errors + 1;
      end

      if (errors == 0) $display("RESULT: PASS");
      else             $display("RESULT: FAIL (%0d errors)", errors);
      $display("--------------------------------------------------------------");
    end
  endtask

endmodule

`default_nettype wire


