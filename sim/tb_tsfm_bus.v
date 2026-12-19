`timescale 1ns/1ps
module tb_tsfm_bus;
    reg clk=0, rst_n=0, aw=0, dw=0;
    reg [7:0] din=0;
    wire [7:0] dout;
    wire signed [15:0] fm0,fm1;
    wire [9:0] psg0,psg1;
    reg [16:0] phase=0;
    wire [17:0] next_phase={1'b0,phase}+18'd36435;
    always #5 clk=~clk;
    always @(posedge clk) phase<=next_phase[16:0];
    tsfm dut(clk,rst_n,next_phase[17],aw,dw,din,dout,fm0,fm1,psg0,psg1);
    task address(input [7:0] a);
        begin
            @(negedge clk); din=a; aw=1;
            @(negedge clk); aw=0;
            repeat(80) @(negedge clk);
        end
    endtask
    task setreg(input [7:0] a,input [7:0] d);
        begin
            address(a); din=d; dw=1;
            @(negedge clk); dw=0;
            repeat(1600) @(negedge clk);
        end
    endtask
    task check(input [7:0] d);
        if (dout!==d) $fatal(1,"read %h expected %h",dout,d);
    endtask
    task note(input integer f);
        begin
            setreg('hb0,4);
            setreg('h34,2); setreg('h44,24); setreg('h54,31);
            setreg('h64,0); setreg('h74,0); setreg('h84,15); setreg('h94,0);
            setreg('h3c,1); setreg('h4c,8); setreg('h5c,31);
            setreg('h6c,0); setreg('h7c,0); setreg('h8c,15); setreg('h9c,0);
            setreg('ha4,32+(f>>8)); setreg('ha0,f);
            setreg('h28,'hc0);
        end
    endtask
    task listen(input [1:0] active);
        integer i,lo0,hi0,lo1,hi1;
        begin
            lo0=32767; lo1=32767; hi0=-32768; hi1=-32768;
            for(i=0;i<200;i=i+1) begin
                repeat(525) @(negedge clk);
                if ((^{fm0,fm1})===1'bx) $fatal(1,"unknown FM");
                if(fm0<lo0) lo0=fm0;
                if(fm0>hi0) hi0=fm0;
                if(fm1<lo1) lo1=fm1;
                if(fm1>hi1) hi1=fm1;
            end
            $display("FM peak-to-peak: %d %d",hi0-lo0,hi1-lo1);
            if ({hi1-lo1>128,hi0-lo0>128}!==active) $fatal(1,"expected %b",active);
        end
    endtask
    initial begin
        repeat(5) @(negedge clk); rst_n=1;
        repeat(9000) @(negedge clk);
        setreg(0,'hfe); check('hfe);
        address('hfe); check(0); setreg(2,'hff); check('hff);
        address('hff); check('hfe);
        setreg('h30,1); address(0); check('hfe);
        address('hfe); check('hff);
        setreg('h24,255); setreg('h25,3); setreg('h27,5);
        if(dout[0]!==1) $fatal(1,"timer A");
        setreg('h27,16); check(0);
        address('hff);
        setreg(7,63); setreg(8,15);
        if(!(psg0>100 && psg1<10)) $fatal(1,"SSG %d %d",psg0,psg1);
        setreg(8,0);
        note(600); listen(1);
        address('hfe); note(900); listen(3);
        address('hff); setreg('h28,0);
        repeat(100000) @(negedge clk); listen(2);
        $display("TSFM BUS PASS"); $finish;
    end
endmodule
