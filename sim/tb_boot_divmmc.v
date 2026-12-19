// ============================================================================
// tb_boot_divmmc.v -- what happens at reset with the DivMMC overlay enabled?
//
// Prints the M1 opcode stream of the real zx_top (DIVMMC_EN=1).  Two modes:
//   default  : every M1 fetch (short runs)
//   +flow    : only the first visit to each address (control-flow skeleton),
//              which is what shows loops and dead ends in long runs.
// The delay loop at $0107-$010E is always suppressed when +flow is given.
//
//     iverilog -DFASTROM -o boot.vvp blackbox.v ../rtl/*.v ../rtl/usb/*.v \
//              ../rtl/usb/usb_hid_host/*.v ../rtl/cpu/tv80n_sync.v \
//              ../rtl/cpu/tv80/*.v tb_boot_divmmc.v
//     vvp boot.vvp +n=20000 +flow
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module tb_boot_divmmc;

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

`ifdef FASTROM
  localparam ROMFILE = "zx48_fast.hex";
`else
  localparam ROMFILE = "zx48.hex";
`endif

  zx_top #(.ROMFILE(ROMFILE), .DIVMMC_EN(1'b1)) dut (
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

  integer n = 200, i = 0;
  integer map_prev = 0;
  reg [7:0] seen [0:8191];
  reg flow = 1'b0;
  integer s;
  initial begin
    for (s = 0; s < 8192; s = s + 1) seen[s] = 8'h00;
    if (!$value$plusargs("n=%d", n)) n = 200;
    if ($test$plusargs("flow")) flow = 1'b1;
  end

  wire [15:0] a = dut.addr;

  always @(posedge dut.video_clk) begin
    if (dut.u_cpu.rise && dut.tstate2 && dut.u_cpu.mcycle[0]) begin
      if (a != 16'h1FF8) begin
        if (!flow || seen[a] == 8'h00)
          $display("%0t: PC=%04h M1=%04h %02h map=%b cond=%b sp=%04h",
                   $time, dut.u_cpu.i_tv80_core.PC, a, dut.di,
                   dut.div_map, dut.u_divmmc.mapcond,
                   dut.u_cpu.i_tv80_core.SP);
        seen[a] = 8'h01;
      end
      i = i + 1;
    end
    if (dut.div_map !== map_prev[0]) begin
      $display("  >> map %0b -> %0b at M1=%04h PC=%04h", map_prev[0],
               dut.div_map, a, dut.u_cpu.i_tv80_core.PC);
      map_prev = dut.div_map;
    end
    if (i >= n) begin
      $display("STOP after %0d M1 fetches, map=%b", i, dut.div_map);
      $finish;
    end
  end

endmodule

`default_nettype wire
