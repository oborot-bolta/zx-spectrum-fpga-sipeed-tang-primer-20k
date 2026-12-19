// tb_audio_rate.v -- HDMI audio FIFO throughput.
// Drives hdmi_packets with the same pkt_slot/pkt_cnt/diper cadence as hdmi_tx
// (four 32-pixel slots per 800-pixel line) and feeds aud_wr at exactly 48 kHz
// (every 525 pixel clocks).  Checks that every buffered sample is popped
// exactly once, in order, and that the pop rate matches the write rate.
`timescale 1ns / 1ps
`default_nettype none

module tb_audio_rate;

    reg clk = 1'b0;
    always #19.841270 clk = ~clk;                 // 25.2 MHz

    reg rst_n = 1'b0;

    // --------------------------------------------------------- video counters
    reg [9:0] h = 10'd0, v = 10'd0;
    always @(posedge clk) begin
        if (h == 10'd799) begin h <= 10'd0; v <= (v == 10'd524) ? 10'd0 : v + 10'd1; end
        else h <= h + 10'd1;
    end
    wire [9:0] hc = (h == 10'd0) ? 10'd799 : (h - 10'd1);
    wire [9:0] vc = (h != 10'd0) ? v : ((v != 10'd0) ? (v - 10'd1) : 10'd524);

    wire [4:0] pkt_cnt = hc[4:0] - 5'd14;
    wire diper = (hc >= 10'd654) && (hc < 10'd782);
    wire slot  = (hc == 10'd653) || (hc == 10'd685) ||
                 (hc == 10'd717) || (hc == 10'd749);
    wire field_end = (hc == 10'd639) && (vc == 10'd479);

    // ------------------------------------------------------------ audio feed
    reg [9:0] sdiv = 10'd0;
    reg       aud_wr = 1'b0;
    reg [15:0] snd = 16'd0;
    always @(posedge clk) begin
        aud_wr <= 1'b0;
        if (!rst_n) begin
            sdiv <= 10'd0;
            snd  <= 16'd0;
        end else if (sdiv == 10'd524) begin
            sdiv   <= 10'd0;
            aud_wr <= 1'b1;
            snd    <= snd + 16'd1;
        end else sdiv <= sdiv + 10'd1;
    end

    wire [8:0] pkt_data;
    hdmi_packets u_packets (
        .clk      (clk),
        .rst_n    (rst_n),
        .pkt_cnt  (pkt_cnt),
        .diper    (diper),
        .pkt_slot (slot),
        .field_end(field_end),
        .aud_l    (snd),
        .aud_r    (~snd),
        .aud_wr   (aud_wr),
        .pkt_data (pkt_data)
    );

    // ------------------------------------------------------------- checking
    integer writes = 0, pops = 0, errors = 0;
    reg     pop_d  = 1'b0;
    reg [15:0] exp_s0 = 16'd1;
    integer k;

    always @(posedge clk) begin
        if (!rst_n) begin
            writes <= 0; pops <= 0; errors <= 0;
            exp_s0 <= 16'd1; pop_d <= 1'b0;
        end else begin
            if (aud_wr && u_packets.cnt != 4'd8) writes <= writes + 1;
            if (u_packets.asp_pop) begin
                pops  <= pops + 1;
                pop_d <= 1'b1;
            end else if (pop_d) begin
                // buf was latched on the asp_pop clock; now it is visible
                pop_d <= 1'b0;
                if (u_packets.buf_l[0] !== {exp_s0, 8'h00}) begin
                    $display("FAIL pop %0d: buf_l[0]=%0d expected %0d",
                             pops, u_packets.buf_l[0], {exp_s0, 8'h00});
                    errors = errors + 1;
                end
                for (k = 1; k < 4; k = k + 1)
                    if (u_packets.buf_l[k] !== (u_packets.buf_l[k-1] + 24'd256)) begin
                        $display("FAIL pop %0d: buf_l[%0d]=%0d not consecutive",
                                 pops, k, u_packets.buf_l[k]);
                        errors = errors + 1;
                    end
                exp_s0 = exp_s0 + 16'd4;
            end
        end
    end

    integer i;
    initial begin
        for (i = 0; i < 20; i = i + 1) @(posedge clk);
        rst_n = 1'b1;
        repeat (1200 * 800) @(posedge clk);        // 1200 video lines
        $display("AUDIO-RATE: writes=%0d pops=%0d cnt=%0d errors=%0d",
                 writes, pops, u_packets.cnt, errors);
        $display("AUDIO-RATE: writes/pop = %f (want 4.000)",
                 (pops == 0) ? 0.0 : 1.0 * writes / pops);
        if (errors == 0 && pops > 100) $display("AUDIO-RATE PASS");
        else                           $display("AUDIO-RATE FAIL");
        $finish;
    end

endmodule

`default_nettype wire
