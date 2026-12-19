`timescale 1ns/1ps
// Real VG93 plus a delayed line service. Check the bytes at the CPU port.
module tb_trd_reader;
    reg clk=0, rst_n=0, wr=0, rd=0, ready=0, done=0;
    reg [7:0] port=0, din=0;
    reg [127:0] payload=0;
    always #5 clk=~clk;
    wire req, act, ack, ok, err, valid, drq, intrq, busy, issue;
    wire [7:0] dout, data;
    wire [11:0] lba;
    wire [10:0] bank;
    wire [8:0] line;
    vg93 fdc(.clk(clk), .rst_n(rst_n), .io_rd(rd), .io_wr(wr), .sel(1'b1),
        .port(port), .din(din), .dout(dout), .disk_valid(1'b1), .ddr_ok(1'b1),
        .sec_req(req), .sec_act(act), .sec_lba(lba), .sec_ok(ok), .sec_err(err),
        .sec_ack(ack), .sec_data(data), .sec_valid(valid),
        .drq(drq), .intrq(intrq), .busy(busy));
    trd_reader #(.TIMEOUT(16'd80)) reader(.clk(clk), .rst_n(rst_n), .disk_ready(1'b1),
        .sec_req(req), .sec_act(act), .sec_ack(ack), .sec_lba(lba), .sec_ok(ok),
        .sec_err(err), .sec_valid(valid), .sec_data(data), .svc_valid(issue),
        .svc_ready(ready), .svc_done(done), .svc_rdata(payload),
        .svc_bank(bank), .svc_line(line));
    task write_port(input [7:0] p, input [7:0] value);
        begin
            @(negedge clk); port=p; din=value; wr=1;
            @(negedge clk); wr=0;
        end
    endtask
    task accept_line(input [10:0] b, input [8:0] n);
        begin
            wait(issue === 1'b1);
            repeat(3) begin
                @(negedge clk);
                if ({issue,bank,line} !== {1'b1,b,n}) $fatal(1,"FAIL address %d/%d",bank,line);
            end
            ready=1; @(negedge clk); ready=0;
        end
    endtask
    task respond(input [7:0] base);
        integer k;
        begin
            repeat(4) @(negedge clk);
            for(k=0;k<16;k=k+1) payload[k*8+:8]=base+k;
            done=1; @(negedge clk); done=0;
        end
    endtask
    task check_sector(input [10:0] b, input [8:0] first);
        integer i,j;
        reg [7:0] expected;
        begin
            for(i=0;i<16;i=i+1) begin
                accept_line(b, first+i);
                respond(16*i);
                for(j=0;j<16;j=j+1) begin
                    wait(drq === 1'b1);
                    if ({busy,intrq} !== 2'b10) $fatal(1,"FAIL early completion");
                    @(negedge clk); port=8'h7f; rd=1;
                    expected=16*i+j;
                    repeat(12) begin
                        @(negedge clk);
                        if (dout !== expected) $fatal(1,"FAIL byte %h got %h",expected,dout);
                    end
                    rd=0;
                end
            end
            if ({busy,intrq,drq,act,issue} !== 5'b01000) $fatal(1,"FAIL end of sector");
        end
    endtask
    initial begin
        repeat(5) @(negedge clk); rst_n=1;
        write_port(8'hff,8'h3c); write_port(8'h5f,1); write_port(8'h1f,8'h80);
        check_sector(256,0);
        write_port(8'h1f,8'h80); accept_line(256,0);
        write_port(8'h1f,8'hd0);
        write_port(8'h7f,79); write_port(8'h1f,8'h18); wait(!busy);
        write_port(8'hff,8'h2c); write_port(8'h5f,16); write_port(8'h1f,8'h80);
        repeat(6) begin
            @(negedge clk);
            if ({issue,ok,valid,drq,err} !== 5'd0) $fatal(1,"FAIL stale line before drain");
        end
        respond(8'he0);
        check_sector(335,496);
        write_port(8'h1f,8'h80); accept_line(335,496);
        wait(intrq); @(negedge clk); port=8'h1f; rd=1;
        @(negedge clk);
        if (dout !== 8'h10) $fatal(1,"FAIL missing RNF on timeout %h",dout);
        rd=0; respond(8'hd0);
        write_port(8'h1f,8'h80); check_sector(335,496);
        // The FDC times out before DDR accepts. The old address must survive
        // the timeout and the start of a new command on a different sector.
        write_port(8'h1f,8'h80); wait(issue);
        while (!intrq) begin
            @(negedge clk);
            if ({issue,bank,line} !== {1'b1,11'd335,9'd496}) $fatal(1,"FAIL offer withdrawn");
        end
        port=8'h1f; rd=1; @(negedge clk);
        if (dout !== 8'h10) $fatal(1,"FAIL timeout before acceptance %h",dout);
        rd=0;
        write_port(8'h5f,15); write_port(8'h1f,8'h80);
        accept_line(335,496); respond(8'hd0);
        check_sector(335,480);
        $display("TRD-READER PASS"); $finish;
    end
    initial #500000 $fatal(1,"FAIL timeout LBA=%d bank=%d line=%d",lba,bank,line);
endmodule
