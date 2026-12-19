`default_nettype none
// All strobes and data are in video_clk. JT03 accepts writes on clk, NOT cen.
module tsfm (
    input wire clk, rst_n, ce_7mn, addr_wr, data_wr,
    input wire [7:0] din,
    output wire [7:0] dout,
    output wire signed [15:0] fm0, fm1,
    output wire [9:0] psg0, psg1
);
    reg chip = 0, half = 0;
    reg [7:0] warm = 0;
    wire reset = !rst_n || !(&warm);
    // Keep the pipeline clocked through reset even when the ULA is stopped.
    wire cen = reset || (ce_7mn && half);
    wire select_chip = addr_wr && (&din[7:1]);
    wire wr = !reset && ((addr_wr && !select_chip) || data_wr);
    always @(posedge clk) begin
        if (!rst_n) warm <= 0;
        else if (!(&warm)) warm <= warm + 1'b1;
        if (reset) begin
            chip <= 0;
            half <= 0;
        end else begin
            if (ce_7mn) half <= !half;
            if (select_chip) chip <= ~din[0];
        end
    end

    wire [7:0] rd0, rd1;
    tsfm_chip u0(clk, reset, cen, wr && !chip, data_wr, din, rd0, fm0, psg0);
    tsfm_chip u1(clk, reset, cen, wr &&  chip, data_wr, din, rd1, fm1, psg1);
    assign dout = chip ? rd1 : rd0;
endmodule

module tsfm_chip (
    input wire clk, reset, cen, wr, data_wr,
    input wire [7:0] din,
    output wire [7:0] dout,
    output wire signed [15:0] fm,
    output wire [9:0] psg
);
    // JT03 keeps its own 8-bit address. At idle request SSG readback for
    // R0..R15, timer/busy status otherwise. Neither selector reaches JT03.
    reg ssg;
    always @(posedge clk)
        if (reset) ssg <= 1;
        else if (wr && !data_wr) ssg <= !(|din[7:4]);
    jt03 core (
        .clk(clk), .rst(reset), .cen(cen), .din(din),
        .cs_n(1'b0), .wr_n(!wr), .addr(wr ? data_wr : ssg),
        .IOA_in(8'd0), .IOB_in(8'd0), .dout(dout),
        .fm_snd(fm), .psg_snd(psg)
    );
endmodule
`default_nettype wire
