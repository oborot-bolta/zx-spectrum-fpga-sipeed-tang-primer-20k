`timescale 1ns/1ps
`default_nettype none
module tb_div_service;
    reg clk = 0, rst_n = 0;
    always #20 clk = ~clk;
    reg [15:0] addr = 16'h2000;
    reg [7:0] din = 0;
    reg nRD = 1, nWR = 1;
    wire [7:0] q, rr, ra, wr, wa;
    wire [31:0] counts = {rr,ra,wr,wa};
    wire wait_n, cold_ready, ok;
    reg valid = 0, write = 0;
    reg [10:0] bank = 256;
    reg [8:0] row = 0;
    reg [127:0] data = 0;
    wire ready, done;
    wire [127:0] result;
    wire dc, calib, en, crdy, wen, wend, wrdy, rv;
    wire [27:0] a;
    wire [2:0] cmd;
    wire [127:0] wd, rd;
    wire [15:0] mask;

    div_ram #(.SVC_EN(1), .COLD_LAST(17'd15)) dut (
        .clk(clk), .rst_n(rst_n), .sel(1'b1), .mapram(1'b0), .bank(6'd0),
        .sys_sel(1'b0), .sys_bank(7'd0), .addr(addr), .din(din),
        .nMREQ(nRD & nWR), .nRD(nRD), .nWR(nWR), .q(q), .wait_n(wait_n),
        .st_rd_req(rr), .st_rd_ack(ra), .st_wr_req(wr), .st_wr_ack(wa),
        .svc_valid(valid), .svc_ready(ready), .svc_write(write),
        .svc_bank(bank), .svc_line(row), .svc_wdata(data),
        .svc_done(done), .svc_rdata(result), .dbg_ddr_ok(ok),
        .cold_ready(cold_ready), .calib(calib), .dc(dc), .dc_rst_n(rst_n),
        .app_addr(a), .app_cmd(cmd), .app_cmd_en(en), .app_cmd_rdy(crdy),
        .app_wdata(wd), .app_wmask(mask), .app_wen(wen), .app_wend(wend),
        .app_wrdy(wrdy), .app_rdata(rd), .app_rvalid(rv));
    ddr3_mem #(.LAT(16)) mem (
        .clk_27(1'b0), .memory_clk(1'b0), .pll_lock(1'b1), .rst_n(rst_n),
        .clk_out(dc), .calib(calib), .app_addr(a), .app_cmd(cmd),
        .app_cmd_en(en), .app_cmd_rdy(crdy), .app_wdata(wd), .app_wmask(mask),
        .app_wen(wen), .app_wend(wend), .app_wrdy(wrdy),
        .app_rdata(rd), .app_rvalid(rv));

    localparam [127:0] LO = 128'h0123456789abcdef_fedcba9876543210;
    localparam [127:0] HI = 128'hffeeddccbbaa9988_7766554433221100;
    integer accepted = 0, completed = 0, bursts = 0;
    reg [27:0] expected_addr;
    reg [127:0] expected_data;
    reg expected_write;
    always @(posedge clk) if (rst_n) begin
        if (done) begin
            if (completed == accepted || bursts != accepted) $fatal(1,"unexpected done");
            completed = completed + 1;
        end
        if (ready && (!cold_ready || !ok || accepted != completed ||
                      !dut.q_empty || dut.rd_miss || dut.wr_new))
            $fatal(1,"ready during cold/busy/CPU request");
        if (valid && ready) begin
            accepted = accepted + 1;
            expected_addr = bank * 4096 + row * 8;
            expected_write = write;
            expected_data = data;
        end
    end
    always @(posedge dc) if (en && dut.cold_done) begin
        if (accepted != completed) begin
            bursts = bursts + 1;
            if (bursts != accepted || a !== expected_addr || cmd !== (expected_write ? 3'd0 : 3'd1))
                $fatal(1,"service burst addr=%h expected=%h cmd=%h", a,expected_addr,cmd);
            if (expected_write && (mask !== 0 || wd !== expected_data))
                $fatal(1,"wrong service data/mask");
        end else if (a >= 28'd128 || (wen && mask == 0))
            $fatal(1,"unexpected CPU burst at %h",a);
    end

    // Drive on falling edges. Poison all inputs immediately after acceptance.
    task issue(input op, input [10:0] b, input [8:0] l, input [127:0] d);
        begin
            valid = 1; write = op; bank = b; row = l; data = d;
            @(posedge clk);
            while (ready !== 1'b1) @(posedge clk);
            @(negedge clk);
            valid = 0; write = ~op; bank = 257; row = ~l; data = ~d;
        end
    endtask
    task finish_svc(input check_read, input [127:0] expected);
        begin
            while (done !== 1'b1) @(negedge clk);
            if (check_read && result !== expected) $fatal(1,"read %h expected %h",result,expected);
            @(negedge clk);
            if (done !== 1'b0) $fatal(1,"done wider than one clock");
        end
    endtask
    task reject(input [10:0] b);
        begin
            bank = b; valid = 1; write = 1; data = LO;
            repeat (3) begin
                @(posedge clk);
                if (ready !== 0 || done !== 0 || dut.m_busy !== 0) $fatal(1,"illegal bank %d",b);
            end
            @(negedge clk); valid = 0;
        end
    endtask
    task read_cpu(input [15:0] at_addr, input miss, input [7:0] expected);
        begin
            addr = at_addr; nRD = 0;
            @(posedge clk);
            if (wait_n !== !miss) $fatal(1,"CPU wait at %h",addr);
            while (wait_n !== 1'b1) @(posedge clk);
            @(negedge clk);
            if (q !== expected) $fatal(1,"CPU %h read %h expected %h",addr,q,expected);
            nRD = 1;
            @(negedge clk);
        end
    endtask

    initial #100000 $fatal(1,"timeout accepted=%d completed=%d",accepted,completed);
    initial begin
        repeat (4) @(negedge clk);
        rst_n = 1;
        issue(1,256,0,LO); // held through calibration and wipe
        finish_svc(0,0);
        reject(0); reject(255); reject(416); reject(511); reject(512); reject(768); reject(2047);
        issue(1,415,511,LO); finish_svc(0,0);
        issue(0,415,511,0); finish_svc(1,LO);
        issue(1,335,511,HI); finish_svc(0,0);
        if (counts !== 0) $fatal(1,"service writes counted as CPU");

        // CPU enqueue and service valid on the same edge, then FIFO drain.
        addr = 16'h2003; din = 8'ha5; nWR = 0;
        fork
            begin
                @(posedge clk);
                if (ready !== 0 || wait_n !== 1) $fatal(1,"CPU priority");
                @(negedge clk); nWR = 1;
            end
            issue(0,335,511,0);
        join
        if (counts !== 32'h00000101) $fatal(1,"CPU write did not drain");
        finish_svc(1,HI);
        read_cpu(16'h2003,1,8'ha5);

        // Patch the cached byte exactly on service read ack (fill_now hazard).
        issue(0,256,0,0);
        while (dut.ack_ff[1] == dut.ack_seen) @(negedge clk);
        if (dut.fill_now !== 0) $fatal(1,"service ack classified as fill");
        addr = 16'h2004; din = 8'h3c; nWR = 0;
        @(negedge clk); nWR = 1;
        if (done !== 1 || counts !== 32'h01010201 || dut.tag_upd !== 0)
            $fatal(1,"service ack affected CPU state");
        finish_svc(1,LO);
        read_cpu(16'h2004,0,8'h3c);
        read_cpu(16'h2003,0,8'ha5);

        // A pending CPU miss must stay stalled through the service response.
        issue(0,335,511,0);
        addr = 16'h2013; nRD = 0;
        while (done !== 1'b1) begin
            @(negedge clk);
            if (wait_n !== 0 || dut.rd_pend !== 1 || dut.tag !== 0 ||
                counts !== 32'h02010202) $fatal(1,"premature CPU completion");
        end
        finish_svc(1,HI);
        while (wait_n !== 1'b1) @(posedge clk);
        @(negedge clk);
        if (q !== 0) $fatal(1,"foreign CPU data");
        nRD = 1;
        @(negedge clk);
        read_cpu(16'h2004,1,8'h3c);
        read_cpu(16'h2003,0,8'ha5);
        if (accepted != 7 || completed != 7 || counts !== 32'h03030202 || !ok)
            $fatal(1,"final service=%d/%d CPU=%h",accepted,completed,counts);
        $display("PASS tb_div_service service=%0d CPU=%h",completed,counts);
        $finish;
    end
endmodule
`default_nettype wire
