`default_nettype none
//============================================================================
// cdc_mask.v -- 40-bit key mask, 60 MHz ULPI domain -> 25.2 MHz video domain.
//
// Toggle handshake (no per-bit synchronisers): the source flips its toggle and
// holds the data until the echoed toggle comes back, so the bus is stable for
// many nanoseconds on both sides of the destination capture.  A 40-bit bus
// would otherwise need 40 x 2 flops *and* still cross on the same edge.
//
//   src: hid_mask / hid_mask_v ----\
//                                   >-- cdc_mask -- dst: dst_mask / dst_v
//   src: src_ack  <-----------------/
//
// Throughput: one word per ~4 destination clocks (~160 ns); the keyboard polls
// EP1 every 10 ms, so that is irrelevant.
//============================================================================

module cdc_mask #(
    parameter integer WIDTH = 40
) (
    input  wire        rst,           // async, active high; both domains
    // ---- source domain (60 MHz ulpi_clk) ----
    input  wire        clk_src,
    input  wire [WIDTH-1:0] src_data, // stable while src_tog does not change
    input  wire        src_tog,       // level toggle, flips once per word
    output wire        src_ack,       // level toggle, echoes dst capture

    // ---- destination domain (25.2 MHz video_clk) ----
    input  wire        clk_dst,
    output reg  [WIDTH-1:0] dst_data = {WIDTH{1'b0}},
    output reg         dst_tog  = 1'b0    // level toggle, flips once per word
);

    // ------------------------------------------------------- source side
    reg [WIDTH-1:0] hold  = {WIDTH{1'b0}};
    reg        tog_d = 1'b0;          // previous src_tog: 1 cycle after the flip
                                      // the data is guaranteed updated

    always @(posedge clk_src or posedge rst) begin
        if (rst) begin
            hold  <= {WIDTH{1'b0}};
            tog_d <= 1'b0;
        end else if (src_tog != tog_d) begin
            hold  <= src_data;
            tog_d <= src_tog;
        end
    end

    // ------------------------------------------------------- into dst
    reg [1:0] tog_s = 2'b00;          // 2FF

    always @(posedge clk_dst or posedge rst) begin
        if (rst) tog_s <= 2'b00;
        else     tog_s <= {tog_s[0], tog_d};
    end

    reg dst_seen = 1'b0;

    // Asynchronous clear: the same device reset holds the CLKDIV that makes
    // video_clk (zx_top) and usb_clk12, so a synchronous clear may never get a
    // clock edge while reset is asserted.  Without this the destination keeps
    // the last key mask and, when the source toggle was already 0, no new
    // toggle change is generated after release.
    always @(posedge clk_dst or posedge rst) begin
        if (rst) begin
            dst_data <= {WIDTH{1'b0}};
            dst_tog  <= 1'b0;
            dst_seen <= 1'b0;
        end else if (tog_s[1] != dst_seen) begin
            // hold[] has been stable since ~one source clock after the flip,
            // i.e. >= 2 destination clocks before this capture
            dst_data <= hold;
            dst_tog  <= tog_s[1];
            dst_seen <= tog_s[1];
        end
    end

    // ------------------------------------------------------- ack back
    reg [1:0] ack_s = 2'b00;

    always @(posedge clk_src or posedge rst) begin
        if (rst) ack_s <= 2'b00;
        else     ack_s <= {ack_s[0], dst_seen};
    end

    assign src_ack = ack_s[1];

endmodule

`default_nettype wire
