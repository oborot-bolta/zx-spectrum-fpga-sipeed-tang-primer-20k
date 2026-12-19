// ============================================================================
// tb_esx_boot.v -- cold boot with real automap. +fallback accelerates the
// DDR timeout and checks that a later ready cannot change the ROM.
// There is no SD card model (MISO = 1), so the
// esxDOS init runs until it needs the card; the point of the run is:
//   * does the overlay ROM/RAM window work at all ($2000-$3FFF read back)?
//   * where does the Z80 end up when the init cannot finish?
//
//   default : every M1 fetch below $4000
//   +flow   : first visit to each address only
// ============================================================================
`timescale 1ns / 1ps
`default_nettype none

module tb_esx_boot;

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

  // No "arm" force any more: the reference automap latches on the reset vector
  // ($0000 is a mapterm), so the overlay is up on the very first fetch.

  integer n = 200000, i = 0;
  integer map_prev = 0;
  reg [7:0] seen [0:16383];
  reg flow = 1'b0;
  integer s;
  initial begin
    for (s = 0; s < 16384; s = s + 1) seen[s] = 8'h00;
    if (!$value$plusargs("n=%d", n)) n = 200000;
    flow = 1'b1;
    if ($test$plusargs("all")) flow = 1'b0;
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
      $display("%0s: PC=%04h map=%b ram001F=%02h ram0D42=%02h ram1B1D=%02h ram1DF9=%02h",
               tag, dut.u_cpu.i_tv80_core.PC, dut.div_map_v,
               ddr3_byte(6'd0, 13'h001F), ddr3_byte(6'd0, 13'h0D42),
               ddr3_byte(6'd0, 13'h1B1D), ddr3_byte(6'd0, 13'h1DF9));
    end
  endtask

  wire [15:0] a = dut.addr;
  initial if ($test$plusargs("fallback")) begin
    wait (dut.rst_n_sync);
    @(negedge dut.video_clk);
    dut.cold_tmo = 26'h1ffffff;
    wait (dut.cpu_rst_n);
    @(negedge dut.video_clk);
    force dut.ddr_cold_ready = 1'b1;
    force dut.dr_dbg_ddr_ok = 1'b1;
  end

  always @(posedge dut.video_clk) begin
    if (dut.opcode_accept && a < 16'h4000) begin
      if ($test$plusargs("fallback")) begin
        if (dut.div_map_v !== 0) $fatal(1,"overlay after timeout");
        if (i==1 && {a,dut.di} !== 24'h0001af) $fatal(1,"not 48K ROM");
        if (i==4 && a !== 16'h11cb) $fatal(1,"missed RAM test");
      end else case (i)
        0: if ({dut.div_map_v,a,dut.di} !== 25'h00000f3) $fatal(1,"bad reset vector");
        1: if ({dut.div_map_v,a,dut.di} !== 25'h1000131) $fatal(1,"missing LD SP at $0001");
        2: if ({a,dut.di,dut.u_cpu.i_tv80_core.SP} !== 40'h0004c35e00) $fatal(1,"bad boot stack/JP");
        3: if ({a,dut.di} !== 24'h010101) $fatal(1,"missed esxDOS entry");
      endcase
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
    if ($time > 400000000000) begin
      report("TIME LIMIT");
      $finish;
    end
  end

endmodule

`default_nettype wire
