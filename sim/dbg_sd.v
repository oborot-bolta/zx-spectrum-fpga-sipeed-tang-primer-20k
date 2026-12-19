`timescale 1ns/1ps
module tb_dbg;
  reg clk=0; always #10 clk=~clk;
  reg rst=1; wire sd_clk, sd_mosi, sd_cs, busy, done;
  wire [7:0] r1_c0, r1_c8, r1_c41, code; wire [31:0] r7;
  sd_probe #(.DBIT(8)) dut(.clk(clk),.rst(rst),.sd_clk(sd_clk),.sd_mosi(sd_mosi),.sd_cs(sd_cs),
    .sd_miso(1'b1),.busy(busy),.done(done),.r1_c0(r1_c0),.r1_c8(r1_c8),.r1_c41(r1_c41),.r7(r7),.code(code));
  integer k;
  initial begin
    #200 rst=0;
    for (k=0;k<40;k=k+1) begin
      #20000;
      $display("t=%0t st=%0d n=%0d xrun=%b xstart=%b bcnt=%0d tcnt=%0d xdone=%b cs=%b clk=%b code=%0d",
        $time, dut.st, dut.n, dut.xrun, dut.xstart, dut.bcnt, dut.tcnt, dut.xdone, sd_cs, sd_clk, code);
    end
    $finish;
  end
endmodule
