`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_cdc_mask.v -- toggle-handshake check for cdc_mask (60 -> 25.2 MHz).
//============================================================================
module tb_cdc_mask;

    reg clk_src = 1'b0;
    reg clk_dst = 1'b0;
    always #8.333  clk_src = ~clk_src;     // 60 MHz
    always #19.841 clk_dst = ~clk_dst;     // 25.2 MHz

    reg  [39:0] src_data = 40'd0;
    reg         src_tog  = 1'b0;
    wire        src_ack;
    wire [39:0] dst_data;
    wire        dst_tog;

    cdc_mask u (
        .clk_src (clk_src), .src_data (src_data), .src_tog (src_tog),
        .src_ack (src_ack),
        .clk_dst (clk_dst), .dst_data (dst_data), .dst_tog (dst_tog)
    );

    // The Kempston-mouse word is 24 bit: {x[7:0], y[7:0], btn[2:0], 5'b0}.
    // Same module, different WIDTH, so check that the parameter really shrinks
    // the data path and that the power-up values 31/85 cross unchanged.
    reg  [23:0] m_src = 24'd0;
    reg         m_tog = 1'b0;
    wire        m_ack;
    wire [23:0] m_dst;
    wire        m_dtog;

    cdc_mask #(.WIDTH(24)) um (
        .clk_src (clk_src), .src_data (m_src), .src_tog (m_tog),
        .src_ack (m_ack),
        .clk_dst (clk_dst), .dst_data (m_dst), .dst_tog (m_dtog)
    );

    integer fails = 0;

    task send;
        input [39:0] d;
        begin
            // same contract usb_host uses: wait for ack == tog, then push
            while (src_tog !== src_ack) @(posedge clk_src);
            @(posedge clk_src);
            src_data <= d;
            src_tog  <= ~src_tog;
        end
    endtask

    task expect;
        input [39:0] d;
        integer n;
        begin
            n = 0;
            while (dst_data !== d && n < 200) begin
                @(posedge clk_dst);
                n = n + 1;
            end
            if (dst_data !== d) begin
                $display("FAIL dst=%010x want=%010x", dst_data, d);
                fails = fails + 1;
            end else
                $display("ok   dst=%010x after %0d dst clocks", dst_data, n);
        end
    endtask

    task msend;
        input [23:0] d;
        begin
            while (m_tog !== m_ack) @(posedge clk_src);
            @(posedge clk_src);
            m_src <= d;
            m_tog <= ~m_tog;
        end
    endtask

    task mexpect;
        input [23:0] d;
        integer n;
        begin
            n = 0;
            while (m_dst !== d && n < 200) begin
                @(posedge clk_dst);
                n = n + 1;
            end
            if (m_dst !== d) begin
                $display("FAIL mouse dst=%06x want=%06x", m_dst, d);
                fails = fails + 1;
            end else
                $display("ok   mouse dst=%06x after %0d dst clocks", m_dst, n);
        end
    endtask

    initial begin
        #1000;
        send(40'h00_0000_0020); expect(40'h00_0000_0020);
        send(40'h01_0400_0000); expect(40'h01_0400_0000);
        send(40'h00_0000_0000); expect(40'h00_0000_0000);
        send(40'hFF_FFFF_FFFF); expect(40'hFF_FFFF_FFFF);
        msend(24'h1F_55_00);   mexpect(24'h1F_55_00);   // power-up 31/85
        msend(24'h00_05_F8);   mexpect(24'h00_05_F8);   // wrap around 0
        msend(24'hFF_FA_E0);   mexpect(24'hFF_FA_E0);   // negative steps
        if (fails == 0) $display("CDC PASS"); else $display("CDC FAIL %0d", fails);
        $finish;
    end

endmodule

`default_nettype wire
