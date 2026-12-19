`timescale 1ns/1ps
module tb_audio_math;
    reg clk=0, rst=1, ce=0;
    reg [2:0] oct;
    reg [7:0] freq;
    wire tone, pulse;
    saa1099_tone gen_tone(rst,clk,ce,oct,freq,tone,pulse);
    reg [4:0] vol;
    reg [3:0] env;
    wire [8:0] product;
    saa1099_mul_env mul(vol,env,product);
    wire signed [15:0] pcm;
    tsfm_side side(clk,1'b1,1'b0,16'sd0,16'sd0,17'sd0,17'sd0,16'sd0,pcm);
    integer i, period, remaining;
    reg expected, edge_due;
    reg signed [18:0] sample;
    reg signed [15:0] clipped;
    task tick;
        begin #1; clk=1; #1; clk=0; end
    endtask
    initial begin
        for(i=0;i<512;i=i+1) begin
            {vol,env}=i; #1;
            if(product !== (i>>4)*(i&15)) $fatal(1,"env product %d",i);
        end
        for(i=0;i<2048;i=i+1) begin
            {oct,freq}=i;
            period=(511-(i&255)) << (8-(i>>8));
            tick;
            if(gen_tone.count !== period || {tone,pulse} !== 2'b00)
                $fatal(1,"reload %d",i);
        end
        // Start at the shortest period, change inputs during countdown,
        // and insert CE gaps. Only the reload edge may sample a new pitch.
        remaining=period; expected=0; rst=0;
        for(i=0;i<300000;i=i+1) begin
            {oct,freq}=$random; ce=(i%4)!=0;
            edge_due=ce && remaining==1;
            if(edge_due) begin
                remaining=(511-freq) << (8-oct);
                expected=~expected;
            end else if(ce) remaining=remaining-1;
            tick;
            if({tone,pulse} !== {expected,edge_due} || gen_tone.count !== remaining)
                $fatal(1,"tone tick %d",i);
        end
        // Drive the limiter independently of the long DC filter time constant.
        for(i=-262144;i<262144;i=i+1) begin
            sample=i; force side.hp=sample;
            clipped=i>32767 ? 32767 : i< -32768 ? -32768 : i;
            tick;
            if(pcm !== clipped) $fatal(1,"clip %d",i);
        end
        release side.hp;
        $display("AUDIO-MATH PASS"); $finish;
    end
endmodule
