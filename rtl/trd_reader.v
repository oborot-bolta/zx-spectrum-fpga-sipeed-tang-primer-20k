`default_nettype none
// video_clk domain. One outstanding 16-byte read. Share rst_n with the
// service mailbox, never with the CPU/FDC reset: sec_act cancels a stream.
module trd_reader #(
    parameter [15:0] TIMEOUT = 16'hffff
)(
    input wire clk, rst_n, disk_ready,
    input wire sec_req, sec_act, sec_ack,
    input wire [11:0] sec_lba,
    output wire sec_ok, sec_err, sec_valid,
    output wire [7:0] sec_data,
    output wire svc_valid,
    input wire svc_ready, svc_done,
    input wire [127:0] svc_rdata,
    output wire [10:0] svc_bank,
    output wire [8:0] svc_line
);
    localparam IDLE=3'd0, ISSUE=3'd1, WAIT_DATA=3'd2, SEND=3'd3,
               FINISHED=3'd4, FAILED=3'd5;
    reg [2:0] state;
    reg [11:0] lba;
    reg [7:0] pos;
    reg [127:0] bytes_q;
    reg [15:0] delay_q;
    reg pending, offered;
    reg [15:0] offered_addr;
    wire waiting = state == ISSUE || state == WAIT_DATA;
    wire expired = waiting && delay_q == TIMEOUT;
    assign svc_bank = {4'b0010, offered_addr[15:9]}; // 256 + cylinder
    assign svc_line = offered_addr[8:0];
    assign svc_valid = offered;
    wire launch = state == ISSUE && !pending && !offered && sec_act && disk_ready && !expired;
    assign sec_valid = state == SEND && sec_act && disk_ready;
    assign sec_ok = sec_valid && pos == 0 && sec_req;
    assign sec_err = sec_act && (state == FAILED || !disk_ready);
    assign sec_data = bytes_q[7:0];

    // Neither a timeout nor a cancelled FDC command can withdraw an offer.
    // Keep its address stable until ready, then drain the outstanding read.
    // Only WAIT_DATA may consume the returned line. A late completion in
    // ISSUE frees the mailbox without contributing data to the new sector.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pending <= 0;
            offered <= 0;
            offered_addr <= 0;
            state <= IDLE;
            delay_q <= 0;
            pos <= 0;
            lba <= 0;
        end else begin
            if (svc_done) pending <= 0;
            if (launch) begin
                offered <= 1;
                offered_addr <= {lba,pos[7:4]};
            end else if (svc_valid && svc_ready) begin
                offered <= 0;
                pending <= 1;
            end
            if (!waiting || !sec_act || launch) delay_q <= 0;
            else if (!expired) delay_q <= delay_q + 1'b1;
            if (!sec_act) state <= IDLE;
            else if (!disk_ready || expired) state <= FAILED;
            else case (state)
                IDLE: if (sec_req) begin
                    lba <= sec_lba;
                    pos <= 0;
                    state <= sec_lba < 12'd2560 ? ISSUE : FAILED;
                end
                ISSUE: if (launch) state <= WAIT_DATA;
                WAIT_DATA: if (pending && svc_done) state <= SEND;
                SEND: if (sec_ack) begin
                    pos <= pos + 1'b1;
                    if (pos == 8'hff) state <= FINISHED;
                    else if (&pos[3:0]) state <= ISSUE;
                end
                FINISHED: state <= FINISHED; // VG93 still holds the last byte
                default: state <= FAILED;
            endcase
        end
    end

    // No reset on the shift register. SEND is reachable only after a fill.
    always @(posedge clk) begin
        if (state == WAIT_DATA && svc_done) bytes_q <= svc_rdata;
        else if (sec_valid && sec_ack) bytes_q <= {8'd0, bytes_q[127:8]};
    end
endmodule
`default_nettype wire
