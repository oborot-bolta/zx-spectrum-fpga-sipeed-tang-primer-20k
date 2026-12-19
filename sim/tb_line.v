`timescale 1ns/1ps
// Layout + end-to-end check for ser_log.
//
//   1. the line_byte table: dump every index so a hole or a wrong character
//      shows up, and find where the table ends (the first 0x00);
//   2. the transmitted stream: decode txd with a small 8N1 receiver and check
//      that the last bytes really are CR LF and that the byte count matches the
//      table -- so a LEN that disagrees with the table fails here, not in the
//      field (LEN is a localparam and cannot be read from the test).
module tb_line;
    localparam integer DIV = 104;        // ser_log.v default: 12 MHz / 115200

    integer i, n, tbl_end, nb, fail;
    reg [7:0] c;
    reg clk = 0;
    reg rst = 1;
    always #41.667 clk = ~clk;

    wire txd;

    ser_log #(.LOG_MS(1)) u (
        .clk(clk), .rst(rst),
        .st(4'h6), .err(4'h0), .ser_active(1'b1), .nxt_cnt(8'h06),
        .typ(2'd1), .conerr(1'b0), .rx_dp(1'b0), .rx_dm(1'b0),
        .report(1'b0), .keys(40'h0000000020), .vid_mask(40'h0000000020),
        .fe_rd(1'b0), .fe_row(8'hFD), .fe_key(8'h1E), .fe_col(8'h1F),
        .pins_low(5'h00), .fe_any(1'b1),
        .txd(txd)
    );

    // ------------------------------------------------- 8N1 receiver on txd
    reg        prev = 1'b1;
    reg [1:0]  st   = 2'd0;              // 0 idle, 1 mid start, 2 data, 3 stop
    reg [9:0]  cnt  = 10'd0;
    reg [2:0]  bitn = 3'd0;
    reg [7:0]  sh   = 8'h00;
    reg [7:0]  b1, b2, b3, blast, bprev;
    integer    nbytes = 0;

    always @(posedge clk) begin
        prev <= txd;
        if (rst) begin
            st <= 2'd0; cnt <= 10'd0; bitn <= 3'd0; nbytes <= 0;
            b1 <= 8'hFF; b2 <= 8'hFF; b3 <= 8'hFF;
            blast <= 8'hFF; bprev <= 8'hFF;
        end else begin
            case (st)
            2'd0: if (prev && !txd) begin          // falling edge = start bit
                      st  <= 2'd1;
                      cnt <= 10'd0;
                  end
            2'd1: begin
                      cnt <= cnt + 10'd1;
                      if (cnt == DIV/2 - 1) begin  // middle of the start bit
                          st   <= 2'd2;
                          cnt  <= 10'd0;
                          bitn <= 3'd0;
                      end
                  end
            2'd2: begin
                      cnt <= cnt + 10'd1;
                      if (cnt == DIV - 1) begin    // middle of this data bit
                          cnt <= 10'd0;
                          sh  <= {txd, sh[7:1]};
                          if (bitn == 3'd7) st <= 2'd3;
                          else              bitn <= bitn + 3'd1;
                      end
                  end
            2'd3: begin
                      cnt <= cnt + 10'd1;
                      if (cnt == DIV - 1) begin    // middle of the stop bit
                          cnt    <= 10'd0;
                          st     <= 2'd0;
                          bprev  <= blast;
                          blast  <= sh;
                          nbytes <= nbytes + 1;
                          if (nbytes == 0) b1 <= sh;
                          if (nbytes == 1) b2 <= sh;
                          if (nbytes == 2) b3 <= sh;
                      end
                  end
            endcase
        end
    end

    initial begin
        fail = 0;
        repeat (5) @(posedge clk);
        rst = 0;

        // where does the table end? (the FSM sends 0..LEN-1, and line_byte
        // returns 0x00 from LEN on, so this is LEN without knowing it)
        tbl_end = 0;
        while (tbl_end < 200 && u.line_byte(tbl_end[7:0]) !== 8'h00)
            tbl_end = tbl_end + 1;

        // ---- wait for one full line on the wire (bounded)
        n = 0;
        while (n < 400000 && nbytes < tbl_end) begin
            @(posedge clk);
            n = n + 1;
        end

        // an over-long LEN would send one more byte right after the last one
        repeat (DIV * 20) @(posedge clk);

        // ---- the table, now with the latched sample values
        $write("|");
        for (i = 0; i < 200; i = i + 1) begin
            c = u.line_byte(i[7:0]);
            if (c > 8'h20 && c < 8'h7F) $write("%c", c);
            else if (c == 8'h20)        $write(" ");
            else                        $write("<%02x>", c);
        end
        $write("|\n");
        $display("table ends after %0d bytes, received %0d", tbl_end, nbytes);

        if (u.line_byte(tbl_end - 2) !== 8'h0D) begin
            $display("LINE FAIL: no CR before the end"); fail = 1;
        end
        if (u.line_byte(tbl_end - 1) !== 8'h0A) begin
            $display("LINE FAIL: no LF before the end"); fail = 1;
        end
        $display("first %c%c%c, last two %02x %02x", b1, b2, b3, bprev, blast);
        if (nbytes != tbl_end) begin
            $display("LINE FAIL: sent %0d bytes, table has %0d", nbytes, tbl_end);
            fail = 1;
        end
        if (b1 !== "S" || b2 !== "E" || b3 !== "R") begin
            $display("LINE FAIL: line does not start with SER"); fail = 1;
        end
        if (bprev !== 8'h0D || blast !== 8'h0A) begin
            $display("LINE FAIL: line does not end with CR LF"); fail = 1;
        end

        if (fail) $display("LINE FAILED");
        else      $display("LINE PASS (%0d bytes, LEN agrees with the table)", nbytes);
        $finish;
    end
endmodule
