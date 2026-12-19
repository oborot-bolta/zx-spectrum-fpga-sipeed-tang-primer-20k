`timescale 1ns/1ps
`default_nettype none
// quick unit test for hid_kbd: report -> ZX matrix mask
module tb_hid_kbd;

    reg clk = 0;
    always #5 clk = ~clk;
    reg rst = 1;
    reg        v = 0;
    reg [63:0] rep = 0;
    reg        shift = 0, ctrl = 0, caps = 0;
    wire [39:0] mask;

    hid_kbd u (
        .clk(clk), .rst(rst), .rep_valid(v), .rep(rep),
        .shift(shift), .ctrl(ctrl), .caps_lock(caps), .key_mask(mask)
    );

    integer fails = 0;

    task chk;
        input [39:0] want;
        input [8*12-1:0] name;
        begin
            #1;
            if (mask !== want) begin
                $display("FAIL %0s mask=%010x want=%010x", name, mask, want);
                fails = fails + 1;
            end else
                $display("ok   %0s mask=%010x", name, mask);
        end
    endtask

    initial begin
        rst = 1; rep = 0; shift = 0; ctrl = 0; caps = 0;
        repeat (4) @(posedge clk);
        rst = 0;
        @(posedge clk);

        // 'A' = 0x04 -> r1c0 = bit 5
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h04,8'd0,8'd0}; chk(40'd1<<5, "A");
        // 'Z' = 0x1D -> r0c1 = bit 1
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h1D,8'd0,8'd0}; chk(40'd2, "Z");
        // Space = 0x2C -> r7c0 = bit 35
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h2C,8'd0,8'd0}; chk(40'd1<<35, "space");
        // Enter = 0x28 -> r6c0 = bit 30
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h28,8'd0,8'd0}; chk(40'd1<<30, "enter");
        // '1' = 0x1E -> r3c0 = bit 15
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h1E,8'd0,8'd0}; chk(40'd1<<15, "1");
        // '-' = 0x2D -> SYM r7c1 (bit 36) + J r6c3 (bit 33)
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h2D,8'd0,8'd0};
        chk((40'd1<<36)|(40'd1<<33), "minus");
        // shift + 'a' -> CAPS (bit 0) + A (bit 5)
        shift = 1; caps = 0;
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h04,8'd0,8'd0};
        chk((40'd1<<0)|(40'd1<<5), "shift+A");
        // shift + '=' -> '+' SYM (bit 36) + K r6c2 (bit 32)
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h2E,8'd0,8'd0};
        chk((40'd1<<36)|(40'd1<<32), "shift+=");
        shift = 0;
        // ctrl held -> SYMBOL SHIFT (bit 36)
        ctrl = 1; rep = 0; chk(40'd1<<36, "ctrl");
        ctrl = 0;
        // caps lock sticky
        caps = 1; rep = 0; chk(40'd1, "caps lock");
        // backspace -> CAPS + 0 (r4c0 = bit 20)
        caps = 0;
        rep = {8'd0,8'd0,8'd0,8'd0,8'd0,8'h2A,8'd0,8'd0};
        chk((40'd1<<0)|(40'd1<<20), "backspace");
        // two keys
        rep = {8'd0,8'd0,8'd0,8'd0,8'h05,8'h04,8'd0,8'd0};
        chk((40'd1<<5)|(40'd1<<39), "A+B");

        if (fails == 0) $display("HID PASS"); else $display("HID FAIL %0d", fails);
        $finish;
    end
endmodule

`default_nettype wire
