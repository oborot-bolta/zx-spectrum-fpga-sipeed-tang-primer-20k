`timescale 1ns/1ps
module tb_trd_mount;
    reg clk=0,rst_n=0,ctrl=0,wr=0,ready=0,done=0,idle=1,fault=0;
    reg [7:0] din;
    wire [7:0] status;
    wire [10:0] bank;
    wire [8:0] line;
    wire [127:0] data;
    wire mounted,slot,offer;
    always #5 clk=~clk;
    trd_mount dut(clk,rst_n,ctrl,wr,din,idle,ready,done,fault,status,slot,mounted,offer,bank,line,data);
    task put(input cmd,input [7:0] value);
        begin
            ctrl=cmd; wr=!cmd; din=value;
            repeat(2) @(negedge clk);
            ctrl=0; wr=0; @(negedge clk);
        end
    endtask
    task drain;
        begin
            ready=1; @(negedge clk); ready=0;
            if(offer || !status[0]) $fatal(1,"FAIL ACK wait");
            done=1; @(negedge clk); done=0;
        end
    endtask
    integer i,j,k;
    initial begin
        repeat(3) @(negedge clk); rst_n=1;
        put(1,'h51); put(0,1); put(1,'hac);
        if(mounted || slot) $fatal(1,"FAIL partial");
        for(k=0;k<2;k=k+1) begin
            put(1,'h51);
            for(i=0;i<40960;i=i+1) begin
                for(j=0;j<16;j=j+1) put(0,j);
                if(offer!==1 || bank!==(k?256:336)+i/512 || line!==i%512 ||
                   data!==128'h0f0e0d0c0b0a09080706050403020100 || slot!==k[0])
                    $fatal(1,"FAIL line %d",i);
                drain;
            end
            if(status!==8'ha6) $fatal(1,"FAIL full");
            put(1,'hac);
            if(status!==8'haa || !mounted || slot===k[0]) $fatal(1,"FAIL commit");
            put(1,'h51);
            for(j=0;j<16;j=j+1) put(0,j);
            put(1,0); put(1,'h51);
            if(!offer || status[2]) $fatal(1,"FAIL lost offer");
            drain; put(1,'hac);
            if(!mounted || slot===k[0]) $fatal(1,"FAIL abort");
        end
        // A dead DDR: an outstanding offer must be withdrawn and the mount
        // sequence ignored, so the ZX code leaves its $F3 busy loop.
        put(1,'h51);
        for(j=0;j<16;j=j+1) put(0,j);
        if(offer!==1) $fatal(1,"FAIL fault setup");
        fault=1; repeat(3) @(negedge clk);
        if(offer || status[0] || status[2]) $fatal(1,"FAIL fault did not clear %h",status);
        put(1,'h51); put(0,1); put(1,'hac);
        if(offer || status[0] || status[2] || !mounted) $fatal(1,"FAIL mount after fault %h",status);
        fault=0; put(1,'h51);
        for(j=0;j<16;j=j+1) put(0,j);
        if(offer!==1 || line!==0) $fatal(1,"FAIL recovery");
        drain;
        $display("TRD-MOUNT PASS"); $finish;
    end
endmodule
