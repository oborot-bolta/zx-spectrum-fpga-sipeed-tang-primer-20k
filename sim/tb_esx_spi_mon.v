// ============================================================================
//  tb_esx_spi_mon.v -- does the esxDOS $EB read access ever arrive while the
//  DivMMC is still shifting the byte out?
//
//  divmmc.v aborts the 8-clock burst and reloads the counter whenever ANY
//  access to $EB is seen, including the READ.  The driver sequence is
//      OUT ($EB),A        ; start the transfer
//      IN  A,($EB)        ; collect it
//  so the read is supposed to arrive after the burst.  If it arrives earlier
//  (TV80 is not cycle accurate, contention and wait states shift the phases),
//  the counter is reloaded mid-burst and the last bit(s) never shift:
//  the byte is silently truncated, the SD command/data is corrupt and the
//  card answers garbage -- the classic "SD works, but not reliably".
//
//  This bench runs the real zx_top (real esxDOS 8K boot ROM in the overlay,
//  overlay armed from reset) with MISO tied high (no card, the ROM retries
//  CMD0 forever, so there is a lot of $EB traffic) and reports, for every
//  $EB access pair:
//      * clk7 between the last write access and the first read access
//      * spi_cnt at the moment the read access begins (8 = idle = good)
//      * the MOSI byte and the byte that was actually collected
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module tb_esx_spi_mon;

  reg clk_27 = 1'b0;
  always #50 clk_27 = ~clk_27;

  reg rst_n = 1'b0;
  initial begin
    #4000 rst_n = 1'b1;
  end

  wire        tmds_clk_p, tmds_clk_n;
  wire [2:0]  tmds_data_p, tmds_data_n;
  wire [7:0]  kbd_row_n;
  wire [4:0]  kbd_col_n;
  wire [3:0]  user_led;
  wire        i2s_bck, i2s_ws, i2s_din, pa_en;
  wire        sd_clk, sd_mosi, sd_cs;
  wire [7:0]  ulpi_data;
  wire        ulpi_stp, ulpi_rst_n;

  assign kbd_col_n = 5'b11111;

  zx_top #(.ROMFILE("zx48.hex"), .DIVMMC_EN(1'b1)) dut (
    .clk_27     (clk_27),
    .rst_n      (rst_n),
    .tmds_clk_p (tmds_clk_p),
    .tmds_clk_n (tmds_clk_n),
    .tmds_data_p(tmds_data_p),
    .tmds_data_n(tmds_data_n),
    .i2s_bck    (i2s_bck),
    .i2s_ws     (i2s_ws),
    .i2s_din    (i2s_din),
    .pa_en      (pa_en),
    .kbd_row_n  (kbd_row_n),
    .kbd_col_n  (kbd_col_n),
    .ulpi_clk   (1'b0),
    .ulpi_data  (ulpi_data),
    .ulpi_dir   (1'b0),
    .ulpi_nxt   (1'b1),
    .ulpi_stp   (ulpi_stp),
    .ulpi_rst_n (ulpi_rst_n),
    .audio_l    (16'd0),
    .audio_r    (16'd0),
    .sd_clk     (sd_clk),
    .sd_mosi    (sd_mosi),
    .sd_cs      (sd_cs),
    .sd_miso    (1'b1),
    .btn_nmi    (1'b1),
    .user_led   (user_led)
  );


  // ------------------------------------------------------------- monitor
  wire             clk7 = dut.clk7;
  wire             p_spi = dut.u_divmmc.p_spi;
  wire [3:0]       spi_cnt = dut.u_divmmc.spi_cnt;
  wire [7:0]       sh_in = dut.u_divmmc.sh_in;
  wire [7:0]       sh_out = dut.u_divmmc.sh_out;

  reg              p_spi_d = 1'b0;
  integer          gap = 0;
  integer          n_wr = 0, n_rd = 0, n_bad = 0;
  integer          shown = 0;
  reg [7:0]        last_out = 8'h00;
  integer          k;

  always @(negedge clk7) begin
    p_spi_d <= p_spi;
    if (p_spi) begin
      if (gap != 0) gap = gap + 1;
      if (p_spi & ~p_spi_d) begin
        if (!dut.u_divmmc.rd_n) begin
          // ---- read access to $EB starts here ----
          n_rd = n_rd + 1;
          if (spi_cnt != 4'h8) begin
            n_bad = n_bad + 1;
            if (shown < 12) begin
              shown = shown + 1;
              $display("BAD  t=%0t read started with spi_cnt=%0h (burst running), gap=%0d clk7, mosi=%02h -> read %02h",
                       $time, spi_cnt, gap, last_out, sh_in);
            end
          end else if (shown < 12) begin
            shown = shown + 1;
            $display("ok   t=%0t read at cnt=8, gap=%0d clk7, mosi=%02h -> %02h",
                     $time, gap, last_out, sh_in);
          end
          gap = 0;
        end else begin
          // ---- write access to $EB starts here ----
          n_wr = n_wr + 1;
          last_out = dut.u_divmmc.din;
          gap = 1;
        end
      end
    end
  end

  // The esxDOS boot ROM sits in a ~1.6 s power-on delay loop before it touches
  // the card, so the run has to be long in model time (it is fast in wall
  // time: the bench is event driven, no video rendering is checked).
  integer tick = 0;
  always @(posedge dut.video_clk) begin
    tick = tick + 1;
    if (tick % 2500000 == 0)   // every ~100 ms of model time
      $display("t=%0d ms  PC=%04h  wr=%0d rd=%0d bad=%0d map=%b",
               (tick / 25000), dut.u_cpu.i_tv80_core.PC, n_wr, n_rd, n_bad,
               dut.div_map_v);
  end

  initial begin
    #6000000000;
    $display("---- summary: %0d writes, %0d reads, %0d read-started-mid-burst",
             n_wr, n_rd, n_bad);
    $display("div_map_v=%b mapcond=%b automap=%b PC=%04h",
             dut.div_map_v, dut.u_divmmc.mapcond, dut.u_divmmc.automap,
             dut.u_cpu.i_tv80_core.PC);
    if (n_bad == 0) $display("SPI-TIMING PASS (no read inside a burst)");
    else            $display("SPI-TIMING FAILED: %0d truncated transfers", n_bad);
    $finish;
  end

endmodule

`default_nettype wire
