`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_ser_fs_link.v -- self-checking testbench for ser_fs_link.
//
//   T1  TX IN token (SYNC/PID/field/CRC5/EOP decoded from the wire)
//   T1b TX ACK single-byte packet
//   T2  TX DATA0 with 8 x 0xFF payload: bit stuffing + CRC16
//   T2b TX DATA0 payload 0xF9: CRC ends with six ones -> trailing stuff bit
//   T3  RX DATA0 8-byte payload + CRC16
//   T3b RX token CRC5 (good / bad)
//   T4  RX DATA0 with bad CRC16 -> rx_err at rx_end
//   T5  RX ACK / NAK / STALL handshakes
//   T6  RX bit-stuff violation (7 ones mid-packet) -> rx_err
//   T6b RX valid DATA0 F0 + CRC 40 FB with hub dribble -> no error
//   T6c RX same packet with an explicit extra raw 0 bit -> rx_err
//   T6d RX valid DATA0 F9 (six trailing ones + stuffed 0) with dribble
//   T6i RX F9 with trailing 7th one before EOP (no stuffed 0):
//       bit-stuff violation (USB 2.0 7.1.9.1) -> rx_err=1
//   T6j RX 7th one + extra raw 0 before EOP -> rx_err
//   T6k RX 7th one + extra raw 1 before EOP -> rx_err
//   T6l RX mid-packet 7th one + next data bit 0 -> rx_err
//   T6m RX mid-packet 7th one + next data bit 1 -> rx_err
//   T6e RX short EOP (SE0 8 clocks) and long EOP (SE0 16 clocks)
//   T6f RX EOP ending in K instead of J -> rx_err
//   T6g RX SE1 during packet -> rx_err, then recovery
//   T6h RX noise K pulse / false start timeout, then good packet
//   T7  TX then RX back to back (tx_done -> inter-packet gap -> ACK)
//   T8  TX loopback into own RX: gated while TX and after release
//   T9  TX watchdog abort
//   T10 TX back-to-back two packets
//   T11 TX slow source with varied byte delays, one exactly on bit boundary
//   T14 RX EOP -> own TX held off for 2 bit times
//   T19 RX with 1-clock SE1 transients on every single-ended edge (rx_rcv ok)
//   T20 RX with 1-clock SE0 transients on every single-ended edge (rx_rcv ok)
//   T21 RX EOP SE0 ending in a short 2-clock K before J -> rx_err
//   T22 idle J -> SE0 must not start RX
//   T23 idle 2-clock J -> SE0 -> J pulse must not start RX
//   T24 same with rx_rcv lagging the single-ended levels by one clock
//
// TX wire decoding is done here from captured pad samples, independent of
// the DUT implementation.  The monitor distinguishes J/K/SE0/SE1.
//============================================================================

module tb_ser_fs_link;

    reg clk = 1'b0;
    always #8.333 clk = ~clk;              // 60 MHz

    // ------------------------------------------------------------ DUT
    reg         rst = 1'b1;
    wire        tx_oe, tx_dp, tx_dm;
    wire        rx_dp, rx_dm, rx_rcv;
    reg         tx_valid = 1'b0;
    reg  [7:0]  tx_data  = 8'h00;
    reg         tx_last  = 1'b0;
    wire        tx_ack, tx_done, tx_abort;
    wire [7:0]  rx_data;
    wire        rx_valid, rx_end, rx_err;
    wire [2:0]  st_dbg;

    // ------------------------------------------------------------ PHY model
    wire        phy_oe, phy_dp, phy_dm;
    reg         loop_en = 1'b0;
    reg         echo_en = 1'b0;

    // delayed echo model: 2-clock-delayed TX levels while driving, then a
    // 2-clock tail after tx_oe falls (last level K) before idle J
    reg  [1:0]  echo_dly_dp = 2'b11;
    reg  [1:0]  echo_dly_dm = 2'b00;
    reg  [1:0]  echo_tail_cnt = 2'd0;
    always @(posedge clk) begin
        echo_dly_dp <= {echo_dly_dp[0], (tx_oe ? tx_dp : 1'b1)};
        echo_dly_dm <= {echo_dly_dm[0], (tx_oe ? tx_dm : 1'b0)};
        if (tx_oe)                     echo_tail_cnt <= 2'd0;
        else if (echo_tail_cnt < 2'd2) echo_tail_cnt <= echo_tail_cnt + 2'd1;
    end
    wire echo_dp_out = tx_oe ? echo_dly_dp[1] :
                       ((echo_tail_cnt < 2'd2) ? 1'b0 : 1'b1);
    wire echo_dm_out = tx_oe ? echo_dly_dm[1] :
                       ((echo_tail_cnt < 2'd2) ? 1'b1 : 1'b0);

    // bus resolution: host drives when tx_oe, else model, else pull-up J
    wire bus_dp = tx_oe ? tx_dp : (phy_oe ? phy_dp : 1'b1);
    wire bus_dm = tx_oe ? tx_dm : (phy_oe ? phy_dm : 1'b0);

    // DUT RX sees the bus in loopback mode, delayed echo in echo mode,
    // otherwise only the device
    wire line_dp = loop_en ? bus_dp :
                   (echo_en ? echo_dp_out : (phy_oe ? phy_dp : 1'b1));
    wire line_dm = loop_en ? bus_dm :
                   (echo_en ? echo_dm_out : (phy_oe ? phy_dm : 1'b0));
    // differential receiver output of the PHY (clean J/K data stream)
    wire line_rcv = line_dp & ~line_dm;   // 1 = D+ > D- (J)
    // Directed receiver-transient injection (USB3317 single-ended rx_dp/rx_dm
    // may show one clock of SE0 or SE1 while D+/D- cross the thresholds; the
    // differential rx_rcv stays clean): glitch_se1 selects SE1 (1) or SE0 (0).
    reg  glitch_en  = 1'b0;
    reg  glitch_se1 = 1'b0;
    reg  line_rcv_q = 1'b1;
    always @(posedge clk) line_rcv_q <= line_rcv;
    wire glitch_now = glitch_en && (line_rcv != line_rcv_q);
    assign rx_dp  = glitch_now ? (glitch_se1 ? 1'b1 : 1'b0) : line_dp;
    assign rx_dm  = glitch_now ? (glitch_se1 ? 1'b1 : 1'b0) : line_dm;
    // optional one-clock lag of the differential receiver vs single-ended
    // (synchroniser skew): rcv_lag_en = 1
    reg  rcv_lag_en = 1'b0;
    reg  line_rcv_d = 1'b1;
    always @(posedge clk) line_rcv_d <= line_rcv;
    assign rx_rcv = rcv_lag_en ? line_rcv_d : line_rcv;

    ser_fs_link u_dut (
        .clk      (clk),
        .rst      (rst),
        .ls       (1'b0),
        .rx_dp    (rx_dp),
        .rx_dm    (rx_dm),
        .rx_rcv   (rx_rcv),
        .tx_oe    (tx_oe),
        .tx_dp    (tx_dp),
        .tx_dm    (tx_dm),
        .tx_valid (tx_valid),
        .tx_data  (tx_data),
        .tx_last  (tx_last),
        .tx_ack   (tx_ack),
        .tx_done  (tx_done),
        .tx_abort (tx_abort),
        .rx_data  (rx_data),
        .rx_valid (rx_valid),
        .rx_end   (rx_end),
        .rx_err   (rx_err),
        .st_dbg   (st_dbg)
    );

    ser_fs_phy_model u_phy (
        .clk (clk),
        .oe  (phy_oe),
        .dp  (phy_dp),
        .dm  (phy_dm)
    );

    // ------------------------------------------------------------ TB CRC
    function [4:0] crc5fn;
        input [10:0] d;
        integer i;
        reg [4:0] c;
        begin
            c = 5'h1F;
            for (i = 0; i < 11; i = i + 1)
                c = (c[0] ^ d[i]) ? ((c >> 1) ^ 5'h14) : (c >> 1);
            crc5fn = ~c;
        end
    endfunction

    function [15:0] crc16fn;
        input [127:0] d;
        input [7:0]   len;
        integer i, b;
        reg [15:0] c;
        reg [7:0]  by;
        begin
            c = 16'hFFFF;
            for (i = 0; i < 16; i = i + 1) begin
                if (i < len) begin
                    by = d[8*i +: 8];
                    for (b = 0; b < 8; b = b + 1)
                        c = (c[0] ^ by[b]) ? ((c >> 1) ^ 16'hA001) : (c >> 1);
                end
            end
            crc16fn = ~c;
        end
    endfunction

    integer fails = 0;

    // ------------------------------------------------------------ TX monitor
    // J=1, K=2, SE0=0, SE1=3 (SE1 must not be aliased to J)
    wire [1:0] tx_line = tx_dp ? (tx_dm ? 2'd3 : 2'd1) : (tx_dm ? 2'd2 : 2'd0);
    reg  [1:0] mon_l [0:8191];
    integer    mon_n = 0;
    reg        mon_rec = 1'b0;
    reg        mon_clear = 1'b0;
    integer    mon_pkt_cnt = 0;
    integer    mon_start [0:15];
    integer    mon_end   [0:15];
    integer    mon_tstart[0:15];
    integer    cyc = 0;
    integer    tx_done_cnt = 0;
    integer    tx_abort_cnt = 0;

    always @(posedge clk) cyc <= cyc + 1;

    always @(posedge clk) begin
        if (mon_clear) begin
            mon_n       <= 0;
            mon_rec     <= 1'b0;
            mon_pkt_cnt <= 0;
        end else if (tx_oe) begin
            if (!mon_rec) begin
                mon_start[mon_pkt_cnt]  <= mon_n;
                mon_tstart[mon_pkt_cnt] <= cyc;
                mon_rec <= 1'b1;
            end
            if (mon_n < 8192) mon_l[mon_n] <= tx_line;
            mon_n <= mon_n + 1;
        end else if (mon_rec) begin
            mon_rec <= 1'b0;
            mon_end[mon_pkt_cnt] <= mon_n;
            mon_pkt_cnt <= mon_pkt_cnt + 1;
        end
        if (tx_done)  tx_done_cnt  <= tx_done_cnt + 1;
        if (tx_abort) tx_abort_cnt <= tx_abort_cnt + 1;
    end

    // ------------------------------------------------------------ TX decoder
    integer   dec_errs;
    integer   dec_nbits;
    reg [1:0] dec_bits [0:2047];
    integer   dec_stuff;
    integer   dec_nbytes;
    integer   dec_first_k;
    integer   dec_eop_start;
    reg [7:0] dec_bytes [0:127];

    task decode_tx;
        input integer base;
        input integer len;
        integer i, p, s, k, cellv, prevc;
        reg raw;
        integer ones, bitpos, stuffcnt, nbytes;
        reg [7:0] sh;
        begin
            dec_errs = 0;
            dec_nbits = 0;
            dec_stuff = 0;
            dec_nbytes = 0;
            dec_first_k = -1;
            dec_eop_start = -1;

            // first K after tx_oe rise is the start of SYNC bit 0
            s = -1;
            for (i = 0; i < len; i = i + 1) begin
                if (s < 0) begin
                    if (mon_l[base + i] == 2'd2) s = i;
                    else if (mon_l[base + i] != 2'd1) begin
                        $display("  decode: line %0d before SYNC at sample %0d",
                                 mon_l[base + i], i);
                        dec_errs = dec_errs + 1;
                    end
                end
            end
            if (s < 0) begin
                $display("  decode: no SYNC K found (len=%0d)", len);
                dec_errs = dec_errs + 1;
            end else begin
                dec_first_k = s;
                p = s;
                prevc = 1;                     // idle J
                k = 1;
                while (k && (p + 4 < len)) begin
                    cellv = mon_l[base + p];
                    for (i = 1; i < 5; i = i + 1)
                        if (mon_l[base + p + i] != cellv) begin
                            $display("  decode: bit cell not constant at sample %0d",
                                     p + i);
                            dec_errs = dec_errs + 1;
                        end
                    if (cellv == 2'd0) begin
                        k = 0;                 // EOP starts here
                        dec_eop_start = p;
                    end else if (cellv == 2'd3) begin
                        $display("  decode: SE1 at sample %0d", p);
                        dec_errs = dec_errs + 1;
                        dec_eop_start = p;
                        k = 0;
                    end else begin
                        raw = (cellv == prevc) ? 1'b1 : 1'b0;
                        if (dec_nbits < 2048)
                            dec_bits[dec_nbits] = raw;
                        dec_nbits = dec_nbits + 1;
                        prevc = cellv;
                        p = p + 5;
                    end
                end

                // EOP must be exactly 10 SE0 samples + 5 J samples
                if (p + 15 != len) begin
                    $display("  decode: EOP window eop=%0d len=%0d want=%0d",
                             p, len, p + 15);
                    dec_errs = dec_errs + 1;
                end
                for (i = 0; i < 10 && (p + i) < len; i = i + 1)
                    if (mon_l[base + p + i] != 2'd0) begin
                        $display("  decode: SE0 expected at sample %0d got %0d",
                                 p + i, mon_l[base + p + i]);
                        dec_errs = dec_errs + 1;
                    end
                for (i = 10; i < 15 && (p + i) < len; i = i + 1)
                    if (mon_l[base + p + i] != 2'd1) begin
                        $display("  decode: J expected at sample %0d got %0d",
                                 p + i, mon_l[base + p + i]);
                        dec_errs = dec_errs + 1;
                    end

                // SYNC + destuff + bytes
                if (dec_nbits < 8) begin
                    $display("  decode: too few raw bits (%0d)", dec_nbits);
                    dec_errs = dec_errs + 1;
                end else begin
                    for (i = 0; i < 8; i = i + 1)
                        if (dec_bits[i] != ((i == 7) ? 1'b1 : 1'b0)) begin
                            $display("  decode: SYNC bit %0d = %b", i, dec_bits[i]);
                            dec_errs = dec_errs + 1;
                        end
                    ones = 0; bitpos = 0; sh = 8'h00;
                    stuffcnt = 0; nbytes = 0;
                    for (i = 8; i < dec_nbits; i = i + 1) begin
                        raw = dec_bits[i];
                        if (ones == 6) begin
                            if (raw != 1'b0) begin
                                $display("  decode: bit-stuff violation at raw bit %0d",
                                         i);
                                dec_errs = dec_errs + 1;
                            end
                            ones = 0;
                            stuffcnt = stuffcnt + 1;
                        end else begin
                            sh = {raw, sh[7:1]};
                            if (raw) ones = ones + 1;
                            else     ones = 0;
                            bitpos = bitpos + 1;
                            if (bitpos == 8) begin
                                dec_bytes[nbytes] = sh;
                                nbytes = nbytes + 1;
                                bitpos = 0;
                            end
                        end
                    end
                    if (bitpos != 0) begin
                        $display("  decode: partial byte (%0d bits)", bitpos);
                        dec_errs = dec_errs + 1;
                    end
                    if (ones == 6) begin
                        $display("  decode: six ones before EOP, no stuff bit");
                        dec_errs = dec_errs + 1;
                    end
                    dec_stuff  = stuffcnt;
                    dec_nbytes = nbytes;
                end
            end
        end
    endtask

    // Stuff-bit count of a byte stream, including a trailing stuff bit
    // before EOP (USB 2.0 7.1.9) when the last byte ends with six ones.
    function integer calc_stuff;
        input integer nb;
        integer ii, bb, ones, cnt;
        reg [7:0] by;
        begin
            ones = 0; cnt = 0;
            for (ii = 0; ii < nb; ii = ii + 1) begin
                by = dec_bytes[ii];
                for (bb = 0; bb < 8; bb = bb + 1) begin
                    if (ones == 6) begin
                        cnt = cnt + 1;
                        ones = 0;
                    end
                    if (by[bb]) ones = ones + 1;
                    else        ones = 0;
                end
            end
            if (ones == 6) cnt = cnt + 1;
            calc_stuff = cnt;
        end
    endfunction

    // ------------------------------------------------------------ RX capture
    reg  [7:0] rx_cap [0:127];
    integer    rx_n = 0;
    reg        rx_end_seen = 1'b0;
    reg        rx_end_err  = 1'b0;
    reg        rx_clr = 1'b0;

    always @(posedge clk) begin
        if (rx_clr) begin
            rx_n        <= 0;
            rx_end_seen <= 1'b0;
            rx_end_err  <= 1'b0;
        end else begin
            if (rx_valid) begin
                if (rx_n < 128) rx_cap[rx_n] <= rx_data;
                rx_n <= rx_n + 1;
            end
            if (rx_end) begin
                rx_end_seen <= 1'b1;
                rx_end_err  <= rx_err;
            end
        end
    end

    // ------------------------------------------------------------ TX source
    reg  [7:0] tt_bytes [0:31];
    integer    tt_n;

    task tx_send_pkt;
        integer idx;
        begin
            idx = 0;
            @(negedge clk);
            tx_valid = 1'b1;
            tx_data  = tt_bytes[0];
            tx_last  = (tt_n == 1);
            while (idx < tt_n) begin
                @(posedge clk);
                if (tx_ack) begin
                    idx = idx + 1;
                    if (idx < tt_n) begin
                        @(negedge clk);
                        tx_data = tt_bytes[idx];
                        tx_last = (idx == tt_n - 1);
                    end else begin
                        @(negedge clk);
                        tx_valid = 1'b0;
                        tx_last  = 1'b0;
                    end
                end
            end
        end
    endtask

    // Slow source: varied delays between bytes, and the byte at bnd_idx is
    // presented exactly on the bit boundary when the buffer is empty.
    task tx_send_slow_boundary;
        input integer bnd_idx;
        integer idx, dly;
        begin
            idx = 0;
            @(negedge clk);
            tx_valid = 1'b1;
            tx_data  = tt_bytes[0];
            tx_last  = (tt_n == 1);
            @(posedge clk);
            while (!tx_ack) @(posedge clk);
            idx = 1;
            @(negedge clk);
            tx_valid = 1'b0;
            tx_last  = 1'b0;
            while (idx < tt_n) begin
                if (idx == bnd_idx) begin
                    @(negedge clk);
                    while (!(u_dut.tx_st == 3'd2 && u_dut.phase == 3'd4 &&
                             u_dut.bits_left == 4'd0 && !u_dut.buf_valid &&
                             !u_dut.last_byte && !u_dut.last_seen))
                        @(negedge clk);
                    tx_valid = 1'b1;
                    tx_data  = tt_bytes[idx];
                    tx_last  = (idx == tt_n - 1);
                    @(posedge clk);
                    if (!tx_ack) begin
                        $display("FAIL slow: boundary byte not accepted");
                        fails = fails + 1;
                    end
                    idx = idx + 1;
                    @(negedge clk);
                    tx_valid = 1'b0;
                    tx_last  = 1'b0;
                end else begin
                    dly = ((idx * 7) % 19) + 1;
                    repeat (dly) @(negedge clk);
                    tx_valid = 1'b1;
                    tx_data  = tt_bytes[idx];
                    tx_last  = (idx == tt_n - 1);
                    @(posedge clk);
                    while (!tx_ack) @(posedge clk);
                    idx = idx + 1;
                    @(negedge clk);
                    tx_valid = 1'b0;
                    tx_last  = 1'b0;
                end
            end
        end
    endtask

    task wait_tx_done;
        input integer maxc;
        integer c, d0, a0;
        begin
            d0 = tx_done_cnt; a0 = tx_abort_cnt; c = 0;
            while (c < maxc && tx_done_cnt == d0 && tx_abort_cnt == a0) begin
                @(posedge clk); c = c + 1;
            end
            if (tx_abort_cnt != a0) begin
                $display("FAIL: tx_abort during packet");
                fails = fails + 1;
            end else if (tx_done_cnt == d0) begin
                $display("FAIL: tx_done timeout (%0d clocks)", maxc);
                fails = fails + 1;
            end
            repeat (4) @(posedge clk);
        end
    endtask

    task mon_reset;
        begin
            @(negedge clk); mon_clear = 1'b1;
            @(negedge clk); mon_clear = 1'b0;
        end
    endtask

    task rx_reset;
        begin
            @(negedge clk); rx_clr = 1'b1;
            @(negedge clk); rx_clr = 1'b0;
        end
    endtask

    task wait_rx_end;
        input integer maxc;
        integer c;
        begin
            c = 0;
            while (c < maxc && !rx_end_seen) begin
                @(posedge clk); c = c + 1;
            end
            if (!rx_end_seen) begin
                $display("FAIL: rx_end timeout (%0d clocks)", maxc);
                fails = fails + 1;
            end
            repeat (4) @(posedge clk);
        end
    endtask

    // ------------------------------------------------------------ tests
    reg [10:0]  field, field_dec;
    reg [4:0]   c5;
    reg [15:0]  c16, c16_dec;
    reg [127:0] pay, pay_dec;
    integer     i, c, d0, a0;
    integer     hold_c, hold_ok, acc_c;
    integer     gap_meas;
    reg [7:0]   exp_lo, exp_hi;
    reg [7:0]   eopw;

    initial begin
        rst = 1'b1;
        repeat (10) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        repeat (5) @(posedge clk);

        // ---- monitor SE1 encoding check (must not alias SE1 to J)
        $display("=== TB self-check: SE1 mapping and decoder SE1 cell (expected decode errors below) ===");
        force tx_dp = 1'b1;
        force tx_dm = 1'b1;
        #1;
        if (tx_line !== 2'd3) begin
            $display("FAIL: monitor maps SE1 to %0d, want 3", tx_line);
            fails = fails + 1;
        end
        release tx_dp;
        release tx_dm;
        #1;

        // ---- decoder SE1 cell check on a synthetic waveform
        @(negedge clk);
        mon_clear = 1'b0;
        mon_l[0] = 2'd1;                       // idle J
        for (i = 1; i <= 5; i = i + 1) mon_l[i] = 2'd2; // K cell (SYNC bit 0)
        for (i = 6; i <= 10; i = i + 1) mon_l[i] = 2'd3; // SE1 cell
        decode_tx(0, 11);
        if (dec_errs == 0) begin
            $display("FAIL: decoder accepted a SE1 cell");
            fails = fails + 1;
        end

        // ============================================================ T1
        $display("=== T1 TX IN token ===");
        mon_reset;
        field = {4'h3, 7'h12};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h09;      // TXCMD IN
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        tt_n = 3;
        tx_send_pkt;
        wait_tx_done(4000);
        if (mon_pkt_cnt < 1) begin
            $display("FAIL T1: no TX packet captured");
            fails = fails + 1;
        end else begin
            decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0) begin
                $display("FAIL T1: wire decode errors = %0d", dec_errs);
                fails = fails + 1;
            end
            if (dec_nbytes != 3) begin
                $display("FAIL T1: decoded %0d bytes, want 3", dec_nbytes);
                fails = fails + 1;
            end else begin
                if (dec_bytes[0] !== 8'h69) begin
                    $display("FAIL T1: PID byte %02x want 69", dec_bytes[0]);
                    fails = fails + 1;
                end
                if (dec_bytes[1] !== field[7:0]) begin
                    $display("FAIL T1: field lo %02x want %02x",
                             dec_bytes[1], field[7:0]);
                    fails = fails + 1;
                end
                if (dec_bytes[2] !== {c5, field[10:8]}) begin
                    $display("FAIL T1: field hi/crc %02x want %02x",
                             dec_bytes[2], {c5, field[10:8]});
                    fails = fails + 1;
                end
                field_dec = {dec_bytes[2][2:0], dec_bytes[1]};
                if (field_dec !== field) begin
                    $display("FAIL T1: decoded field %03x want %03x",
                             field_dec, field);
                    fails = fails + 1;
                end
                if (dec_bytes[2][7:3] !== crc5fn(field_dec)) begin
                    $display("FAIL T1: CRC5 mismatch in decoded token");
                    fails = fails + 1;
                end
                if (dec_stuff != calc_stuff(dec_nbytes)) begin
                    $display("FAIL T1: stuff count %0d want %0d",
                             dec_stuff, calc_stuff(dec_nbytes));
                    fails = fails + 1;
                end
            end
            $display("T1 decoded: %0d bytes, %0d raw bits, %0d stuff bits, errs=%0d",
                     dec_nbytes, dec_nbits, dec_stuff, dec_errs);
        end

        // ============================================================ T1b
        $display("=== T1b TX ACK single-byte packet ===");
        mon_reset;
        tt_bytes[0] = 8'h40 | 8'h02;      // TXCMD ACK
        tt_n = 1;
        tx_send_pkt;
        wait_tx_done(4000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T1b: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        $display("T1b decoded: %0d bytes, %0d raw bits, errs=%0d",
                 dec_nbytes, dec_nbits, dec_errs);

        // ============================================================ T2
        $display("=== T2 TX DATA0 with 8x 0xFF payload (bit stuffing) ===");
        mon_reset;
        pay = 128'd0;
        for (i = 0; i < 8; i = i + 1)
            pay[8*i +: 8] = 8'hFF;
        c16 = crc16fn(pay, 8'd8);
        tt_bytes[0] = 8'h40 | 8'h03;      // TXCMD DATA0
        for (i = 0; i < 8; i = i + 1)
            tt_bytes[1 + i] = 8'hFF;
        tt_bytes[9]  = c16[7:0];
        tt_bytes[10] = c16[15:8];
        tt_n = 11;
        tx_send_pkt;
        wait_tx_done(12000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0) begin
            $display("FAIL T2: wire decode errors = %0d", dec_errs);
            fails = fails + 1;
        end
        if (dec_nbytes != 11) begin
            $display("FAIL T2: decoded %0d bytes, want 11", dec_nbytes);
            fails = fails + 1;
        end else begin
            if (dec_bytes[0] !== 8'hC3) begin
                $display("FAIL T2: PID byte %02x want C3", dec_bytes[0]);
                fails = fails + 1;
            end
            for (i = 0; i < 8; i = i + 1)
                if (dec_bytes[1 + i] !== 8'hFF) begin
                    $display("FAIL T2: payload[%0d]=%02x want FF",
                             i, dec_bytes[1 + i]);
                    fails = fails + 1;
                end
            if (dec_bytes[9] !== c16[7:0] || dec_bytes[10] !== c16[15:8]) begin
                $display("FAIL T2: CRC bytes %02x %02x want %02x %02x",
                         dec_bytes[9], dec_bytes[10], c16[7:0], c16[15:8]);
                fails = fails + 1;
            end
            if (dec_stuff == 0) begin
                $display("FAIL T2: no stuffed bits observed");
                fails = fails + 1;
            end
            if (dec_stuff != calc_stuff(dec_nbytes)) begin
                $display("FAIL T2: stuff count %0d want %0d",
                         dec_stuff, calc_stuff(dec_nbytes));
                fails = fails + 1;
            end
            pay_dec = 128'd0;
            for (i = 0; i < 8; i = i + 1)
                pay_dec[8*i +: 8] = dec_bytes[1 + i];
            c16_dec = crc16fn(pay_dec, 8'd8);
            if (c16_dec !== {dec_bytes[10], dec_bytes[9]}) begin
                $display("FAIL T2: CRC16 decode mismatch %04x vs %04x",
                         c16_dec, {dec_bytes[10], dec_bytes[9]});
                fails = fails + 1;
            end
        end
        $display("T2 decoded: %0d bytes, %0d raw bits, %0d stuff bits, errs=%0d",
                 dec_nbytes, dec_nbits, dec_stuff, dec_errs);

        // ============================================================ T2b
        $display("=== T2b TX DATA0 F9: six trailing ones + trailing stuff bit ===");
        mon_reset;
        pay = 128'd0;
        pay[7:0] = 8'hF9;
        c16 = crc16fn(pay, 8'd1);          // 0xFD80 -> bytes 80 FD
        tt_bytes[0] = 8'h40 | 8'h03;
        tt_bytes[1] = 8'hF9;
        tt_bytes[2] = c16[7:0];
        tt_bytes[3] = c16[15:8];
        tt_n = 4;
        tx_send_pkt;
        wait_tx_done(8000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 4) begin
            $display("FAIL T2b: errs=%0d n=%0d", dec_errs, dec_nbytes);
            fails = fails + 1;
        end else begin
            if (dec_bytes[0] !== 8'hC3 || dec_bytes[1] !== 8'hF9 ||
                dec_bytes[2] !== c16[7:0] || dec_bytes[3] !== c16[15:8]) begin
                $display("FAIL T2b: bytes %02x %02x %02x %02x",
                         dec_bytes[0], dec_bytes[1], dec_bytes[2], dec_bytes[3]);
                fails = fails + 1;
            end
            if (dec_stuff < 1 || dec_stuff != calc_stuff(dec_nbytes)) begin
                $display("FAIL T2b: trailing stuff count %0d want %0d",
                         dec_stuff, calc_stuff(dec_nbytes));
                fails = fails + 1;
            end
        end
        $display("T2b decoded: %0d bytes, %0d raw bits, %0d stuff bits, errs=%0d",
                 dec_nbytes, dec_nbits, dec_stuff, dec_errs);

        // ============================================================ T3
        $display("=== T3 RX DATA0 8-byte payload + CRC16 ===");
        pay = 128'd0;
        pay[7:0]   = 8'h11; pay[15:8]  = 8'h22;
        pay[23:16] = 8'h33; pay[31:24] = 8'h44;
        pay[39:32] = 8'hFF; pay[47:40] = 8'h00;
        pay[55:48] = 8'hAA; pay[63:56] = 8'h55;
        c16 = crc16fn(pay, 8'd8);
        rx_reset;
        repeat (14) @(posedge clk);        // legal device gap after our TX
        u_phy.send_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b0) begin
            $display("FAIL T3: rx_err=1 on good DATA0");
            fails = fails + 1;
        end
        if (rx_n != 11) begin
            $display("FAIL T3: received %0d bytes, want 11", rx_n);
            fails = fails + 1;
        end else begin
            if (rx_cap[0] !== 8'hC3) begin
                $display("FAIL T3: PID byte %02x want C3", rx_cap[0]);
                fails = fails + 1;
            end
            for (i = 0; i < 8; i = i + 1)
                if (rx_cap[1 + i] !== pay[8*i +: 8]) begin
                    $display("FAIL T3: payload[%0d]=%02x want %02x",
                             i, rx_cap[1 + i], pay[8*i +: 8]);
                    fails = fails + 1;
                end
            if (rx_cap[9] !== c16[7:0] || rx_cap[10] !== c16[15:8]) begin
                $display("FAIL T3: CRC %02x %02x want %02x %02x",
                         rx_cap[9], rx_cap[10], c16[7:0], c16[15:8]);
                fails = fails + 1;
            end
        end
        $display("T3 received: %0d bytes, end=%b err=%b",
                 rx_n, rx_end_seen, rx_end_err);

        // ============================================================ T3b
        $display("=== T3b RX token CRC5 (good / bad) ===");
        field = {4'h2, 7'h05};
        c5 = crc5fn(field);
        rx_reset;
        u_phy.send_packet(4'h1, 2'd1, 128'd0, 8'd0, field, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 3) begin
            $display("FAIL T3b good: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end else if (rx_cap[0] !== 8'hE1 || rx_cap[1] !== field[7:0] ||
                     rx_cap[2] !== {c5, field[10:8]}) begin
            $display("FAIL T3b good bytes: %02x %02x %02x",
                     rx_cap[0], rx_cap[1], rx_cap[2]);
            fails = fails + 1;
        end
        $display("T3b token good: n=%0d bytes=%02x %02x %02x err=%b",
                 rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_end_err);

        rx_reset;
        u_phy.send_packet(4'h1, 2'd1, 128'd0, 8'd0, field, 1'b1, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T3b bad CRC5: rx_err=0");
            fails = fails + 1;
        end
        $display("T3b token bad CRC5: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T4
        $display("=== T4 RX DATA0 with bad CRC16 ===");
        rx_reset;
        u_phy.send_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b1, 1'b0);
        wait_rx_end(6000);
        if (!rx_end_seen) begin
            $display("FAIL T4: no rx_end");
            fails = fails + 1;
        end
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T4: rx_err=0 on bad CRC16");
            fails = fails + 1;
        end
        if (rx_n != 11) begin
            $display("FAIL T4: bytes still expected (11), got %0d", rx_n);
            fails = fails + 1;
        end
        $display("T4 received: %0d bytes, end=%b err=%b",
                 rx_n, rx_end_seen, rx_end_err);

        // ============================================================ T5
        $display("=== T5 RX ACK / NAK / STALL ===");
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T5 ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T5 ACK: n=%0d byte=%02x err=%b", rx_n, rx_cap[0], rx_end_err);

        rx_reset;
        u_phy.send_packet(4'hA, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'h5A) begin
            $display("FAIL T5 NAK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T5 NAK: n=%0d byte=%02x err=%b", rx_n, rx_cap[0], rx_end_err);

        rx_reset;
        u_phy.send_packet(4'hE, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'h1E) begin
            $display("FAIL T5 STALL: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T5 STALL: n=%0d byte=%02x err=%b", rx_n, rx_cap[0], rx_end_err);

        // ============================================================ T6
        $display("=== T6 RX bit-stuff violation (mid-packet) ===");
        rx_reset;
        pay = 128'd0;
        pay[7:0]  = 8'hFF;
        pay[15:8] = 8'hFF;
        u_phy.send_packet(4'h3, 2'd0, pay, 8'd2, 11'd0, 1'b0, 1'b1);
        wait_rx_end(6000);
        if (!rx_end_seen || rx_end_err !== 1'b1) begin
            $display("FAIL T6: end=%b rx_err=%b", rx_end_seen, rx_end_err);
            fails = fails + 1;
        end
        $display("T6 received: %0d bytes, end=%b err=%b",
                 rx_n, rx_end_seen, rx_end_err);

        // ============================================================ T6b
        $display("=== T6b RX DATA0 F0 + CRC 40 FB with hub dribble ===");
        pay = 128'd0;
        pay[7:0] = 8'hF0;
        c16 = crc16fn(pay, 8'd1);          // 0xFB40 -> bytes 40 FB
        rx_reset;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd1, 1'b0, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b0 || rx_n != 4) begin
            $display("FAIL T6b: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end else if (rx_cap[0] !== 8'hC3 || rx_cap[1] !== 8'hF0 ||
                     rx_cap[2] !== c16[7:0] || rx_cap[3] !== c16[15:8]) begin
            $display("FAIL T6b bytes: %02x %02x %02x %02x",
                     rx_cap[0], rx_cap[1], rx_cap[2], rx_cap[3]);
            fails = fails + 1;
        end
        $display("T6b dribble: n=%0d bytes=%02x %02x %02x %02x err=%b",
                 rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_cap[3], rx_end_err);

        // ============================================================ T6c
        $display("=== T6c RX same packet with explicit extra raw 0 bit ===");
        rx_reset;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd0, 1'b1, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6c: rx_err=0 on extra bit");
            fails = fails + 1;
        end
        $display("T6c extra bit: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6d
        $display("=== T6d RX DATA0 F9 (trailing 6 ones + stuff 0) + dribble ===");
        pay = 128'd0;
        pay[7:0] = 8'hF9;
        c16 = crc16fn(pay, 8'd1);          // 0xFD80
        rx_reset;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd1, 1'b0, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b0 || rx_n != 4 ||
            rx_cap[0] !== 8'hC3 || rx_cap[1] !== 8'hF9 ||
            rx_cap[2] !== c16[7:0] || rx_cap[3] !== c16[15:8]) begin
            $display("FAIL T6d: n=%0d bytes=%02x %02x %02x %02x err=%b",
                     rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_cap[3], rx_end_err);
            fails = fails + 1;
        end
        $display("T6d trailing6+dribble: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6i
        // USB 2.0 7.1.9.1 / UTMI 5.11: transmitter MUST insert a stuffed 0
        // after six ones even before EOP.  Seven raw ones in a row with no
        // stuffed 0 is a bit-stuff violation -> rx_err=1.  (A legal trailing
        // dribble stretches the stuffed 0 itself; see T6d/T6b, rx_err=0.)
        $display("=== T6i RX F9: trailing 7th one without stuffed 0 -> bit-stuff violation ===");
        c16 = crc16fn(pay, 8'd1);
        rx_reset;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b1,
                              8'd10, 2'd1, 1'b0, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6i: rx_err=0 on seven trailing ones (want bit-stuff error)");
            fails = fails + 1;
        end
        $display("T6i 7 ones (no stuffed 0): n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6j
        // 7th one followed by one more raw 0 bit before EOP: not dribble
        $display("=== T6j RX F9: 7th one + extra raw 0 before EOP -> error ===");
        rx_reset;
        u_phy.send_packet_full(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b1,
                               8'd10, 2'd1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6j: rx_err=0 on 7th one + raw 0");
            fails = fails + 1;
        end
        $display("T6j 7 ones+0: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6k
        // 7th one followed by one more raw 1 bit before EOP: not dribble
        $display("=== T6k RX F9: 7th one + extra raw 1 before EOP -> error ===");
        rx_reset;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b1,
                              8'd10, 2'd2, 1'b0, 1'b0, 1'b0);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6k: rx_err=0 on 7th one + raw 1");
            fails = fails + 1;
        end
        $display("T6k 7 ones+1: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6l
        // Mid-packet continuation after the 7th one: six ones + 7th one
        // inserted instead of the stuffed bit, then the next real data bit 0.
        // With the error suppressed the rest of the packet decodes/CRCs ok,
        // so this specifically catches a missing "bit after 7th one" error.
        $display("=== T6l RX 7th one + next real data bit 0 -> error ===");
        pay = 128'd0;
        pay[7:0] = 8'h7E;                  // six ones then raw 0
        rx_reset;
        u_phy.send_packet_full(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b1,
                               8'd10, 2'd0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6l: rx_err=0 on 7th one + next data bit 0");
            fails = fails + 1;
        end
        $display("T6l mid 7 ones + 0: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6m
        // Same mid-packet case with next real data bit 1
        $display("=== T6m RX 7th one + next real data bit 1 -> error ===");
        pay = 128'd0;
        pay[7:0] = 8'hFE;                  // six ones then raw 1
        rx_reset;
        u_phy.send_packet_full(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b1,
                               8'd10, 2'd0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1);
        wait_rx_end(6000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6m: rx_err=0 on 7th one + next data bit 1");
            fails = fails + 1;
        end
        $display("T6m mid 7 ones + 1: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6e
        $display("=== T6e RX EOP SE0 widths 4/5/8/16 clocks ===");
        for (i = 0; i < 4; i = i + 1) begin
            case (i)
            0: eopw = 8'd4;
            1: eopw = 8'd5;
            2: eopw = 8'd8;
            default: eopw = 8'd16;
            endcase
            rx_reset;
            u_phy.send_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                                  eopw, 2'd0, 1'b0, 1'b0, 1'b0);
            wait_rx_end(2000);
            if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
                $display("FAIL T6e EOP=%0d: n=%0d byte=%02x err=%b",
                         eopw, rx_n, rx_cap[0], rx_end_err);
                fails = fails + 1;
            end
            $display("T6e EOP=%0d: n=%0d err=%b", eopw, rx_n, rx_end_err);
        end

        // ============================================================ T6f
        $display("=== T6f RX EOP SE0 ending in K (not J) ===");
        rx_reset;
        u_phy.send_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd0, 1'b0, 1'b1, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6f: rx_err=0 when EOP ends in K");
            fails = fails + 1;
        end
        $display("T6f EOP->K: n=%0d err=%b", rx_n, rx_end_err);

        // ============================================================ T6g
        $display("=== T6g RX SE1 during packet ===");
        rx_reset;
        pay = 128'd0;
        pay[7:0] = 8'h12;
        u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd0, 1'b0, 1'b0, 1'b1);
        if (!rx_end_seen || rx_end_err !== 1'b1) begin
            $display("FAIL T6g SE1: end=%b err=%b", rx_end_seen, rx_end_err);
            fails = fails + 1;
        end
        repeat (20) @(posedge clk);
        // recovery: normal packet accepted after the SE1-corrupted one
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T6g recovery: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        $display("T6g SE1: err=1, recovery ACK err=%b", rx_end_err);

        // ============================================================ T6h
        $display("=== T6h RX noise K pulse / false-start timeout ===");
        rx_reset;
        u_phy.k_pulse(8'd12);
        repeat (60) @(posedge clk);
        if (!rx_end_seen || rx_end_err !== 1'b1) begin
            $display("FAIL T6h noise: no timeout end=%b err=%b",
                     rx_end_seen, rx_end_err);
            fails = fails + 1;
        end
        if (rx_n != 0) begin
            $display("FAIL T6h noise: emitted %0d rx bytes", rx_n);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T6h after noise: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        $display("T6h noise timeout ok, next ACK err=%b", rx_end_err);

        // ============================================================ T7
        $display("=== T7 TX then RX back to back ===");
        mon_reset;
        field = {4'h0, 7'h01};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h01;      // TXCMD OUT
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        tt_n = 3;
        tx_send_pkt;
        wait_tx_done(4000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 3 || dec_bytes[0] !== 8'hE1) begin
            $display("FAIL T7 TX: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        if (tx_oe !== 1'b0) begin
            $display("FAIL T7: tx_oe still high after tx_done");
            fails = fails + 1;
        end
        repeat (10) @(posedge clk);        // legal device inter-packet gap
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T7 RX: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T7: tx bytes=%0d, rx ACK n=%0d byte=%02x err=%b",
                 dec_nbytes, rx_n, rx_cap[0], rx_end_err);

        // ============================================================ T8
        $display("=== T8 TX loopback into own RX: must be gated ===");
        loop_en = 1'b1;
        mon_reset;
        rx_reset;
        pay = 128'd0;
        pay[7:0] = 8'h5A;
        c16 = crc16fn(pay, 8'd1);
        tt_bytes[0] = 8'h40 | 8'h0B;      // TXCMD DATA1
        tt_bytes[1] = 8'h5A;
        tt_bytes[2] = c16[7:0];
        tt_bytes[3] = c16[15:8];
        tt_n = 4;
        tx_send_pkt;
        wait_tx_done(8000);               // includes 4 clocks after release
        if (rx_n != 0 || rx_end_seen) begin
            $display("FAIL T8: RX activity during/just after own TX: n=%0d end=%b",
                     rx_n, rx_end_seen);
            fails = fails + 1;
        end
        repeat (4) @(posedge clk);
        if (rx_n != 0 || rx_end_seen) begin
            $display("FAIL T8: RX activity ~8 clocks after TX release: n=%0d end=%b",
                     rx_n, rx_end_seen);
            fails = fails + 1;
        end
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0) begin
            $display("FAIL T8: TX decode errors = %0d", dec_errs);
            fails = fails + 1;
        end
        repeat (6) @(posedge clk);        // now past the 10-clock blank
        // device ACK after legal gap; loopback is still on
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(3000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T8 post-TX ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T8 loopback gating ok, post-TX ACK n=%0d byte=%02x err=%b",
                 rx_n, rx_cap[0], rx_end_err);
        loop_en = 1'b0;
        repeat (20) @(posedge clk);

        // ============================================================ T9
        $display("=== T9 TX watchdog abort ===");
        mon_reset;
        @(negedge clk);
        tx_valid = 1'b1; tx_data = 8'h43; tx_last = 1'b0;   // DATA0 TXCMD
        @(posedge clk);
        while (!tx_ack) @(posedge clk);
        @(negedge clk);
        tx_data = 8'h00; tx_last = 1'b0;
        @(posedge clk);
        while (!tx_ack) @(posedge clk);
        @(negedge clk);
        tx_valid = 1'b0;
        a0 = tx_abort_cnt; d0 = tx_done_cnt; c = 0;
        while (c < 12000 && tx_abort_cnt == a0 && tx_done_cnt == d0) begin
            @(posedge clk); c = c + 1;
        end
        if (tx_abort_cnt == a0) begin
            $display("FAIL T9: no tx_abort within %0d clocks (done=%0d)",
                     c, tx_done_cnt - d0);
            fails = fails + 1;
        end
        if (tx_done_cnt != d0) begin
            $display("FAIL T9: tx_done asserted on aborted packet");
            fails = fails + 1;
        end
        repeat (4) @(posedge clk);
        if (tx_oe !== 1'b0) begin
            $display("FAIL T9: tx_oe still high after abort");
            fails = fails + 1;
        end
        $display("T9 abort after %0d clocks, tx_done=%0d, tx_oe=%b",
                 c, tx_done_cnt - d0, tx_oe);
        repeat (20) @(posedge clk);

        // ============================================================ T9b
        $display("=== T9b TX next byte 1 clock after boundary -> abort ===");
        mon_reset;
        d0 = tx_done_cnt;
        a0 = tx_abort_cnt;
        field = {4'h0, 7'h01};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h01;      // OUT token
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        // send byte0 (TXCMD) and byte1 normally
        @(negedge clk);
        tx_valid = 1'b1; tx_data = tt_bytes[0]; tx_last = 1'b0;
        @(posedge clk);
        while (!tx_ack) @(posedge clk);
        @(negedge clk);
        tx_data = tt_bytes[1]; tx_last = 1'b0;
        @(posedge clk);
        while (!tx_ack) @(posedge clk);
        @(negedge clk);
        tx_valid = 1'b0;
        // wait for the boundary where byte2 would be needed
        @(negedge clk);
        while (!(u_dut.tx_st == 3'd2 && u_dut.phase == 3'd4 &&
                 u_dut.bits_left == 4'd0 && !u_dut.buf_valid &&
                 !u_dut.last_byte && !u_dut.last_seen))
            @(negedge clk);
        @(posedge clk);                   // boundary: DUT must abort here
        @(negedge clk);
        tx_valid = 1'b1;                  // 1 clock too late
        tx_data  = tt_bytes[2];
        tx_last  = 1'b1;
        @(posedge clk);
        if (tx_ack) begin
            $display("FAIL T9b: late byte accepted after abort");
            fails = fails + 1;
        end
        @(negedge clk);
        tx_valid = 1'b0; tx_last = 1'b0;
        repeat (10) @(posedge clk);
        if (tx_abort_cnt != a0 + 1) begin
            $display("FAIL T9b: tx_abort count %0d want %0d",
                     tx_abort_cnt - a0, 1);
            fails = fails + 1;
        end
        if (tx_done_cnt != d0) begin
            $display("FAIL T9b: tx_done asserted on underrun");
            fails = fails + 1;
        end
        if (tx_oe !== 1'b0) begin
            $display("FAIL T9b: tx_oe high after abort");
            fails = fails + 1;
        end
        if (mon_pkt_cnt < 1) begin
            $display("FAIL T9b: no wire capture");
            fails = fails + 1;
        end else begin
            decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
            if ((mon_end[0] - mon_start[0]) != 121) begin
                $display("FAIL T9b: wire length %0d, want 121 (stretched bit?)",
                         mon_end[0] - mon_start[0]);
                fails = fails + 1;
            end
        end
        $display("T9b: abort ok, wire samples=%0d, tx_done=%0d",
                 mon_end[0] - mon_start[0], tx_done_cnt - d0);
        repeat (20) @(posedge clk);

        // ============================================================ T10
        $display("=== T10 TX back-to-back two packets ===");
        mon_reset;
        field = {4'h2, 7'h05};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h09;      // IN
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        tt_n = 3;
        tx_send_pkt;
        // wait tx_done at minimum latency, then immediately send packet 2
        @(posedge clk);
        while (!tx_done) @(posedge clk);
        tt_bytes[0] = 8'h40 | 8'h02;      // ACK single byte
        tt_n = 1;
        tx_send_pkt;
        wait_tx_done(4000);
        if (mon_pkt_cnt < 2) begin
            $display("FAIL T10: captured %0d packets, want 2", mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
            gap_meas = mon_tstart[0] + dec_eop_start + 10; // SE0->J of pkt1
            if (dec_errs != 0 || dec_nbytes != 3 || dec_bytes[0] !== 8'h69) begin
                $display("FAIL T10 pkt1: errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
            decode_tx(mon_start[1], mon_end[1] - mon_start[1]);
            if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
                $display("FAIL T10 pkt2: errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
            gap_meas = (mon_tstart[1] + dec_first_k) - gap_meas;
            $display("T10: packets captured=%0d, SE0->J to next K = %0d clocks",
                     mon_pkt_cnt, gap_meas);
            if (gap_meas < 15) begin
                $display("FAIL T10: inter-packet gap %0d < 15 clocks", gap_meas);
                fails = fails + 1;
            end
        end
        if (mon_pkt_cnt < 2) $display("T10: packets captured=%0d", mon_pkt_cnt);

        // ============================================================ T12
        $display("=== T12 TXCMD of next packet presented during current packet ===");
        mon_reset;
        gap_meas = 0;
        d0 = tx_done_cnt;
        tt_bytes[0] = 8'h42;              // pkt1: ACK single byte
        tt_n = 1;
        tx_send_pkt;
        // present pkt2 TXCMD immediately, while pkt1 is still on the wire
        @(negedge clk);
        tx_valid = 1'b1;
        tx_data  = 8'h4A;                 // NAK single byte
        tx_last  = 1'b1;
        c = 0;
        @(posedge clk);
        while (!tx_ack && c < 300) begin
            @(posedge clk);
            c = c + 1;
        end
        acc_c = c;
        if (!tx_ack) begin
            $display("FAIL T12: second TXCMD not accepted");
            fails = fails + 1;
        end
        if (acc_c < 70) begin
            $display("FAIL T12: TXCMD accepted during current packet (c=%0d)", acc_c);
            fails = fails + 1;
        end
        @(negedge clk);
        tx_valid = 1'b0;
        tx_last  = 1'b0;
        c = 0;
        while (tx_done_cnt < d0 + 2 && c < 4000) begin
            @(posedge clk);
            c = c + 1;
        end
        if (tx_done_cnt < d0 + 2) begin
            $display("FAIL T12: second tx_done missing");
            fails = fails + 1;
        end
        repeat (4) @(posedge clk);
        if (mon_pkt_cnt < 2) begin
            $display("FAIL T12: captured %0d packets, want 2", mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
            gap_meas = mon_tstart[0] + dec_eop_start + 10; // SE0->J pkt1
            if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
                $display("FAIL T12 pkt1: errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
            decode_tx(mon_start[1], mon_end[1] - mon_start[1]);
            if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'h5A) begin
                $display("FAIL T12 pkt2: errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
            gap_meas = (mon_tstart[1] + dec_first_k) - gap_meas;
            if (gap_meas < 15) begin
                $display("FAIL T12: inter-packet gap %0d < 15 clocks", gap_meas);
                fails = fails + 1;
            end
        end
        $display("T12: second TXCMD accepted after %0d clocks, gap=%0d clocks, packets=%0d",
                 acc_c, gap_meas, mon_pkt_cnt);

        // ============================================================ T11
        $display("=== T11 TX slow source, one byte exactly on bit boundary ===");
        mon_reset;
        pay = 128'd0;
        pay[7:0]  = 8'hA5;
        pay[15:8] = 8'h5A;
        c16 = crc16fn(pay, 8'd2);
        tt_bytes[0] = 8'h40 | 8'h03;      // DATA0
        tt_bytes[1] = 8'hA5;
        tt_bytes[2] = 8'h5A;
        tt_bytes[3] = c16[7:0];
        tt_bytes[4] = c16[15:8];
        tt_n = 5;
        tx_send_slow_boundary(3);
        wait_tx_done(12000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 5) begin
            $display("FAIL T11: errs=%0d n=%0d", dec_errs, dec_nbytes);
            fails = fails + 1;
        end else if (dec_bytes[0] !== 8'hC3 || dec_bytes[1] !== 8'hA5 ||
                     dec_bytes[2] !== 8'h5A || dec_bytes[3] !== c16[7:0] ||
                     dec_bytes[4] !== c16[15:8]) begin
            $display("FAIL T11 bytes: %02x %02x %02x %02x %02x",
                     dec_bytes[0], dec_bytes[1], dec_bytes[2],
                     dec_bytes[3], dec_bytes[4]);
            fails = fails + 1;
        end
        $display("T11 slow: n=%0d raw=%0d errs=%0d",
                 dec_nbytes, dec_nbits, dec_errs);

        // ============================================================ T14
        $display("=== T14 RX EOP -> own TX held off 2 bit times ===");
        rx_reset;
        mon_reset;
        pay = 128'd0;
        pay[7:0] = 8'h01;
        hold_c = 0;
        hold_ok = 0;
        fork
            u_phy.send_packet(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0);
            begin
                wait (rx_end_seen === 1'b1);
                @(negedge clk);
                tx_valid = 1'b1;
                tx_data  = 8'h42;          // TXCMD ACK, single byte
                tx_last  = 1'b1;
                while (!tx_ack && hold_c < 40) begin
                    @(posedge clk);
                    hold_c = hold_c + 1;
                end
                if (!tx_ack) begin
                    $display("FAIL T14: tx not accepted within 40 clocks");
                    fails = fails + 1;
                end else hold_ok = 1;
                @(negedge clk);
                tx_valid = 1'b0;
                tx_last  = 1'b0;
            end
        join
        wait_tx_done(4000);
        if (hold_c < 7) begin
            $display("FAIL T14: TX accepted too early after rx_end (c=%0d)",
                     hold_c);
            fails = fails + 1;
        end
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T14 ACK TX: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        $display("T14: wait after rx_end = %0d clocks, ACK tx ok", hold_c);

        // ============================================================ T15
        $display("=== T15 device starts response 5 clocks after tx_oe release ===");
        mon_reset;
        rx_reset;
        pay = 128'd0;
        pay[7:0] = 8'h33;
        c16 = crc16fn(pay, 8'd1);
        tt_bytes[0] = 8'h40 | 8'h03;      // DATA0
        tt_bytes[1] = 8'h33;
        tt_bytes[2] = c16[7:0];
        tt_bytes[3] = c16[15:8];
        tt_n = 4;
        d0 = tx_done_cnt;
        fork
            tx_send_pkt;
            begin
                @(negedge tx_oe);
                repeat (5) @(posedge clk);
                u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0,
                                  1'b0, 1'b0);
            end
        join
        c = 0;
        while (tx_done_cnt < d0 + 1 && c < 1000) begin
            @(posedge clk); c = c + 1;
        end
        if (tx_done_cnt < d0 + 1) begin
            $display("FAIL T15: TX packet did not complete");
            fails = fails + 1;
        end
        repeat (4) @(posedge clk);
        if (!rx_end_seen || rx_end_err !== 1'b0 ||
            rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T15 early ACK: end=%b n=%0d byte=%02x err=%b",
                     rx_end_seen, rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        if (mon_pkt_cnt < 1) begin
            $display("FAIL T15: TX packet not captured");
            fails = fails + 1;
        end else begin
            decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0) begin
                $display("FAIL T15: TX decode errors=%0d", dec_errs);
                fails = fails + 1;
            end
        end
        $display("T15 early ACK: n=%0d byte=%02x err=%b",
                 rx_n, rx_cap[0], rx_end_err);
        repeat (20) @(posedge clk);

        // ============================================================ T16
        $display("=== T16 TX waits for bus idle after SE1 -> R_DEAD ===");
        mon_reset;
        rx_reset;
        pay = 128'd0;
        pay[7:0] = 8'h12;
        hold_c = 0;
        fork
            u_phy.send_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                                  8'd10, 2'd0, 1'b0, 1'b0, 1'b1);
            begin
                wait (rx_end_seen === 1'b1); // SE1 abort
                @(negedge clk);
                tx_valid = 1'b1;
                tx_data  = 8'h42;            // ACK TXCMD
                tx_last  = 1'b1;
                while (!tx_ack && hold_c < 500) begin
                    @(posedge clk);
                    hold_c = hold_c + 1;
                end
                if (!tx_ack) begin
                    $display("FAIL T16: TX not accepted");
                    fails = fails + 1;
                end
                if (u_dut.rx_st !== 3'd0 || !u_dut.r_j) begin
                    $display("FAIL T16: TX started while bus not idle (rx_st=%0d r_j=%b)",
                             u_dut.rx_st, u_dut.r_j);
                    fails = fails + 1;
                end
                @(negedge clk);
                tx_valid = 1'b0;
                tx_last  = 1'b0;
            end
        join
        wait_tx_done(4000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T16 ACK TX: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        $display("T16: TX accepted after %0d clocks, ACK ok", hold_c);
        repeat (20) @(posedge clk);

        // ============================================================ T17
        $display("=== T17 TX waits for J after long SE0 timeout ===");
        mon_reset;
        rx_reset;
        hold_c = 0;
        fork
            u_phy.send_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0,
                                  1'b0, 1'b0, 8'd100, 2'd0, 1'b0, 1'b0, 1'b0);
            begin
                wait (rx_end_seen === 1'b1); // R_EOPW timeout during SE0
                @(negedge clk);
                tx_valid = 1'b1;
                tx_data  = 8'h42;            // ACK TXCMD
                tx_last  = 1'b1;
                while (!tx_ack && hold_c < 600) begin
                    @(posedge clk);
                    hold_c = hold_c + 1;
                    if (tx_oe) begin
                        $display("FAIL T17: tx_oe high while waiting for J");
                        fails = fails + 1;
                    end
                end
                if (!tx_ack) begin
                    $display("FAIL T17: TX not accepted");
                    fails = fails + 1;
                end
                if (u_dut.rx_st !== 3'd0 || !u_dut.r_j) begin
                    $display("FAIL T17: TX started while DUT not idle J (rx_st=%0d r_j=%b)",
                             u_dut.rx_st, u_dut.r_j);
                    fails = fails + 1;
                end
                @(negedge clk);
                tx_valid = 1'b0;
                tx_last  = 1'b0;
            end
        join
        wait_tx_done(4000);
        decode_tx(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T17 ACK TX: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        $display("T17: TX accepted after %0d clocks, ACK ok", hold_c);

        // ============================================================ T18
        $display("=== T18 delayed echo (2-clock tail) must not start RX ===");
        echo_en = 1'b1;
        rx_reset;
        mon_reset;
        tt_bytes[0] = 8'h42;              // ACK single byte
        tt_n = 1;
        tx_send_pkt;
        wait_tx_done(4000);
        repeat (60) @(posedge clk);
        if (rx_n != 0 || rx_end_seen) begin
            $display("FAIL T18: RX started on delayed echo: n=%0d end=%b err=%b",
                     rx_n, rx_end_seen, rx_end_err);
            fails = fails + 1;
        end
        $display("T18 delayed echo: n=%0d end=%b err=%b",
                 rx_n, rx_end_seen, rx_end_err);
        echo_en = 1'b0;
        repeat (20) @(posedge clk);

        // ============================================================ T21
        $display("=== T21 RX EOP SE0 ending in a short 2-clock K then J ===");
        rx_reset;
        u_phy.send_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                              8'd10, 2'd2, 1'b0, 1'b1, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b1 || rx_n != 1) begin
            $display("FAIL T21: short K terminator accepted: n=%0d err=%b",
                     rx_n, rx_end_err);
            fails = fails + 1;
        end
        $display("T21 short K terminator: n=%0d err=%b", rx_n, rx_end_err);
        repeat (20) @(posedge clk);

        // ============================================================ T22
        $display("=== T22 idle J -> SE0 (no K) must not start RX ===");
        rx_reset;
        u_phy.se0_pulse(16'd20);
        if (rx_end_seen !== 1'b0 || rx_n != 0) begin
            $display("FAIL T22: idle SE0 started RX: end=%b n=%0d",
                     rx_end_seen, rx_n);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T22 recovery: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        $display("T22 idle SE0 ok, next ACK err=%b", rx_end_err);

        // ============================================================ T23
        $display("=== T23 idle 2-clock J->SE0->J pulse must not start RX ===");
        rx_reset;
        u_phy.se0_pulse(16'd2);
        if (rx_end_seen !== 1'b0 || rx_n != 0) begin
            $display("FAIL T23: short idle SE0 started RX: end=%b n=%0d",
                     rx_end_seen, rx_n);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T23 recovery: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        $display("T23 short idle SE0 ok, next ACK err=%b", rx_end_err);

        // ============================================================ T24
        $display("=== T24 idle 2-clock J->SE0->J pulse, rx_rcv lagging 1 clock ===");
        rx_reset;
        rcv_lag_en = 1'b1;
        u_phy.se0_pulse(16'd2);
        if (rx_end_seen !== 1'b0 || rx_n != 0) begin
            $display("FAIL T24: idle SE0 with rcv lag started RX: end=%b n=%0d",
                     rx_end_seen, rx_n);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(2000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T24 lag ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        rcv_lag_en = 1'b0;
        $display("T24 rcv lag: idle SE0 silent, ACK err=%b", rx_end_err);

        // ============================================================ T19
        $display("=== T19 RX with 1-clock SE1 transients on every edge ===");
        rx_reset;
        glitch_se1 = 1'b1;
        glitch_en  = 1'b1;
        repeat (14) @(posedge clk);
        u_phy.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        glitch_en = 1'b0;
        if (rx_end_err !== 1'b0 || rx_n != 1 ||
            rx_cap[0] !== 8'hD2) begin
            $display("FAIL T19: SE1 transients corrupted ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T19 SE1 transients: n=%0d byte=%02x err=%b",
                 rx_n, rx_cap[0], rx_end_err);
        repeat (20) @(posedge clk);

        // ============================================================ T20
        $display("=== T20 RX with 1-clock SE0 transients on every edge ===");
        rx_reset;
        pay = 128'd0;
        pay[7:0]  = 8'h5A;
        pay[15:8] = 8'hC3;
        c16 = crc16fn(pay, 8'd2);
        glitch_se1 = 1'b0;
        glitch_en  = 1'b1;
        repeat (14) @(posedge clk);
        u_phy.send_packet(4'h3, 2'd0, pay, 8'd2, 11'd0, 1'b0, 1'b0);
        wait_rx_end(6000);
        glitch_en = 1'b0;
        if (rx_end_err !== 1'b0 || rx_n != 5 ||
            rx_cap[0] !== 8'hC3 || rx_cap[1] !== 8'h5A ||
            rx_cap[2] !== 8'hC3 || rx_cap[3] !== c16[7:0] ||
            rx_cap[4] !== c16[15:8]) begin
            $display("FAIL T20: SE0 transients corrupted DATA: n=%0d err=%b bytes=%02x %02x %02x %02x %02x",
                     rx_n, rx_end_err, rx_cap[0], rx_cap[1], rx_cap[2],
                     rx_cap[3], rx_cap[4]);
            fails = fails + 1;
        end
        $display("T20 SE0 transients: n=%0d bytes=%02x %02x %02x %02x %02x err=%b",
                 rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_cap[3], rx_cap[4],
                 rx_end_err);

        if (fails == 0) $display("TEST PASS");
        else            $display("TEST FAIL (%0d)", fails);
        $finish;
    end

endmodule

`default_nettype wire
