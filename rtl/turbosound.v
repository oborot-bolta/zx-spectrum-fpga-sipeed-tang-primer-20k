`default_nettype none

// Classic TurboSound: only the bus target changes; both AYs keep running.
module turbosound (
    input wire clk, rst_n, ena, addr_wr, data_wr,
    input wire [7:0] din,
    output wire [7:0] dout,
    output wire [8:0] out_a, out_b, out_c
);
    reg chip = 1'b0;
    wire select_chip = addr_wr && (din[7:1] == 7'h7f);
    // FF = primary AY, FE = secondary. Preserve each register latch.
    always @(posedge clk)
        if (!rst_n) chip <= 1'b0;
        else if (select_chip) chip <= ~din[0];

    wire [7:0] rd0, rd1, a0, b0, c0, a1, b1, c1;
    ay38910 u_ay0 (
        .clk(clk), .rst_n(rst_n), .ena(ena),
        .addr_wr(addr_wr && !select_chip && !chip),
        .data_wr(data_wr && !chip), .din(din), .dout(rd0),
        .out_a(a0), .out_b(b0), .out_c(c0)
    );
    ay38910 u_ay1 (
        .clk(clk), .rst_n(rst_n), .ena(ena),
        .addr_wr(addr_wr && !select_chip && chip),
        .data_wr(data_wr && chip), .din(din), .dout(rd1),
        .out_a(a1), .out_b(b1), .out_c(c1)
    );
    assign dout = chip ? rd1 : rd0;
    assign out_a = {1'b0,a0} + {1'b0,a1};
    assign out_b = {1'b0,b0} + {1'b0,b1};
    assign out_c = {1'b0,c0} + {1'b0,c1};
endmodule

`default_nettype wire
