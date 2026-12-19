`timescale 1ns/1ps
// Run inside a --pack-install board directory with Gowin GW2A prim_sim.v.
module tb_packed_rom;
    reg clk=0;
    reg [13:0] addr=0;
    wire [7:0] r0,r1,extra;
    reg [7:0] editor [0:16383], basic [0:16383], install [0:4095];
    packed_rom dut(clk,addr,r0,r1,extra);
    integer i;
    reg [13:0] prev;
    task check(input [13:0] a);
        if ({r0,r1,extra} !== {editor[a],basic[a],install[a[11:0]]})
            $fatal(1,"ROM mismatch at %h got %h %h %h",a,r0,r1,extra);
    endtask
    initial begin
        $readmemh("s128_0.hex", editor);
        $readmemh("s128_1.hex", basic);
        $readmemh("install.hex", install);
        #1;                       // let addr=0 settle before the first edge
        for(i=0;i<16384;i=i+1) begin
            clk=1; #5;
            check(addr);
            // A registered page still shows the old word here; a combinational
            // page mux would already have switched banks, so this catches it.
            prev=addr; addr=addr+14'd9281; #2;
            check(prev);
            // Odd stride visits every address, alternating the high banks.
            clk=0; #2;
            check(prev);
        end
        $display("PACKED-ROM PASS"); $finish;
    end
endmodule
