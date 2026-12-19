// ============================================================================
// tb_nmi_boot.v -- press the DivMMC NMI (C7 / F12) from a running BASIC and
// show where the Z80 actually goes afterwards.
//
//   default : M1 stream (every fetch)
//   +flow   : first visit to each address only (control-flow skeleton)
//
//     iverilog -g2005 -o nmi.vvp blackbox.v ../rtl/*.v ../rtl/usb/*.v \
//              ../rtl/usb/usb_hid_host/*.v ../rtl/cpu/tv80n_sync.v \
//              ../rtl/cpu/tv80/*.v tb_nmi_boot.v
//     vvp nmi.vvp +flow
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module tb_nmi_boot;

  reg clk_27 = 1'b0;
  always #50 clk_27 = ~clk_27;

  reg rst_n = 1'b0;
  initial begin
    #4000 rst_n = 1'b1;
  end

  // the dock button is active low and debounced for 70000 clk7 (~20 ms)
  reg btn_nmi = 1'b1;
  initial begin
    #500000000 btn_nmi = 1'b0;      // press at 500 ms
    #60000000  btn_nmi = 1'b1;      // release at 560 ms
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
    .btn_nmi    (btn_nmi),
    .user_led   (user_led)
  );

  integer n = 4000, i = 0;
  integer map_prev = 0;
  reg [7:0] seen [0:16383];
  reg flow = 1'b0;
  integer s;
  initial begin
    for (s = 0; s < 16384; s = s + 1) seen[s] = 8'h00;
    if (!$value$plusargs("n=%d", n)) n = 4000;
    if ($test$plusargs("flow")) flow = 1'b1;
  end

  // DivMMC RAM lives in the DDR3 model now: read a byte straight out of it
  // (bank 0, 16-byte words indexed by {bank, off[12:4]}).
  function [7:0] ddr3_byte(input [5:0] bk, input [12:0] of_);
    reg [14:0] w;
    begin
      w = {bk, of_[12:4]};
      ddr3_byte = dut.u_ddr3.mem[w][(of_[3:0] * 8) +: 8];
    end
  endfunction

  task report(input [319:0] tag);
    begin
      $display("%0s: PC=%04h map=%b ram0D42=%02h ram1B1D=%02h",
               tag, dut.u_cpu.i_tv80_core.PC, dut.div_map_v,
               ddr3_byte(6'd0, 13'h0D42), ddr3_byte(6'd0, 13'h1B1D));
    end
  endtask

  wire [15:0] a = dut.addr;

  always @(posedge dut.video_clk) begin
    if (dut.u_cpu.rise && dut.tstate2 && dut.u_cpu.mcycle[0] && a < 16'h4000) begin
      if (!flow || seen[a] == 8'h00)
        $display("%0t: PC=%04h M1=%04h %02h map=%b/b%b cond=%b sp=%04h",
                 $time, dut.u_cpu.i_tv80_core.PC, a, dut.di,
                 dut.div_map, dut.div_map_v, dut.u_divmmc.mapcond,
                 dut.u_cpu.i_tv80_core.SP);
      seen[a] = 8'h01;
      i = i + 1;
    end
    if (dut.div_map_v !== map_prev[0]) begin
      $display("  >> map_v %0b -> %0b at M1=%04h PC=%04h",
               map_prev[0], dut.div_map_v, a, dut.u_cpu.i_tv80_core.PC);
      map_prev = dut.div_map_v;
    end
    if (i >= n) begin
      $display("STOP after %0d M1 fetches", i);
      report("STOP");
      $finish;
    end
    if ($time > 4000000000) begin
      report("TIME LIMIT");
      $finish;
    end
  end

endmodule

`default_nettype wire
