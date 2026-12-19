`timescale 1ns/1ps
`default_nettype none
module tb_gs_cpu;
    reg clk=0, rst_n=0;
    always #19.841 clk=~clk;
    reg host_wr=0, host_rd=0, a3=0;
    reg [7:0] din=0;
    wire [7:0] dout, wd, rd;
    wire req, wr, stall, err;
    wire [20:0] addr;
    wire signed [14:0] left, right;
    wire valid, op, ready, done;
    wire [10:0] bank;
    wire [8:0] row;
    wire [127:0] data, result;
    gs_cpu dut(.clk(clk),.rst_n(rst_n),.host_wr(host_wr),.host_rd(host_rd),
        .host_a3(a3),.host_din(din),.host_dout(dout),.req(req),.wr(wr),
        .addr(addr),.wdata(wd),.rdata(rd),.stall(stall),.left(left),.right(right));
    gs_service bridge(.clk(clk),.rst_n(rst_n),.ddr_fault(1'b0),
        .gs_req(req),.gs_write(wr),.gs_addr(addr),.gs_din(wd),.gs_wait(stall),
        .gs_error(err),.gs_dout(rd),.tr_valid(1'b0),.tr_write(1'b0),
        .tr_bank(11'd0),.tr_line(9'd0),.tr_wdata(128'd0),.svc_valid(valid),
        .svc_ready(ready),.svc_write(op),.svc_bank(bank),.svc_line(row),
        .svc_wdata(data),.svc_done(done),.svc_rdata(result));

    // Delayed 128-bit service responder. The full MIG path is in tb_gs_service.
    reg [127:0] mem [0:49151];
    reg [3:0] delay_count=0;
    reg [127:0] response;
    integer cycles=0, waits=0, reads=0, writes=0, fetches=0, probes=0;
    assign ready=delay_count==0 && cycles[1];
    assign done=delay_count==1;
    assign result=response;
    wire [15:0] index={bank[6:0],row}-16'd16384;
    reg held=0, previous=0;
    reg [29:0] payload;
    reg [63:0] pages=0;
    reg [15:0] pc;
    integer i;
    initial begin
        for (i=0;i<49152;i=i+1) mem[i]=0;
        $readmemh("gs_rom.hex",mem,0,2047);
        if (mem[0][31:0]!==32'h0148c3f3) $fatal(1,"missing GS BIOS");
        repeat (6) @(negedge clk); rst_n=1;
    end
    always @(posedge clk) if (rst_n) begin
        cycles<=cycles+1;
        if (cycles>1500000) $fatal(1,"timeout pc=%h pages=%h",pc,pages);
        if (delay_count!=0) delay_count<=delay_count-1'b1;
        if (valid && ready) begin
            if (bank<416 || bank>511) $fatal(1,"invalid bank");
            delay_count<=9;
            if (op) begin
                if (index<2048) $fatal(1,"ROM write");
                mem[index]<=data; writes=writes+1;
            end else begin response<=mem[index]; reads=reads+1; end
        end
        if (held && {req,wr,addr,wd} !== {1'b1,payload}) $fatal(1,"changed request");
        if (previous && req) $fatal(1,"duplicate request");
        previous=req && !stall;
        held=stall; payload={wr,addr,wd};
        if (stall) waits=waits+1;
        if (req && !stall) begin
            if (err !== (addr>=21'hc0000)) $fatal(1,"error flag");
            if (err) probes=probes+1;
            if (dut.fetch) begin
                pc=dut.a;
                case(fetches)
                    0: if ({pc,rd}!==24'h0000f3) $fatal(1,"DI");
                    1: if ({pc,rd}!==24'h0001c3) $fatal(1,"JP");
                    2: if ({pc,rd}!==24'h0148f3) $fatal(1,"bad target");
                endcase
                fetches=fetches+1;
                if (pc==16'h01e3) begin
                    // BIOS stores the page number via $4000, aliasing page 1
                    // at $8000. Its first independent test page is page 2.
                    if (pages!==64'hffffffffffffffff || probes!=80 || waits==0 ||
                        dut.page!==2 || mem[2048][7:0]!==2 || mem[4096][7:0]!==8'haa || mem[49151][127:120]!==8'h17)
                        $fatal(1,"probe pages=%h errors=%d page=%d first=%h last=%h",pages,probes,dut.page,mem[2048],mem[49151]);
                    $display("PASS GS BIOS probe cycles=%0d waits=%0d fetches=%0d reads=%0d writes=%0d",cycles,waits,fetches,reads,writes);
                    $finish;
                end
            end
        end
        if (dut.io_cycle && dut.write && dut.a[3:0]==0) pages[wd[5:0]]=1;
    end
endmodule
`default_nettype wire
