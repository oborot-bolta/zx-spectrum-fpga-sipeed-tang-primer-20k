`timescale 1ns/1ps
`default_nettype none
module tb_gs_ports;
    reg clk=0, rst_n=0, host_wr=0, host_rd=0, a3=0;
    always #19.841 clk=~clk;
    reg [7:0] din=0;
    wire [7:0] dout, wd;
    wire req, wr;
    wire [20:0] addr;
    wire signed [14:0] left, right;
    reg [7:0] mem [0:65535];
    reg [1:0] delay_count=0;
    wire stall=req && delay_count!=3;
    gs_cpu dut(.clk(clk),.rst_n(rst_n),.host_wr(host_wr),.host_rd(host_rd),
        .host_a3(a3),.host_din(din),.host_dout(dout),.req(req),.wr(wr),
        .addr(addr),.wdata(wd),.rdata(stall ? 8'hxx : mem[addr[15:0]]),
        .stall(stall),.left(left),.right(right));
    integer pc=0, cycles=0, acks=0, io_count=0;
    reg ack_prev=0;
    task emit(input [7:0] b);
        begin mem[pc]=b; pc=pc+1; end
    endtask
    task volume(input [7:0] port,input [7:0] value);
        begin emit('h3e); emit(value); emit('hd3); emit(port); end
    endtask
    task sample(input [7:0] high,input [7:0] value);
        begin emit('h3a); emit(0); emit(high); mem[{high,8'd0}+'h4000]=value; end
    endtask
    always @(posedge clk) if (rst_n) begin
        cycles=cycles+1;
        if (cycles>6000) $fatal(1,"GS IRQ timeout acks=%0d",acks);
        if (stall) delay_count<=delay_count+1'b1;
        else delay_count<=0;
        if (req && addr>=65536) $fatal(1,"unexpected page");
        if (wr && !stall) begin
            if (addr<32768) $fatal(1,"ROM modified");
            mem[addr[15:0]]<=wd;
        end
        if (dut.io_cycle) io_count=io_count+1;
        if (dut.ack) begin
            if (req || dut.int_n!==0) $fatal(1,"IRQ bus");
            acks=acks+1;
        end
        if (ack_prev && dut.int_n!==1) $fatal(1,"int_n not released after ACK");
        ack_prev=dut.ack;
        if (cycles<=673 && dut.int_n!==1) $fatal(1,"early IRQ %d",cycles);
        if (cycles==674 && dut.int_n!==0) $fatal(1,"missing IRQ");
    end
    initial begin
        emit('h31); emit(0); emit('h50); // LD SP,$5000
        emit('hdb); emit(1); emit('h47); // IN A,(1) / LD B,A
        emit('hd3); emit(5);             // acknowledge command
        emit('hdb); emit(2); emit('ha8); // IN A,(2) / XOR B
        emit('hd3); emit(3);             // reply
        emit('h32); emit(0); emit(0);    // rejected ROM write
        volume(6,63); volume(7,2); volume(8,3); volume(9,5);
        sample('h60,0); sample('h61,255); sample('h62,127); sample('h63,129);
        emit('hed); emit('h56); emit('hfb); emit('h76); // IM 1 / EI / HALT
        emit('h18); emit('hfd);                         // loop back to HALT
        pc='h38; volume(3,'h96); emit('hfb); emit('hc9); // handler: reply, EI, RET
        repeat (5) @(negedge clk); rst_n=1;
        // Two separate OUT instructions: the strobe drops between them.
        @(negedge clk); host_wr=1; a3=1; din=8'h53;
        @(negedge clk); host_wr=0;
        @(negedge clk); host_wr=1; a3=0; din=8'hac;
        @(negedge clk); host_wr=0; a3=1;
        @(negedge clk); if (dout!==8'hff) $fatal(1,"host flags");
        wait (dut.outgoing===8'hff); @(negedge clk);
        if (dout!==8'hfe) $fatal(1,"reply flags");
        host_rd=1; a3=0;
        @(negedge clk); if (dout!==8'hff) $fatal(1,"reply");
        host_rd=0; a3=1;
        @(negedge clk); if (dout!==8'h7e) $fatal(1,"reply ACK");
        wait (dut.outgoing===8'h96); @(negedge clk);
        wait (acks==3); @(negedge clk);
        // The read strobe captures the byte: a later GS post must not replace
        // it while the ZX is still in the same I/O cycle.
        host_rd=1; a3=0;
        @(negedge clk); if (dout!==8'h96) $fatal(1,"reply not captured");
        force dut.outgoing=8'h42;
        @(negedge clk); if (dout!==8'h96) $fatal(1,"captured byte replaced");
        release dut.outgoing; host_rd=0;
        if (io_count<9 || left!==-15'sd7810 || right!==15'sd2 || mem[0]!==8'h31 || dut.int_n!==1)
            $fatal(1,"IRQ=%d IO=%d audio=%d,%d",acks,io_count,left,right);
        $display("PASS GS ports IRQ DAC acks=%0d io=%0d",acks,io_count); $finish;
    end
endmodule
`default_nettype wire
