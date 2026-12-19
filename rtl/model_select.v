`default_nettype none
// One command per key press (HID reports arrive milliseconds apart).
// Hold the command stable until the video domain acknowledges the toggle.
module model_select (
    input wire usb_clk, usb_rst_n, keyboard, report,
    input wire [7:0] k1,k2,k3,k4,
    input wire clk, rst_n,
    output reg [1:0] model,
    output wire halt, switching,
    output wire tick128
);
    function [2:0] decode;
        input [7:0] key;
        case (key)
            8'h3a: decode=3'b001; // F1 Sinclair
            8'h3b: decode=3'b010; // F2 Pentagon
            8'h3c: decode=3'b100; // F3 48K
            default: decode=0;
        endcase
    endfunction
    wire [2:0] keys = decode(k1)|decode(k2)|decode(k3)|decode(k4);
    reg held, req;
    reg [1:0] cmd;
    reg ack;
    reg [1:0] ack_sync, req_sync;
    always @(posedge usb_clk or negedge rst_n) begin
        if (!rst_n) begin
            held<=0; req<=0; ack_sync<=0; cmd<=0;
        end else begin
            ack_sync <= {ack_sync[0],ack};
            if (!usb_rst_n || !keyboard) held<=0;
            else if (report) begin
                held <= |keys;
                if (!held && req==ack_sync[1] &&
                    (keys==1 || keys==2 || keys==4)) begin
                    cmd <= keys[1:0];
                    req <= !req;
                end
            end
        end
    end
    reg [11:0] count;
    reg [1:0] pending;
    assign halt = |count;
    // Let TV80 sample reset on several falling edges before resetting the
    // ULA (its clock source). Use a registered signal for asynchronous reset.
    reg restart;
    assign switching = restart;
    reg [16:0] phase;
    wire [17:0] next_phase = {1'b0,phase} + 18'd36897;
    assign tick128 = next_phase[17];
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            model<=0; pending<=0; count<=0; restart<=0;
            req_sync<=0; ack<=0; phase<=0;
        end else begin
            req_sync <= {req_sync[0],req};
            phase <= restart ? 17'd0 : next_phase[16:0];
            if (count!=0) begin
                count <= count-1'b1;
                if (count==4032) restart<=1;
                if (count==4000) model<=pending;
                if (count==64) restart<=0;
            end else if (req_sync[1]!=ack) begin
                pending<=cmd;
                ack<=req_sync[1];
                count<=4095;
            end
        end
    end
endmodule
`default_nettype wire
