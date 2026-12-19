`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_ula_plus.v -- ULAplus v1.1 CLUT: power-on palette, GRB->RGB565 scaling,
// port writes (register select + data), mode bit.  Unit level: the two read
// ports are driven directly with palette indices.
//============================================================================
module tb_ula_plus;

    reg clk = 1'b0;
    always #19.841 clk = ~clk;         // 25.2 MHz

    reg rst_n = 1'b0;

    reg        wr = 1'b0;
    reg [5:0]  addr = 6'd0;
    reg [7:0]  data = 8'd0;
    reg        mode_wr = 1'b0;
    reg        mode = 1'b0;

    reg  [5:0]  idx_a = 6'd0;
    reg  [5:0]  idx_b = 6'd0;
    wire [15:0] rgb_a, rgb_b;
    reg  [5:0]  rd_idx = 6'd0;
    wire [7:0]  rd_data;
    wire        en;

    ula_plus u (
        .clk(clk), .rst_n(rst_n),
        .wr(wr), .addr(addr), .data(data),
        .mode_wr(mode_wr), .mode_data(mode),
        .idx_a(idx_a), .idx_b(idx_b), .rgb_a(rgb_a), .rgb_b(rgb_b),
        .rd_idx(rd_idx), .rd_data(rd_data),
        .enabled(en)
    );

    integer fails = 0;
    integer j;
    reg [7:0] defaults [0:63];
    function [15:0] rgb565;
        input [7:0] c;
        begin
            rgb565={c[4:2],c[4:3],c[7:5],c[7:5],c[1:0],|c[1:0],c[1:0]};
        end
    endfunction
    task verify_slot;
        input [5:0] slot;
        input [7:0] want;
        begin
            rd_idx=slot; idx_a=slot; idx_b=slot; #1;
            if ({rd_data,rgb_a,rgb_b} !== {want,rgb565(want),rgb565(want)})
                $fatal(1,"palette ports %d",slot);
        end
    endtask

    task check;
        input [5:0]  i;
        input [15:0] want;
        input [8*32-1:0] what;
        begin
            idx_a = i;
            #1;
            if (rgb_a !== want) begin
                $display("FAIL %0s idx=%02h rgb=%04h want=%04h", what, i, rgb_a, want);
                fails = fails + 1;
            end else
                $display("ok   %0s idx=%02h rgb=%04h", what, i, rgb_a);
        end
    endtask

    task set_entry;
        input [5:0] a;
        input [7:0] d;
        begin
            addr = a; wr = 1'b1; data = d;
            @(posedge clk);
            @(posedge clk);
            wr = 1'b0;
            @(posedge clk);
        end
    endtask

    initial begin
        #200 rst_n = 1'b1;
        @(posedge clk);

        // ---- power-on palette (spec "standard palette") ----
        // entry = {FLASH,BRIGHT,PAPER,COLOUR}; defaults ignore PAPER and use
        // colours 6/7 (normal/bright), blue 2/3, FLASH entries reversed.
        check(6'h00, 16'h0000, "normal ink black");
        check(6'h07, 16'hDEDF, "normal white");
        check(6'h17, 16'hFFFF, "bright white");
        check(6'h18, 16'h0000, "bright paper black");
        check(6'h12, 16'hF800, "bright red");
        check(6'h20, 16'hDEDF, "flash 0 -> colour 7 (white)");
        check(6'h27, 16'h0000, "flash 7 -> colour 0 (black)");

        // ---- raw default bytes = the spec's standard palette ----
        rd_idx = 6'h01; #1;
        if (rd_data !== 8'h02) begin
            $display("FAIL default ink 1 = %02h want 02", rd_data); fails = fails + 1;
        end else $display("ok   default ink 1 = 02 (blue)");
        rd_idx = 6'h03; #1;
        if (rd_data !== 8'h1B) begin
            $display("FAIL default ink 3 = %02h want 1b", rd_data); fails = fails + 1;
        end else $display("ok   default ink 3 = 1b (magenta)");
        rd_idx = 6'h13; #1;
        if (rd_data !== 8'h1F) begin
            $display("FAIL default bright ink 3 = %02h want 1f", rd_data); fails = fails + 1;
        end else $display("ok   default bright ink 3 = 1f");
        rd_idx = 6'h20; #1;
        if (rd_data !== 8'hDB) begin
            $display("FAIL default flash ink 0 = %02h want db", rd_data); fails = fails + 1;
        end else $display("ok   default flash ink 0 = db (reversed white)");
        rd_idx = 6'd0;

        // ---- two ports really are independent ----
        idx_a = 6'h17; idx_b = 6'h12;
        #1;
        if (rgb_a !== 16'hFFFF || rgb_b !== 16'hF800) begin
            $display("FAIL ports a=%04h b=%04h", rgb_a, rgb_b);
            fails = fails + 1;
        end else
            $display("ok   independent ports a=%04h b=%04h", rgb_a, rgb_b);

        // ---- write one entry, neighbours must not move ----
        set_entry(6'h17, 8'hE0);                 // G=7 -> pure green
        check(6'h17, 16'h07E0, "written green");
        check(6'h07, 16'hDEDF, "neighbour untouched");

        // ---- $FF3B read-back returns the entry $BF3B selected ----
        rd_idx = 6'h17; #1;
        if (rd_data !== 8'hE0) begin
            $display("FAIL read-back 0x17 = %02h want e0", rd_data); fails = fails + 1;
        end else $display("ok   read-back 0x17 = e0");
        rd_idx = 6'h07; #1;
        if (rd_data !== 8'hDB) begin
            $display("FAIL read-back 0x07 = %02h want db", rd_data); fails = fails + 1;
        end else $display("ok   read-back 0x07 = db");
        rd_idx = 6'd0;

        // ---- mode bit ----
        if (en !== 1'b0) begin
            $display("FAIL enabled after reset");
            fails = fails + 1;
        end
        mode = 1'b1; mode_wr = 1'b1;
        @(posedge clk);
        @(posedge clk);
        mode_wr = 1'b0;
        @(posedge clk);
        if (en !== 1'b1) begin
            $display("FAIL mode did not enable");
            fails = fails + 1;
        end else
            $display("ok   mode enabled");
        check(6'h17, 16'h07E0, "palette kept while enabled");

        mode = 1'b0; mode_wr = 1'b1;
        @(posedge clk);
        @(posedge clk);
        mode_wr = 1'b0;
        @(posedge clk);
        if (en !== 1'b0) begin
            $display("FAIL mode did not disable");
            fails = fails + 1;
        end else
            $display("ok   mode disabled");
        check(6'h17, 16'h07E0, "palette kept while disabled");

        // ---- reset restores the defaults ----
        rst_n = 1'b0;
        @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        check(6'h17, 16'hFFFF, "defaults after reset");
        if (en !== 1'b0) begin
            $display("FAIL mode survived reset");
            fails = fails + 1;
        end

        // ---- blue expansion: 2 bits -> 3 -> 5 ----
        set_entry(6'h01, 8'h02);                 // blue 2 -> b3=101
        check(6'h01, 16'h0016, "blue 2 -> B5=22");
        set_entry(6'h01, 8'h03);                 // blue 3 -> b3=111
        check(6'h01, 16'h001F, "blue 3 -> B5=31");

        // Capture the standard palette, overwrite every slot, then reset
        // between clock edges. A stale data array must remain invisible.
        @(negedge clk); rst_n=0; #2; rst_n=1;
        for (j=0;j<64;j=j+1) begin
            rd_idx=j; #1; defaults[j]=rd_data;
            if (^rd_data === 1'bx) $fatal(1,"unknown default %d",j);
        end
        for (j=0;j<64;j=j+1) begin
            @(negedge clk); wr=1; addr=j; data=8'h80+j; rd_idx=j;
            @(posedge clk); #1;
            if (rd_data !== data) $fatal(1,"palette write %d",j);
        end
        wr=0; mode_wr=1; mode=1;
        @(posedge clk); #1; mode_wr=0;
        if (en !== 1'b1) $fatal(1,"mode not enabled");
        for (j=0;j<64;j=j+1) verify_slot(j,8'h80+j);
        @(negedge clk); rst_n=0;
        verify_slot(63,defaults[63]);
        if (en !== 1'b0) $fatal(1,"mode active during reset");
        rst_n=1; #1;
        if (en !== 1'b0) $fatal(1,"mode active after reset");
        for (j=0;j<64;j=j+1) verify_slot(j,defaults[j]);
        if (fails == 0) $display("ULAPLUS PASS");
        else            $display("ULAPLUS FAIL (%0d)", fails);
        $finish;
    end

endmodule

