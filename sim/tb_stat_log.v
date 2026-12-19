`timescale 1ns/1ps
// tb_stat_log.v -- handshake check for the 27 MHz bring-up log.
//
// The first hardware build of stat_log lost every second byte on the wire:
// the send FSM sampled uart_tx's `busy` one cycle stale, so a strobe could be
// issued while the transmitter was still running and was silently dropped.
// Instead of decoding 8N1 (slow and phase sensitive), this bench checks the
// contract directly: every `send` strobe must be accepted by uart_tx, i.e.
// busy must rise right after it.  Lost bytes then show up as sends > accepts.
`default_nettype none

module tb_stat_log;

    localparam integer DIV    = 4;             // 4 clk per bit (fast sim)
    localparam [21:0]  PERIOD = 22'd200;

    reg         clk = 1'b0;
    reg         rst_n = 1'b0;
    reg  [15:0] addr = 16'h0000;
    reg         mreq_n = 1'b1;
    reg         map = 1'b0;
    reg         usb_beat = 1'b0;
    wire        txd;

    always #5 clk = ~clk;

    stat_log #(.DIV(DIV), .PERIOD(PERIOD), .WD_CLKS(22'd100000)) dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .addr     (addr),
        .flags_lo (4'hF), .tele(56'h01020304050680),
        .mreq_n   (mreq_n),
        .map      (map),
        .tmds_lock(1'b1),
        .rst_sync (1'b1),
        .usb_beat (usb_beat),
        .hold     (1'b0),
        .txd      (txd)
    );

    integer sends   = 0;
    integer accepts = 0;
    reg     busy_d  = 1'b0;
    reg     send_d  = 1'b0;

    always @(posedge clk) begin
        busy_d <= dut.busy;
        send_d <= dut.send;
        if (dut.send) begin
            if (sends % 14 >= 7 && dut.data !== (8'hff & (56'h01020304050680 >> ((13-sends%14)*8))))
                $fatal(1,"bad telemetry byte %d",sends);
            sends = sends + 1;
        end
        if (dut.busy && !busy_d) accepts = accepts + 1;
    end

    initial begin
        addr = 16'h1234;
        usb_beat = 1'b0;
        #200 rst_n = 1'b1;
        mreq_n = 0;
        wait (accepts == 14*20);
        @(negedge clk);
        $display("sends=%0d accepts=%0d", sends, accepts);
        if (sends == 0)                    $display("FAIL no frames");
        else if (sends != accepts)         $display("FAIL lost bytes: %0d of %0d", sends-accepts, sends);
        else if (sends % 14 != 0)          $display("FAIL partial frame: %0d bytes", sends);
        else                               $display("STATLOG PASS");
        $finish;
    end
    initial #400000 $fatal(1,"UART timeout");

endmodule

`default_nettype wire
