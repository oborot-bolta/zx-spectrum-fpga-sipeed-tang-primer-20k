`timescale 1ns/1ps
`default_nettype none
// Self-checking hid_bridge test: Caps edge after keyboard typ loss/recovery.
// typ=1 -> 0 mirrors LS usb_hid_host disconnect (clears typ on disconnect,
// report pulses are gated when typ==0).
module tb_hid_chain;
    reg usb = 0, rst = 1;
    always #41.667 usb = ~usb;

    wire [39:0] hm;
    wire        hmv;
    reg         ack = 0;
    reg         report = 0;
    reg  [7:0]  mods = 0, k1 = 0, k2 = 0, k3 = 0, k4 = 0;
    reg  [1:0]  typ = 0;

    hid_bridge b (
        .clk(usb), .rst(rst), .report(report), .mods(mods),
        .k1(k1), .k2(k2), .k3(k3), .k4(k4), .typ(typ),
        .hid_mask(hm), .hid_mask_v(hmv), .hid_mask_ack(ack)
    );

    always @(posedge usb) ack <= hmv;

    integer fails = 0;
    task check;
        input ok;
        input [8*40-1:0] name;
        begin
            if (!ok) begin
                $display("FAIL %0s caps=%b cl_prev=%b typ_r=%0d hm=%010x",
                         name, b.caps_lock, b.cl_prev, b.typ_r, hm);
                fails = fails + 1;
            end else begin
                $display("PASS %0s caps=%b cl_prev=%b typ_r=%0d hm=%010x",
                         name, b.caps_lock, b.cl_prev, b.typ_r, hm);
            end
        end
    endtask

    task send_report;
        input [7:0] key;
        begin
            @(negedge usb);
            k1 = key;
            report = 1'b1;
            @(negedge usb);
            report = 1'b0;
            repeat (12) @(posedge usb);
        end
    endtask

    initial begin
        repeat (10) @(posedge usb);
        rst = 0;
        repeat (10) @(posedge usb);

        // Caps press with keyboard present -> sticky Caps ON
        typ = 2'd1;
        repeat (4) @(posedge usb);
        send_report(8'h39);
        check(b.caps_lock === 1'b1 && hm === 40'h1 && b.cl_prev === 1'b1,
              "Caps ON");

        // typ lost while Caps edge was still held: caps stays sticky,
        // cl_prev is released, empty mask is published
        @(negedge usb);
        typ = 2'd0;
        repeat (12) @(posedge usb);
        check(b.caps_lock === 1'b1 && b.cl_prev === 1'b0 && hm === 40'h0,
              "typ lost keeps caps, resets cl_prev");

        // Recovery: first report with Caps again is a new edge -> toggles OFF
        @(negedge usb);
        typ = 2'd1;
        repeat (4) @(posedge usb);
        send_report(8'h39);
        check(b.caps_lock === 1'b0 && b.cl_prev === 1'b1 && hm === 40'h0,
              "new Caps after recovery toggles OFF");

        // Normal Caps toggle still works after release
        send_report(8'h00);
        check(b.caps_lock === 1'b0 && b.cl_prev === 1'b0,
              "release");
        send_report(8'h39);
        check(b.caps_lock === 1'b1 && hm === 40'h1,
              "Caps toggles ON again");

        if (fails == 0) $display("HID_CHAIN PASS");
        else            $display("HID_CHAIN FAIL %0d", fails);
        $finish;
    end
endmodule

`default_nettype wire
