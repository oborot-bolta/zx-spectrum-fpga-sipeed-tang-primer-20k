`timescale 1ns/1ps
module tb_sd_park;
    reg clk=0, rst_n=0, start=0;
    always #5 clk=~clk;
    wire sck, done, ref_sck, ref_done, cs, mosi, host_start, release_bus;
    wire ready, failed, released, req, bv, bd, pause_data, offer, image_ok;
    wire [31:0] lba;
    wire [7:0] data;
    sd_park dut(clk,rst_n,start,sck,done);
    trd_boot #(.PRELOAD(0)) loader(.clk(clk),.rst_n(rst_n),.start(start),
        .ready(ready),.failed(failed),.released(released),.host_start(host_start),
        .release_bus(release_bus),.read_req(req),.read_lba(lba),.byte_valid(bv),
        .byte_data(data),.block_done(bd),.svc_ready(1'b1),.svc_done(1'b0),
        .svc_valid(offer),.disk_valid(image_ok),.done(ref_done),.pause_data(pause_data));
    sd_host host(.clk(clk),.rst_n(rst_n),.start(host_start),.release_bus(release_bus),
        .sd_miso(1'b0),.sd_clk(ref_sck),.sd_cs(cs),.sd_mosi(mosi),.ready(ready),
        .failed(failed),.released(released),.read_req(req),.read_lba(lba),
        .byte_valid(bv),.byte_data(data),.block_done(bd),.pause_data(pause_data));
    integer edges;
    always @(posedge sck or negedge rst_n) if (!rst_n) edges=0; else edges=edges+1;
    always @(negedge clk) begin
        if ({sck,done} !== {ref_sck,ref_done} || {cs,mosi,host_start,offer,image_ok} !== 5'b11000)
            $fatal(1,"SPI mismatch t=%t %b%b vs %b%b",$time,sck,done,ref_sck,ref_done);
    end
    integer cut;
    initial begin
        for (cut=0;cut<=517;cut=cut+1) begin
            @(negedge clk); #1; rst_n=0; start=0;
            repeat(2) @(negedge clk);
            rst_n=1;
            repeat(3) @(negedge clk);
            start=1;
            @(negedge clk); start=cut[0];
            repeat(cut) @(negedge clk);
            #2; rst_n=0;
            #1; if ({sck,done} !== 2'b00) $fatal(1,"asynchronous reset");
        end
        @(negedge clk); rst_n=1; start=1;
        @(negedge clk); start=0;
        repeat(600) @(negedge clk);
        if (!done || edges!==8) $fatal(1,"tail count %d",edges);
        $display("SD-PARK PASS"); $finish;
    end
endmodule
