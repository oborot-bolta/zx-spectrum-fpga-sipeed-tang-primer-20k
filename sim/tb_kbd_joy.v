`timescale 1ns/1ps
// Guards the joystick overlay inside keyboard.v, which bit us on hardware:
//
//   * with the pads tied off (JSEL=0, as zx_top does) no half-row may be
//     masked at all -- every address must read 1F while the column pins are
//     high, otherwise the ROM sees keys nobody pressed;
//   * that is what happened on the board: jsel/joy0/joy1 were top-level inputs
//     with auto-placed pins (jsel[0]=M8, jsel[1]=L8, jsel[2]=M7, all with weak
//     pull-ups).  The pin levels made jsel=5, and the overlay then ties row
//     $EF to 00000 (all five columns low at once) and drops one Cursor column
//     of $F7.  KEY-SCAN keeps at most two keys for the whole scan
//     (Spectrum48.asm:763-764) -- one is already in the buffer from $F7 -- so
//     it returns from $EF and never reaches $DF..$7F (telemetry H=1F); the
//     machine looks dead to the keyboard.
//
// Which half-rows the overlay touches depends on jsel.  For the board's
// jsel=5 it is addr[12] -> $EF (Sinclair buttons) and addr[11] -> one Cursor
// column of $F7; other jsel values mask other rows, hence JSEL is fixed at 0.
`default_nettype none

module tb_kbd_joy;
    reg clk = 1'b0;
    always #19.84 clk = ~clk;

    reg  [15:0] addr = 16'hFFFF;
    reg  [2:0]  jsel = 3'd0;
    reg  [5:0]  j0   = 6'd0;
    reg  [5:0]  j1   = 6'd0;

    wire [7:0] row_n;
    wire [4:0] kbd_dout;

    keyboard u (
        .clk      (clk),
        .addr     (addr),
        .nIORQ    (1'b0),
        .col      (5'b11111),          // external pull-ups, nothing pressed
        .jsel     (jsel),
        .joy0     (j0),
        .joy1     (j1),
        .row_n    (row_n),
        .kbd_dout (kbd_dout)
    );

    integer i, fail;
    reg [15:0] rows [0:7];

    task chk;
        input cond;
        input [255:0] msg;
        begin
            if (!cond) begin
                $display("JOY FAIL: %0s", msg);
                fail = 1;
            end
        end
    endtask

    // drive one half-row and return the registered word
    task read_row;
        input [15:0] a;
        output [4:0] w;
        integer k;
        begin
            addr = a;
            for (k = 0; k < 4; k = k + 1) @(posedge clk);
            w = kbd_dout;
        end
    endtask

    reg [4:0] w;

    initial begin
        fail = 0;
        rows[0] = 16'hFEFE; rows[1] = 16'hFDFE; rows[2] = 16'hFBFE;
        rows[3] = 16'hF7FE; rows[4] = 16'hEFFE; rows[5] = 16'hDFFE;
        rows[6] = 16'hBFFE; rows[7] = 16'h7FFE;

        // ---- pads tied off, as zx_top does: no row may be masked
        jsel = 3'd0; j0 = 6'd0; j1 = 6'd0;
        for (i = 0; i < 8; i = i + 1) begin
            read_row(rows[i], w);
            $display("A: addr=%04h word=%02h", rows[i], {3'b000, w});
            chk(w === 5'b11111, "A a row is masked with the pads off");
        end

        // ---- Kempston-only must ignore the pad levels entirely
        j0 = 6'h3F; j1 = 6'h3F;
        for (i = 0; i < 8; i = i + 1) begin
            read_row(rows[i], w);
            $display("B: addr=%04h word=%02h", rows[i], {3'b000, w});
            chk(w === 5'b11111, "B pads leak into a Kempston-only scan");
        end

        // ---- the hazard: jsel=5 with floating-high pads
        jsel = 3'd5;
        for (i = 0; i < 3; i = i + 1) begin
            read_row(rows[i], w);
            $display("C: addr=%04h word=%02h", rows[i], {3'b000, w});
            chk(w === 5'b11111, "C rows $FE..$FB must survive");
        end
        read_row(rows[3], w);              // $F7: addr[11]=0, one Cursor column
        $display("C: addr=%04h word=%02h (one column only)", rows[3], {3'b000, w});
        chk(w === 5'b01111, "C row $F7 no longer masks the Cursor column");
        read_row(rows[4], w);              // $EF: addr[12]=0, Sinclair buttons
        $display("C: addr=%04h word=%02h (all five columns)", rows[4], {3'b000, w});
        chk(w === 5'b00000, "C row $EF no longer reads as five keys pressed");
        for (i = 5; i < 8; i = i + 1) begin
            read_row(rows[i], w);
            $display("C: addr=%04h word=%02h", rows[i], {3'b000, w});
            chk(w === 5'b11111, "C rows $DF..$7F must survive");
        end

        if (fail) $display("JOY FAILED");
        else      $display("JOY PASS");
        $finish;
    end
endmodule

`default_nettype wire
