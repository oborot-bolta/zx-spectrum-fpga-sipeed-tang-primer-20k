`timescale 1ns/1ps
module tb_turbosound;
    reg clk=0, rst_n=0;
    reg addr_wr=0, data_wr=0;
    reg [7:0] din=0;
    wire [7:0] dout;
    wire [8:0] a,b,c;
    always #5 clk=~clk;
    turbosound dut(clk,rst_n,1'b1,addr_wr,data_wr,din,dout,a,b,c);

    task wr;
        input address;
        input [7:0] value;
        begin
            @(negedge clk); din=value; addr_wr=address; data_wr=!address;
            @(negedge clk); addr_wr=0; data_wr=0;
        end
    endtask
    task check_rb;
        input [7:0] value;
        begin
            if (dout !== value) $fatal(1,"readback %h, expected %h",dout,value);
        end
    endtask
    task setreg;
        input [7:0] addr, value;
        begin wr(1,addr); wr(0,value); end
    endtask
    initial begin
        repeat(2) @(negedge clk); rst_n=1;
        setreg(0,'hfe); check_rb('hfe);
        wr(1,'hfe); check_rb(0);
        setreg(2,'hff); check_rb('hff);
        wr(1,'hff); check_rb('hfe);
        wr(1,'hfe); check_rb('hff);
        setreg(7,'h3f); setreg(8,'h0f);
        @(negedge clk); // audio output registers see the new AY volume
        if (a !== 255) $fatal(1,"secondary AY silent");
        wr(1,'hff);
        if (a !== 255) $fatal(1,"deselected AY stopped");
        setreg(7,'h3f); setreg(8,'h0f);
        @(negedge clk);
        if (a !== 510 || b !== 0 || c !== 0) $fatal(1,"AY sum overflow");
        wr(1,'hfe);
        @(negedge clk); rst_n=0;
        repeat(2) @(negedge clk); rst_n=1;
        if (a !== 0 || dut.chip !== 0) $fatal(1,"reset");
        check_rb(0);
        $display("TURBOSOUND PASS");
        $finish;
    end
endmodule
