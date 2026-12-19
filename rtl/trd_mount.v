`default_nettype none
// DivMMC NMI writer. The inactive slot is never visible before COMMIT.
// One service transaction outstanding, all signals in video_clk.
module trd_mount (
    input wire clk, rst_n, ctrl, data_wr,
    input wire [7:0] din,
    input wire idle, ready, done, fault,
    output wire [7:0] status,
    output reg slot, mounted, offer,
    output wire [10:0] bank,
    output wire [8:0] line,
    output reg [127:0] data
);
    reg wr_d, loading, pending, committed;
    reg [15:0] rows;
    reg [3:0] lane;
    wire busy = offer || pending;
    wire full = rows == 16'd40960;
    wire accept = data_wr && !wr_d && loading && !busy && !full;
    assign bank = (slot ? 11'd256 : 11'd336) + rows[15:9];
    assign line = rows[8:0];
    assign status = {4'ha,committed,loading,full,busy};
    always @(posedge clk) if (accept) data <= {din,data[127:8]};
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            slot <= 0; mounted <= 0; offer <= 0; pending <= 0;
            wr_d <= 0; loading <= 0; committed <= 0; rows <= 0; lane <= 0;
        end else begin
            wr_d <= ctrl || data_wr;
            // A dead DDR never ACKs: withdraw the offer and stop accepting
            // rows, otherwise busy stays high and the ZX mount code spins on
            // $F3 until the board is reset (ddr_fault is sticky).
            if (fault) begin
                offer <= 0; pending <= 0; loading <= 0; committed <= 0;
            end else begin
                if (offer && ready) begin offer <= 0; pending <= 1; end
                if (pending && done) begin pending <= 0; rows <= rows + 1'b1; end
                if (ctrl && !wr_d) begin
                    committed <= 0;
                    loading <= 0; // abort never withdraws a stalled offer
                    if (din == 8'h51 && !busy && idle) begin
                        loading <= 1; rows <= 0; lane <= 0;
                    end else if (din == 8'hac && loading && full && !busy && idle) begin
                        slot <= !slot; mounted <= 1; committed <= 1;
                    end
                end else if (data_wr && !wr_d) begin
                    if (accept) begin
                        lane <= lane + 1'b1;
                        if (&lane) offer <= 1;
                    end else loading <= 0;
                end
            end
        end
    end
endmodule
`default_nettype wire
