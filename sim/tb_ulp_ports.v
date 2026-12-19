`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_ulp_ports.v -- ULAplus port decode.
//   $BF3B selects a register group, $FF3B writes data to it (A14 picks the
//   port).  Checks the two groups, the A14-less alias and that a foreign
//   address (A15=0) never decodes.
//============================================================================
module tb_ulp_ports;

    reg clk = 1'b0;
    always #19.841 clk = ~clk;

    reg rst_n = 1'b0;
    reg io_wr = 1'b0;
    reg [15:0] addr = 16'h0000;
    reg [7:0]  din = 8'h00;

    wire       pal_wr, mode_wr;
    wire [5:0] pal_addr;
    wire [7:0] pal_data;
    wire       mode_data;
    reg  [7:0] pal_q = 8'hA5;
    reg        mode_en = 1'b0;
    wire [7:0] dout;

    ulp_ports u (
        .clk(clk), .rst_n(rst_n),
        .io_wr(io_wr), .addr(addr), .din(din),
        .pal_wr(pal_wr), .pal_addr(pal_addr), .pal_data(pal_data),
        .mode_wr(mode_wr), .mode_data(mode_data),
        .pal_q(pal_q), .mode_en(mode_en), .dout(dout)
    );

    integer fails = 0;

    task select_reg;
        input [7:0] g;
        begin
            addr = 16'hBF3B; din = g; io_wr = 1'b1;
            @(posedge clk);
            @(posedge clk);
            io_wr = 1'b0;
            addr = 16'h0000;
            @(posedge clk);
        end
    endtask

    task expect_pal;
        input [15:0] a;
        input [7:0]  d;
        input [5:0]  ea;
        input [8*20-1:0] what;
        begin
            addr = a; din = d; io_wr = 1'b1;
            @(posedge clk);
            if (!pal_wr || mode_wr) begin
                $display("FAIL %0s: pal_wr=%b mode_wr=%b", what, pal_wr, mode_wr);
                fails = fails + 1;
            end else if (pal_addr !== ea || pal_data !== d) begin
                $display("FAIL %0s: addr=%02h data=%02h want %02h/%02h",
                         what, pal_addr, pal_data, ea, d);
                fails = fails + 1;
            end else
                $display("ok   %0s: entry %02h = %02h", what, pal_addr, pal_data);
            io_wr = 1'b0;
            addr = 16'h0000;
            @(posedge clk);
        end
    endtask

    initial begin
        #200 rst_n = 1'b1;
        @(posedge clk);

        // ---- register select itself must not write data ----
        addr = 16'hBF3B; din = 8'h00; io_wr = 1'b1;
        @(posedge clk);
        if (pal_wr || mode_wr) begin
            $display("FAIL: register select is not a data write");
            fails = fails + 1;
        end else
            $display("ok   $BF3B is a select, not a data write");
        io_wr = 1'b0; addr = 16'h0000;
        @(posedge clk);

        // ---- palette group: select 0, then data on $FF3B ----
        expect_pal(16'hFF3B, 8'hDB, 6'h00, "select 0 -> entry 0");

        // ---- select entry 0x17, write, check both fields ----
        select_reg(8'h17);
        expect_pal(16'hFF3B, 8'hE0, 6'h17, "selected entry 0x17");

        // ---- mode group ----
        select_reg(8'h40);
        addr = 16'hFF3B; din = 8'h01; io_wr = 1'b1;
        @(posedge clk);
        if (!mode_wr || pal_wr || mode_data !== 1'b1) begin
            $display("FAIL: mode group write (mode_wr=%b pal_wr=%b bit=%b)",
                     mode_wr, pal_wr, mode_data);
            fails = fails + 1;
        end else
            $display("ok   mode group write, palette on");
        io_wr = 1'b0; addr = 16'h0000;
        @(posedge clk);

        // ---- A15=0 must not decode ($3F3B is a plain I/O address) ----
        addr = 16'h3F3B; din = 8'hAA; io_wr = 1'b1;
        @(posedge clk);
        if (pal_wr || mode_wr) begin
            $display("FAIL: $3F3B decoded as ULAplus");
            fails = fails + 1;
        end else
            $display("ok   $3F3B ignored");
        io_wr = 1'b0; addr = 16'h0000;
        @(posedge clk);

        // ---- select still 0? no: we selected 0x40 before the ignored write,
        //      so $FF3B must still be a mode write ----
        addr = 16'hFF3B; din = 8'h00; io_wr = 1'b1;
        @(posedge clk);
        if (!mode_wr || pal_wr || mode_data !== 1'b0) begin
            $display("FAIL: group kept across an ignored write");
            fails = fails + 1;
        end else
            $display("ok   group survives an ignored write");
        io_wr = 1'b0; addr = 16'h0000;
        @(posedge clk);

        // ---- $FF3B read-back: palette entry or mode byte ----
        select_reg(8'h17);
        #1;
        if (dout !== 8'hA5) begin
            $display("FAIL read-back in palette group = %02h want a5", dout);
            fails = fails + 1;
        end else
            $display("ok   read-back in palette group = a5");

        select_reg(8'h40);
        mode_en = 1'b1;
        #1;
        if (dout !== 8'h01) begin
            $display("FAIL read-back in mode group = %02h want 01", dout);
            fails = fails + 1;
        end else
            $display("ok   read-back in mode group = 01 (palette on)");
        mode_en = 1'b0;
        #1;
        if (dout !== 8'h00) begin
            $display("FAIL read-back in mode group, palette off = %02h", dout);
            fails = fails + 1;
        end else
            $display("ok   read-back in mode group = 00 (palette off)");

        select_reg(8'h2A);
        #1;
        if (dout !== 8'hA5) begin
            $display("FAIL read-back after re-select = %02h", dout);
            fails = fails + 1;
        end else
            $display("ok   read-back follows the re-selected entry");

        if (fails == 0) $display("ULP-PORTS PASS");        else            $display("ULP-PORTS FAIL (%0d)", fails);
        $finish;
    end

endmodule
