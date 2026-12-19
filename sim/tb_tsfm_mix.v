`timescale 1ns/1ps
module tb_tsfm_mix;
    reg clk=0, rst_n=0, ear=0;
    reg signed [15:0] a=0, b=0;
    reg [9:0] p=0, q=0;
    wire signed [15:0] l, r;
    wire [15:0] hl, hr;
    wire wr;
    tsfm_mix dut(clk,rst_n,ear,a,b,p,q,l,r,hl,hr,wr,16'sd0,16'sd0,16'sd0,16'sd0,16'sd0);
    always #5 clk=~clk;
    integer n=0;
    reg [15:0] pl=0, pr=0;
    always @(negedge clk) if (rst_n) begin
        n=n+1;
        if (wr !== (n%525==0)) $fatal(1,"sample tick %d",n);
        if (wr && {hl,hr} !== {pl,pr}) $fatal(1,"HDMI and DAC diverged");
        pl=l; pr=r;
    end
    initial begin
        repeat(4) @(negedge clk);
        #1 rst_n=1;
        repeat(8300) @(posedge clk);
        #1 a=16000;
        repeat(5) @(posedge clk);
        #1 if (!(l>1800 && r< -4000)) $fatal(1,"pan L %d %d",l,r);
        a=0; q=700;
        repeat(5) @(posedge clk);
        #1 if (!(r>5000 && l< -3000)) $fatal(1,"pan R");
        ear=1; a=32767; b=32767; p=765; q=765;
        repeat(550) @(posedge clk);
        #1 if (l!==32767 || r!==32767 || hl!==32767 || hr!==32767)
            $fatal(1,"positive saturation");
        ear=0; a=-32768; b=-32768; p=0; q=0;
        repeat(550) @(posedge clk);
        #1 if (!(l< -26000 && r< -26000)) $fatal(1,"negative polarity");
        $display("TSFM MIX PASS"); $finish;
    end
endmodule

