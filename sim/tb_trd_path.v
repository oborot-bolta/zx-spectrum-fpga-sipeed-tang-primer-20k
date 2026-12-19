`timescale 1ns/1ps
`default_nettype none
// Boot writer and sector reader share the actual div_ram mailbox in two phases.
module tb_trd_path;
    reg clk=0, rst_n=0, loading=1, offer=0;
    always #20 clk=~clk;
    reg [11:0] sector=0;
    reg [3:0] chunk=0;
    reg [127:0] pattern=0;
    wire dc,calib,en,crdy,wen,wend,wrdy,rv,cold,ok,ready,done,issue;
    wire [27:0] a;
    wire [2:0] cmd;
    wire [127:0] wd,rd,line_data;
    wire [15:0] mask;
    wire [10:0] bank;
    wire [8:0] line;
    wire [19:0] write_row = 20'd131072 + {sector,chunk};
    div_ram #(.SVC_EN(1),.COLD_LAST(17'd15)) bridge(
        .clk(clk),.rst_n(rst_n),.sel(1'b0),.mapram(1'b0),.bank(6'd0),
        .sys_sel(1'b0),.sys_bank(7'd0),.addr(16'd0),.din(8'd0),
        .nMREQ(1'b1),.nRD(1'b1),.nWR(1'b1),
        .svc_valid(loading ? offer : issue),.svc_ready(ready),.svc_write(loading),
        .svc_bank(loading ? write_row[19:9] : bank),
        .svc_line(loading ? write_row[8:0] : line),.svc_wdata(pattern),
        .svc_done(done),.svc_rdata(line_data),.dbg_ddr_ok(ok),.cold_ready(cold),
        .calib(calib),.dc(dc),.dc_rst_n(rst_n),.app_addr(a),.app_cmd(cmd),
        .app_cmd_en(en),.app_cmd_rdy(crdy),.app_wdata(wd),.app_wmask(mask),
        .app_wen(wen),.app_wend(wend),.app_wrdy(wrdy),.app_rdata(rd),.app_rvalid(rv));
    ddr3_mem #(.LAT(16)) mem(
        .clk_27(1'b0),.memory_clk(1'b0),.pll_lock(1'b1),.rst_n(rst_n),
        .clk_out(dc),.calib(calib),.app_addr(a),.app_cmd(cmd),.app_cmd_en(en),
        .app_cmd_rdy(crdy),.app_wdata(wd),.app_wmask(mask),.app_wen(wen),
        .app_wend(wend),.app_wrdy(wrdy),.app_rdata(rd),.app_rvalid(rv));
    reg io_rd=0,io_wr=0;
    reg [7:0] port=0,din=0;
    wire req,act,ack,found,err,valid,busy;
    wire [11:0] lba;
    wire [7:0] data,dout;
    vg93 fdc(.clk(clk),.rst_n(rst_n),.io_rd(io_rd),.io_wr(io_wr),.sel(1'b1),
        .port(port),.din(din),.dout(dout),.disk_valid(!loading),.ddr_ok(ok),
        .sec_req(req),.sec_act(act),.sec_lba(lba),.sec_ok(found),.sec_err(err),
        .sec_ack(ack),.sec_data(data),.sec_valid(valid),.busy(busy));
    trd_reader reader(.clk(clk),.rst_n(rst_n),.disk_ready(!loading && ok),
        .sec_req(req),.sec_act(act),.sec_ack(ack),.sec_lba(lba),.sec_ok(found),
        .sec_err(err),.sec_valid(valid),.sec_data(data),.svc_valid(issue),
        .svc_ready(!loading && ready),.svc_done(!loading && done),
        .svc_rdata(line_data),.svc_bank(bank),.svc_line(line));
    task preload(input [11:0] s,input [7:0] seed);
        integer i,j;
        begin
            for(i=0;i<16;i=i+1) begin
                @(negedge clk); sector=s; chunk=i;
                for(j=0;j<16;j=j+1) pattern[8*j+:8]=seed+16*i+j;
                offer=1;
                @(posedge clk); while(ready !== 1'b1) @(posedge clk);
                @(negedge clk); offer=0;
                wait(done === 1'b1);
            end
        end
    endtask
    task put(input [7:0] p,input [7:0] v);
        begin
            @(negedge clk); port=p; din=v; io_wr=1;
            @(negedge clk); io_wr=0;
        end
    endtask
    task get_byte(input [7:0] p,output [7:0] v);
        begin
            @(negedge clk); port=p; io_rd=1;
            repeat(12) @(negedge clk);
            v=dout; io_rd=0;
        end
    endtask
    task check_sector(input [7:0] cyl,sys,s,seed);
        integer k;
        reg [7:0] v,expected;
        begin
            put(8'hff,sys); put(8'h7f,cyl); put(8'h1f,8'h18); wait(!busy);
            put(8'h5f,s); put(8'h1f,8'h80); k=0;
            get_byte(8'hff,v);
            while(v===8'h3f || v===8'h7f) begin
                if(v[6]) begin
                    get_byte(8'h7f,v); expected=seed+k;
                    if(k>=256 || v!==expected) $fatal(1,"FAIL byte %d got %h expected %h",k,v,expected);
                    k=k+1;
                end
                get_byte(8'hff,v);
            end
            if(k!=256 || v!==8'hbf) $fatal(1,"FAIL count=%d system=%h",k,v);
            get_byte(8'h1f,v);
            if(v!==0) $fatal(1,"FAIL status %h",v);
        end
    endtask
    initial begin
        repeat(5) @(negedge clk); rst_n=1;
        wait(cold && ok);
        preload(0,8'h12); preload(8,8'h39); preload(2559,8'ha5);
        @(negedge clk); loading=0;
        check_sector(0,8'h3c,9,8'h39);
        check_sector(79,8'h2c,16,8'ha5);
        check_sector(0,8'h3c,1,8'h12);
        $display("TRD-PATH PASS 768 bytes"); $finish;
    end
    initial #3000000 $fatal(1,"FAIL timeout loading=%b lba=%d",loading,lba);
endmodule
`default_nettype wire
