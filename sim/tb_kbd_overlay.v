`timescale 1ns/1ps
// Check the zx_top matrix overlay: with the HID mask selecting bit5 and the
// ROM scanning row 1 (addr high byte 0xFD, port 0xFE), col[0] must read low
// and reach kbd_dout[0].
module tb_kbd_overlay;
    reg clk = 0;
    always #19.841 clk = ~clk;      // 25.2 MHz

    reg  [15:0] addr = 16'hFFFE;
    reg         nIORQ = 1;
    wire [7:0]  row_n;
    wire [4:0]  col;
    wire [4:0]  kbd_dout;
    reg  [4:0]  kbd_col_n = 5'b11111;
    reg  [39:0] mask = 40'h0000000020;   // bit5 = A

    reg [4:0] hid_col;
    always @(*) begin
        case (row_n)
        8'b1111_1110: hid_col = mask[ 4: 0];
        8'b1111_1101: hid_col = mask[ 9: 5];
        8'b1111_1011: hid_col = mask[14:10];
        8'b1111_0111: hid_col = mask[19:15];
        8'b1110_1111: hid_col = mask[24:20];
        8'b1101_1111: hid_col = mask[29:25];
        8'b1011_1111: hid_col = mask[34:30];
        8'b0111_1111: hid_col = mask[39:35];
        default:      hid_col = 5'b00000;
        endcase
    end
    assign col = kbd_col_n & ~hid_col;

    keyboard u (
        .clk(clk), .addr(addr), .nIORQ(nIORQ), .col(col),
        .jsel(3'd0), .joy0(6'd0), .joy1(6'd0),
        .row_n(row_n), .kbd_dout(kbd_dout)
    );

    integer i;
    initial begin
        // row 1, port $FE: addr = B:C = FD:FE
        addr = 16'hFDFE; nIORQ = 0;
        repeat (4) @(posedge clk);
        $display("row_n=%02h col=%b hid_col=%b kbd_dout=%b (expect row 11111101, col 11110, dout ....0)",
                 row_n, col, hid_col, kbd_dout);
        if (kbd_dout[0] !== 1'b0) $display("TEST FAIL: A not seen on row 1");
        else                      $display("TEST PASS");
        // no HID key
        mask = 40'd0;
        repeat (4) @(posedge clk);
        $display("mask=0: col=%b dout=%b", col, kbd_dout);
        if (kbd_dout[0] !== 1'b1) $display("TEST FAIL: no-key read wrong");
        $finish;
    end
endmodule
