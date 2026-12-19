`timescale 1ns/1ps
`default_nettype none
// Streams a 32 KiB image through rtl/gs_load.v into page 0 exactly like
// board/gs_load.asm does: start, one byte per poll, commit.  The bridge,
// div_ram and the DDR3 model are the real ones, so this also checks that the
// loader's byte writes land in banks 416..419 and that the bridge read path
// returns them.  The GS CPU is not instantiated: the reset gate is checked on
// bios_ok, which is the same signal the top uses.
module tb_gs_load;
    reg clk=0, rst_n=0;
    always #20 clk = ~clk;

    // ---- host side (the ZX program) ----
    reg cmd_sel=0, data_sel=0;
    reg [7:0] cmd=0, din=0;
    // ---- a second user of the bridge for the readback checks ----
    reg tb_req=0, tb_wr=0;
    reg [20:0] tb_addr=0;
    reg [7:0] tb_din=0;
    // ---- injected bridge fault (the real sticky DDR fault is tested in
    //      tb_gs_service; here only the loader's reaction matters) ----
    reg tb_fault=0;

    wire ld_req, ld_wr_real;
    wire [20:0] ld_addr;
    wire [7:0] ld_wdata, ld_status;
    wire bios_ok;
    wire gs_req = tb_req | ld_req;
    wire gs_write = tb_req ? tb_wr : 1'b1;
    wire [20:0] gs_addr = tb_req ? tb_addr : ld_addr;
    wire [7:0] gs_din = tb_req ? tb_din : ld_wdata;

    wire [7:0] dout, q, status;
    wire stall, err, tr, td, valid, ready, op, done, wait_n, cold, ok;
    wire [10:0] bank;
    wire [8:0] row;
    wire [127:0] data, result, tout;
    wire dc, calib, en, crdy, wen, wend, wrdy, rv;
    wire [27:0] a;
    wire [2:0] cmd_ddr;
    wire [127:0] wd, rd;
    wire [15:0] mask;
    wire fault = status[7] | tb_fault;

    gs_service bridge(.clk(clk),.rst_n(rst_n),.ddr_fault(fault),
        .gs_req(gs_req),.gs_write(gs_write),.gs_addr(gs_addr),.gs_din(gs_din),
        .gs_wait(stall),.gs_error(err),.gs_dout(dout),
        .tr_valid(1'b0),.tr_write(1'b0),.tr_bank(11'd0),.tr_line(9'd0),
        .tr_wdata(128'd0),.tr_ready(tr),.tr_done(td),.tr_rdata(tout),
        .svc_valid(valid),.svc_ready(ready),.svc_write(op),.svc_bank(bank),
        .svc_line(row),.svc_wdata(data),.svc_done(done),.svc_rdata(result));
    gs_load u_load(.clk(clk),.rst_n(rst_n),
        .cmd_sel(cmd_sel),.cmd(cmd),.data_sel(data_sel),.din(din),
        .gs_wait(stall),.gs_error(err),
        .req(ld_req),.addr(ld_addr),.wdata(ld_wdata),
        .status(ld_status),.bios_ok(bios_ok));
    div_ram #(.SVC_EN(1),.GS_EN(1),.COLD_LAST(17'd15)) dut (
        .clk(clk),.rst_n(rst_n),.sel(1'b1),.mapram(1'b0),.bank(6'd0),
        .sys_sel(1'b0),.sys_bank(7'd0),.addr(16'h2003),.din(8'ha5),
        .nMREQ(1'b1),.nRD(1'b1),.nWR(1'b1),.q(q),.wait_n(wait_n),
        .svc_valid(valid),.svc_ready(ready),.svc_write(op),.svc_bank(bank),
        .svc_line(row),.svc_wdata(data),.svc_done(done),.svc_rdata(result),
        .st_stat(status),.dbg_ddr_ok(ok),.cold_ready(cold),.calib(calib),
        .dc(dc),.dc_rst_n(rst_n),
        .app_addr(a),.app_cmd(cmd_ddr),.app_cmd_en(en),.app_cmd_rdy(crdy),
        .app_wdata(wd),.app_wmask(mask),.app_wen(wen),.app_wend(wend),
        .app_wrdy(wrdy),.app_rdata(rd),.app_rvalid(rv));
    ddr3_mem #(.LAT(4),.GS_EN(1),.STALL(1)) mem (
        .clk_27(1'b0),.memory_clk(1'b0),.pll_lock(1'b1),.rst_n(rst_n),
        .clk_out(dc),.calib(calib),.app_addr(a),.app_cmd(cmd_ddr),
        .app_cmd_en(en),.app_cmd_rdy(crdy),.app_wdata(wd),.app_wmask(mask),
        .app_wen(wen),.app_wend(wend),.app_wrdy(wrdy),.app_rdata(rd),
        .app_rvalid(rv));

    localparam integer N = 32768;
    localparam integer FIRST = 416*512;
    reg [7:0] ref1 [0:N-1];
    reg [7:0] ref2 [0:N-1];
    integer i, k, written;

    task command(input [7:0] value);
        begin
            while (ld_status[0] !== 1'b0) @(posedge clk);
            @(negedge clk); cmd_sel=1; cmd=value;
            @(posedge clk);
            @(negedge clk); cmd_sel=0;
            repeat (2) @(posedge clk);
        end
    endtask

    task put(input [7:0] value);
        integer guard;
        begin
            if (ld_status[0] !== 1'b0) $fatal(1,"put() called while busy");
            @(negedge clk); data_sel=1; din=value;
            @(posedge clk);
            @(negedge clk); data_sel=0;
            guard = 0;
            while (ld_status[0] !== 1'b0) begin
                @(posedge clk);
                guard = guard + 1;
                if (guard > 4000) $fatal(1,"preload busy stuck at %0d", written);
            end
            written = written + 1;
        end
    endtask

    task read_byte(input [20:0] offset, input [7:0] want);
        integer guard;
        begin
            @(negedge clk); tb_req=1; tb_wr=0; tb_addr=offset;
            @(posedge clk);
            guard = 0;
            while (stall === 1) begin
                @(posedge clk); guard = guard + 1;
                if (guard > 4000) $fatal(1,"read %h stuck",offset);
            end
            if (dout !== want) $fatal(1,"read %h = %h want %h",offset,dout,want);
            @(negedge clk); tb_req=0;
            repeat (2) @(posedge clk);
        end
    endtask

    // Compare the whole DDR copy with ref1.
    task check_image;
        reg [127:0] line;
        begin
            for (k=0;k<N/16;k=k+1) begin
                line = 128'd0;
                for (i=15;i>=0;i=i-1) line = {line[119:0],ref1[16*k+i]};
                if (mem.mem[FIRST+k] !== line)
                    $fatal(1,"DDR line %0d = %h want %h",k,mem.mem[FIRST+k],line);
            end
        end
    endtask

    initial #120000000 $fatal(1,"timeout written=%0d",written);
    initial begin
        for (i=0;i<N;i=i+1) begin
            ref1[i] = (i*37 + (i>>5) + 8'h11) & 8'hff;
            ref2[i] = (i*11 + (i>>3) + 8'hc4) & 8'hff;
        end
        mem.mem[FIRST] = 128'hdeadbeef_00000000_55555555_aaaaaaaa; // old BIOS
        repeat (4) @(negedge clk);
        rst_n = 1;
        wait (cold && ok); @(negedge clk);
        if (bios_ok !== 1'b0 || ld_status !== 8'hA0)
            $fatal(1,"reset status %h bios=%b",ld_status,bios_ok);

        // A byte written while the previous one is still in the bridge must be
        // dropped, not counted: otherwise the stream would shift by one.
        command(8'h51);
        written = 0;
        @(negedge clk); data_sel=1; din=ref1[0];
        @(posedge clk);
        @(negedge clk); data_sel=0;
        @(negedge clk); data_sel=1; din=ref1[1];   // busy: must be ignored
        @(posedge clk);
        @(negedge clk); data_sel=0;
        while (ld_status[0] !== 1'b0) @(posedge clk);
        repeat (2) @(posedge clk);
        if (u_load.count !== 16'd1) $fatal(1,"busy guard count=%0d",u_load.count);
        // A $51 that lands while the byte is still in the bridge is dropped:
        // the host must poll busy before any port access (doc/TESTS.md).
        @(negedge clk); data_sel=1; din=ref1[1];
        @(posedge clk);
        @(negedge clk); data_sel=0; cmd_sel=1; cmd=8'h51;
        @(posedge clk);
        @(negedge clk); cmd_sel=0;
        while (ld_status[0] !== 1'b0) @(posedge clk);
        repeat (2) @(posedge clk);
        if (u_load.count !== 16'd2 || bios_ok !== 1'b0)
            $fatal(1,"$51 inside busy: count=%0d",u_load.count);
        command(8'h51);                            // real restart
        put(ref1[0]);
        command(8'hac);                            // 1 byte is not full
        if (bios_ok !== 1'b0 || ld_status[3] !== 1'b0)
            $fatal(1,"commit accepted a short image");

        // A bridge error must stop the count and block the commit.
        command(8'h51);
        put(ref2[0]); put(ref2[1]); put(ref2[2]);
        tb_fault = 1;
        put(ref2[3]);
        if (ld_status[2] !== 1'b1 || u_load.count !== 16'd3)
            $fatal(1,"fault status %h count=%0d",ld_status,u_load.count);
        put(ref2[4]);                              // ignored after an error
        if (u_load.count !== 16'd3) $fatal(1,"count after error %0d",u_load.count);
        command(8'hac);
        if (bios_ok !== 1'b0) $fatal(1,"commit after error");
        tb_fault = 0;

        // Full image, commit, readback.
        command(8'h51);
        written = 0;
        for (i=0;i<N;i=i+1) put(ref1[i]);
        if (ld_status !== 8'hA2)
            $fatal(1,"full status %h (want A2: full, no commit)",ld_status);
        command(8'hac);
        if (ld_status !== 8'hAA || bios_ok !== 1'b1)
            $fatal(1,"commit status %h bios=%b",ld_status,bios_ok);
        check_image();
        read_byte(21'd0, ref1[0]);
        read_byte(21'd1, ref1[1]);
        read_byte(21'd32767, ref1[32767]);
        read_byte(21'h1234, ref1[21'h1234]);

        // A committed loader ignores further data and a second commit.
        put(ref2[5]);
        if (u_load.count !== 16'd32768) $fatal(1,"count moved after commit");
        command(8'hac);
        if (bios_ok !== 1'b1) $fatal(1,"second commit");

        // ZX reset: bios_ok and the DDR copy survive, but the loader is
        // disarmed (rtl/gs_load.v: a stray $B7 write after a successful load
        // must not overwrite byte 0 of the running BIOS).
        @(negedge clk); rst_n=0;
        repeat (4) @(negedge clk);
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        if (bios_ok !== 1'b1 || ld_status !== 8'hA8)
            $fatal(1,"post-reset status %h bios=%b",ld_status,bios_ok);
        put(ref2[6]);
        if (u_load.count !== 16'd0) $fatal(1,"disarmed count=%0d",u_load.count);
        check_image();
        read_byte(21'd0, ref1[0]);

        // Restart clears the release until the new image is complete.
        command(8'h51);
        if (bios_ok !== 1'b0 || ld_status !== 8'hA0)
            $fatal(1,"restart status %h",ld_status);
        put(ref2[0]);
        command(8'hac);
        if (bios_ok !== 1'b0) $fatal(1,"restart committed early");

        $display("PASS tb_gs_load bytes=%0d",written);
        $finish;
    end
endmodule
`default_nettype wire
