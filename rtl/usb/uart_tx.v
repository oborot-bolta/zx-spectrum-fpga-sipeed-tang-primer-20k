`default_nettype none
//============================================================================
// uart_tx.v -- 8N1 transmitter, fixed divisor (27 MHz / 115200 -> 234).
//
// Used only for the USB bring-up log: usb_log.v streams 8-byte binary frames
// out of the FPGA (M11) into the BL702, which forwards them to the PC as the
// dock's "USB-JTAG&UART" COM port.
//
//   send  : 1-cycle strobe, data latched on that edge
//   busy  : high from the accepted strobe until the stop bit has finished
//   txd   : idles high
//============================================================================

module uart_tx #(
    parameter integer DIV = 234        // clk / baud
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] data,
    input  wire       send,
    output reg        txd,
    output wire       busy
);

    // sh = {stop, data[7:0], start}: bit0 is driven first, bit9 is the stop bit
    reg [9:0]  sh;
    reg [3:0]  bi;                     // index of the last bit driven
    reg [15:0] cnt;
    reg        run;

    assign busy = run;

    always @(posedge clk) begin
        if (rst) begin
            txd  <= 1'b1;
            run  <= 1'b0;
            sh   <= 10'h3FF;
            bi   <= 4'd0;
            cnt  <= 16'd0;
        end else if (!run) begin
            txd <= 1'b1;
            cnt <= 16'd0;
            if (send) begin
                sh  <= {1'b1, data, 1'b0};
                bi  <= 4'd0;
                txd <= 1'b0;           // start bit right now
                run <= 1'b1;
            end
        end else if (cnt == DIV - 1) begin
            cnt <= 16'd0;
            if (bi == 4'd9) begin
                txd <= 1'b1;
                run <= 1'b0;
            end else begin
                bi  <= bi + 4'd1;
                txd <= sh[bi + 4'd1];
            end
        end else begin
            cnt <= cnt + 16'd1;
        end
    end

endmodule

`default_nettype wire
