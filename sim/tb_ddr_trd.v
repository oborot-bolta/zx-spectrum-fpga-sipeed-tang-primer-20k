// Exercise both ends of each TRD bank and its low alias via the MIG ports.
`timescale 1ns / 1ps
`default_nettype none

module tb_ddr_trd;
    reg rst_n = 0, en = 0, wr = 0;
    reg [27:0] addr = 0;
    reg [127:0] wdata = 0;
    wire dc, calib, cmd_rdy, wrdy, rvalid, rend;
    wire [127:0] rdata;

    ddr3_mem u_mem (
        .clk_27(1'b0), .memory_clk(1'b0), .pll_lock(1'b1), .rst_n(rst_n),
        .clk_out(dc), .calib(calib),
        .app_addr(addr), .app_cmd(wr ? 3'd0 : 3'd1),
        .app_cmd_en(en), .app_cmd_rdy(cmd_rdy),
        .app_wdata(wdata), .app_wmask(16'd0), .app_wen(wr),
        .app_wend(wr), .app_wrdy(wrdy),
        .app_rdata(rdata), .app_rvalid(rvalid), .app_rend(rend)
    );

    always @(posedge dc) if (rst_n && ^{calib, cmd_rdy, wrdy, rvalid, rend} === 1'bx)
        $fatal(1, "FAIL X/Z on DDR control at addr=%h", addr);

    task access_line(input write_op, input [8:0] bank, input [8:0] line_no);
        reg [127:0] pattern;
        begin
            pattern = {4{14'h2aad, bank, line_no}};
            @(negedge dc);
            // 4096 16-bit words per bank, eight words per command.
            addr = {7'd0, bank, line_no, 3'd0};
            wdata = pattern;
            while (!cmd_rdy || (write_op && !wrdy)) @(negedge dc);
            en = 1;
            wr = write_op;
            @(posedge dc);
            if (!cmd_rdy || (write_op && !wrdy))
                $fatal(1, "FAIL command not accepted addr=%h", addr);
            @(negedge dc);
            en = 0;
            wr = 0;
            if (!write_op) begin
                while (rvalid !== 1'b1) @(negedge dc);
                if (rend !== 1'b1 || rdata !== pattern)
                    $fatal(1, "FAIL bank=%0d line=%0d addr=%h got=%h expected=%h rend=%b",
                           bank, line_no, addr, rdata, pattern, rend);
            end
        end
    endtask

    integer phase, b;
    initial begin
        repeat (4) @(negedge dc);
        rst_n = 1;
        wait (calib === 1'b1);
        // Complete all writes before checking any line, exposing aliasing.
        for (phase = 0; phase < 2; phase = phase + 1)
            for (b = 0; b < 80; b = b + 1) begin
                access_line(phase == 0, b,       9'd0);
                access_line(phase == 0, b,       9'd511);
                access_line(phase == 0, b + 256, 9'd0);
                access_line(phase == 0, b + 256, 9'd511);
            end
        $display("PASS tb_ddr_trd");
        $finish;
    end

    initial begin
        #200000;
        $fatal(1, "FAIL timeout phase=%0d addr=%h time=%0t", phase, addr, $time);
    end
endmodule

`default_nettype wire
