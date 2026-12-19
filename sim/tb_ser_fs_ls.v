`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_ser_fs_ls.v -- self-checking testbench for Low-Speed + PRE support in
//                   ser_fs_link / usb_sie.
//
//   T1  TX LS IN token: PRE (FS SYNC + PID 0x3C), J=20, no EOP after PRE,
//       LS SYNC/PID/field/CRC5 at 40 clk/bit, LS EOP 80+40, tx_done
//   T2  TX LS DATA0 8x 0xFF (bit stuffing at 40 clk/bit) + CRC16
//   T3  speed switching FS->LS->FS on one link, inter-packet gaps 10/80
//   T4  RX LS DATA0 8 bytes + CRC16 (no PRE) -> bytes, rx_end, rx_err=0
//   T5  RX LS bad CRC / bad stuff / EOP->K / SE1 -> rx_err=1;
//       LS ACK/NAK/STALL ok
//   T6  RX LS EOP short (40) and nominal (80); short SE0(<32) no false EOP;
//       SE0 stuck timeout ~512; no-edge watchdog ~352; recovery
//   T7  RX LS -> own TX hold >=80; TX LS -> next TX gap >=80 (SE0->J >=120)
//   T8  RX blanking / loopback gating for LS
//   T9  usb_sie + ser_fs_link + model: LS IN/SETUP (exactly one PRE per
//       packet), delayed LS DATA (~3000 clocks) accepted with new timeout,
//       result=0, then FS IN transaction without PRE
//============================================================================

module tb_ser_fs_ls;

    reg clk = 1'b0;
    always #8.333 clk = ~clk;              // 60 MHz

    integer fails = 0;

    // ------------------------------------------------------------ direct DUT
    reg         rst = 1'b1;
    reg         ls_dut = 1'b0;
    wire        tx_oe, tx_dp, tx_dm;
    reg         tx_valid = 1'b0;
    reg  [7:0]  tx_data  = 8'h00;
    reg         tx_last  = 1'b0;
    wire        tx_ack, tx_done, tx_abort;
    wire [7:0]  rx_data;
    wire        rx_valid, rx_end, rx_err;
    wire [2:0]  st_dbg;

    wire        phy_oe, phy_dp, phy_dm;
    reg         loop_en = 1'b0;

    wire bus_dp = tx_oe ? tx_dp : (phy_oe ? phy_dp : 1'b1);
    wire bus_dm = tx_oe ? tx_dm : (phy_oe ? phy_dm : 1'b0);
    wire rx_dp = loop_en ? bus_dp : (phy_oe ? phy_dp : 1'b1);
    wire rx_dm = loop_en ? bus_dm : (phy_oe ? phy_dm : 1'b0);

    ser_fs_link u_dut (
        .clk      (clk),
        .rst      (rst),
        .ls       (ls_dut),
        .rx_dp    (rx_dp),
        .rx_dm    (rx_dm),
        .rx_rcv   (rx_dp & ~rx_dm),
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

    // ------------------------------------------------------------ SIE DUT
    reg         sie_hold = 1'b1;
    wire        sie_rst = rst | sie_hold;
    reg         sie_start = 1'b0;
    reg  [1:0]  sie_kind = 2'd0;
    reg  [6:0]  sie_dev_addr = 7'd0;
    reg  [3:0]  sie_ep = 4'd0;
    reg         sie_data1 = 1'b0;
    reg  [10:0] sie_frame = 11'd0;
    reg         sie_ls = 1'b0;
    reg  [63:0] sie_out_buf = 64'd0;
    reg  [3:0]  sie_out_len = 4'd0;
    wire        sie_busy, sie_done;
    wire [1:0]  sie_result;
    wire [7:0]  sie_rx_pid;
    wire [3:0]  sie_rx_len;
    wire [63:0] sie_in_buf;
    wire        sie_tx_valid, sie_tx_last, sie_tx_ack, sie_tx_done, sie_tx_abort;
    wire [7:0]  sie_tx_data;
    wire [7:0]  sie_rx_data;
    wire        sie_rx_valid, sie_rx_end, sie_rx_err;
    wire [2:0]  sie_st;
    reg         sie_done_seen = 1'b0;
    always @(posedge clk) if (sie_done) sie_done_seen <= 1'b1;

    wire        lk_oe, lk_dp, lk_dm;
    wire        phy_s_oe, phy_s_dp, phy_s_dm;
    wire s_bus_dp = lk_oe ? lk_dp : (phy_s_oe ? phy_s_dp : 1'b1);
    wire s_bus_dm = lk_oe ? lk_dm : (phy_s_oe ? phy_s_dm : 1'b0);

    ser_fs_link u_link (
        .clk      (clk),
        .rst      (sie_rst),
        .ls       (sie_ls),
        .rx_dp    (s_bus_dp),
        .rx_dm    (s_bus_dm),
        .rx_rcv   (s_bus_dp & ~s_bus_dm),
        .tx_oe    (lk_oe),
        .tx_dp    (lk_dp),
        .tx_dm    (lk_dm),
        .tx_valid (sie_tx_valid),
        .tx_data  (sie_tx_data),
        .tx_last  (sie_tx_last),
        .tx_ack   (sie_tx_ack),
        .tx_done  (sie_tx_done),
        .tx_abort (sie_tx_abort),
        .rx_data  (sie_rx_data),
        .rx_valid (sie_rx_valid),
        .rx_end   (sie_rx_end),
        .rx_err   (sie_rx_err),
        .st_dbg   ()
    );

    usb_sie u_sie (
        .clk        (clk),
        .rst        (sie_rst),
        .start      (sie_start),
        .kind       (sie_kind),
        .dev_addr   (sie_dev_addr),
        .ep         (sie_ep),
        .data1      (sie_data1),
        .frame      (sie_frame),
        .ls         (sie_ls),
        .out_buf    (sie_out_buf),
        .out_len    (sie_out_len),
        .busy       (sie_busy),
        .done       (sie_done),
        .result     (sie_result),
        .rx_pid     (sie_rx_pid),
        .rx_len     (sie_rx_len),
        .in_buf     (sie_in_buf),
        .tx_data    (sie_tx_data),
        .tx_valid   (sie_tx_valid),
        .tx_last    (sie_tx_last),
        .tx_ack     (sie_tx_ack),
        .tx_done    (sie_tx_done),
        .tx_abort   (sie_tx_abort),
        .rx_data    (sie_rx_data),
        .rx_valid   (sie_rx_valid),
        .rx_end     (sie_rx_end),
        .rx_err     (sie_rx_err),
        .st_dbg     (sie_st)
    );

    ser_fs_phy_model u_phy_s (
        .clk (clk),
        .oe  (phy_s_oe),
        .dp  (phy_s_dp),
        .dm  (phy_s_dm)
    );

    // ------------------------------------------------------------ CRC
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

    // ------------------------------------------------------------ TX monitor
    reg         mon_sel_sie = 1'b0;
    wire        mon_oe = mon_sel_sie ? lk_oe : tx_oe;
    wire        mon_dp = mon_sel_sie ? lk_dp : tx_dp;
    wire        mon_dm = mon_sel_sie ? lk_dm : tx_dm;
    wire [1:0]  mon_line = mon_dp ? (mon_dm ? 2'd3 : 2'd1)
                                  : (mon_dm ? 2'd2 : 2'd0);

    reg  [1:0]  mon_l [0:16383];
    integer     mon_n = 0;
    reg         mon_rec = 1'b0;
    reg         mon_clear = 1'b0;
    integer     mon_pkt_cnt = 0;
    integer     mon_start [0:15];
    integer     mon_end   [0:15];
    integer     mon_tstart[0:15];
    integer     mon_tend  [0:15];
    integer     cyc = 0;
    integer     tx_done_cnt = 0;
    integer     tx_abort_cnt = 0;
    integer     tx_done_cyc = 0;
    integer     tx_done_while_oe = 0;
    integer     sie_done_while_oe = 0;
    integer     dead_exit_cyc = 0;
    integer     tx_acc_cyc = 0;
    reg  [2:0]  u_rx_st_prev = 3'd0;

    always @(posedge clk) cyc <= cyc + 1;

    always @(posedge clk) begin
        if (mon_clear) begin
            mon_n       <= 0;
            mon_rec     <= 1'b0;
            mon_pkt_cnt <= 0;
        end else if (mon_oe) begin
            if (!mon_rec) begin
                mon_start[mon_pkt_cnt]  <= mon_n;
                mon_tstart[mon_pkt_cnt] <= cyc;
                mon_rec <= 1'b1;
            end
            if (mon_n < 16384) mon_l[mon_n] <= mon_line;
            mon_n <= mon_n + 1;
        end else if (mon_rec) begin
            mon_rec <= 1'b0;
            mon_end[mon_pkt_cnt]   <= mon_n;
            mon_tend[mon_pkt_cnt]  <= cyc;
            mon_pkt_cnt <= mon_pkt_cnt + 1;
        end
        if (tx_done) begin
            tx_done_cnt  <= tx_done_cnt + 1;
            tx_done_cyc  <= cyc;
            if (tx_oe) tx_done_while_oe <= tx_done_while_oe + 1;
        end
        if (tx_abort) tx_abort_cnt <= tx_abort_cnt + 1;
        if (sie_tx_done && lk_oe) sie_done_while_oe <= sie_done_while_oe + 1;
    end

    // direct DUT bad-packet rx_hold monitor: R_DEADJ -> R_IDLE and TX accept
    always @(posedge clk) begin
        if (u_dut.rx_st === 3'd0 && u_rx_st_prev === 3'd5)
            dead_exit_cyc <= cyc;
        u_rx_st_prev <= u_dut.rx_st;
        if (tx_valid && tx_ack) tx_acc_cyc <= cyc;
    end

    // ------------------------------------------------------------ TX decoder common
    integer   dec_errs;
    integer   dec_nbits;
    reg       dec_bits [0:4095];
    integer   dec_stuff;
    integer   dec_nbytes;
    integer   dec_first_k;
    integer   dec_eop_start;
    reg [7:0] dec_bytes [0:127];
    integer   dec_pre_j;
    integer   dec_pre_end;
    integer   dec_ls_k;
    reg       pre_bits [0:15];

    // FS decoder (copy of tb_ser_fs_link's independent decoder)
    task decode_tx_fs;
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
            s = -1;
            for (i = 0; i < len; i = i + 1) begin
                if (s < 0) begin
                    if (mon_l[base + i] == 2'd2) s = i;
                    else if (mon_l[base + i] != 2'd1) begin
                        $display("  decode_fs: line %0d before SYNC at %0d",
                                 mon_l[base + i], i);
                        dec_errs = dec_errs + 1;
                    end
                end
            end
            if (s < 0) begin
                $display("  decode_fs: no SYNC K found (len=%0d)", len);
                dec_errs = dec_errs + 1;
            end else begin
                dec_first_k = s;
                p = s;
                prevc = 1;
                k = 1;
                while (k && (p + 4 < len)) begin
                    cellv = mon_l[base + p];
                    for (i = 1; i < 5; i = i + 1)
                        if (mon_l[base + p + i] != cellv) begin
                            $display("  decode_fs: bit cell not constant at %0d",
                                     p + i);
                            dec_errs = dec_errs + 1;
                        end
                    if (cellv == 2'd0) begin
                        k = 0;
                        dec_eop_start = p;
                    end else if (cellv == 2'd3) begin
                        $display("  decode_fs: SE1 at %0d", p);
                        dec_errs = dec_errs + 1;
                        dec_eop_start = p;
                        k = 0;
                    end else begin
                        raw = (cellv == prevc) ? 1'b1 : 1'b0;
                        if (dec_nbits < 4096) dec_bits[dec_nbits] = raw;
                        dec_nbits = dec_nbits + 1;
                        prevc = cellv;
                        p = p + 5;
                    end
                end
                if (p + 15 != len) begin
                    $display("  decode_fs: EOP window eop=%0d len=%0d", p, len);
                    dec_errs = dec_errs + 1;
                end
                for (i = 0; i < 10 && (p + i) < len; i = i + 1)
                    if (mon_l[base + p + i] != 2'd0) begin
                        $display("  decode_fs: SE0 expected at %0d got %0d",
                                 p + i, mon_l[base + p + i]);
                        dec_errs = dec_errs + 1;
                    end
                for (i = 10; i < 15 && (p + i) < len; i = i + 1)
                    if (mon_l[base + p + i] != 2'd1) begin
                        $display("  decode_fs: J expected at %0d got %0d",
                                 p + i, mon_l[base + p + i]);
                        dec_errs = dec_errs + 1;
                    end
                if (dec_nbits < 8) begin
                    $display("  decode_fs: too few raw bits (%0d)", dec_nbits);
                    dec_errs = dec_errs + 1;
                end else begin
                    for (i = 0; i < 8; i = i + 1)
                        if (dec_bits[i] !== ((i == 7) ? 1'b1 : 1'b0)) begin
                            $display("  decode_fs: SYNC bit %0d=%b", i, dec_bits[i]);
                            dec_errs = dec_errs + 1;
                        end
                    ones = 0; bitpos = 0; sh = 8'h00;
                    stuffcnt = 0; nbytes = 0;
                    for (i = 8; i < dec_nbits; i = i + 1) begin
                        raw = dec_bits[i];
                        if (ones == 6) begin
                            if (raw != 1'b0) begin
                                $display("  decode_fs: bit-stuff violation at %0d", i);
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
                        $display("  decode_fs: partial byte (%0d bits)", bitpos);
                        dec_errs = dec_errs + 1;
                    end
                    if (ones == 6) begin
                        $display("  decode_fs: six ones before EOP, no stuff bit");
                        dec_errs = dec_errs + 1;
                    end
                    dec_stuff  = stuffcnt;
                    dec_nbytes = nbytes;
                end
            end
        end
    endtask

    // LS decoder: expects PRE (FS SYNC + PID 0x3C), 20-clock J, then LS
    // SYNC/PID/bytes at 40 clocks/bit and LS EOP 80 SE0 + 40 J.
    task decode_tx_ls;
        input integer base;
        input integer len;
        integer i, p, s, cellv, prevc, nb, eop_found;
        integer ones, bitpos, stuffcnt, nbytes;
        reg raw;
        reg [7:0] sh, pre_pid;
        begin
            dec_errs = 0;
            dec_nbits = 0;
            dec_stuff = 0;
            dec_nbytes = 0;
            dec_first_k = -1;
            dec_eop_start = -1;
            dec_pre_j = -1;
            dec_pre_end = -1;
            dec_ls_k = -1;
            s = -1;
            for (i = 0; i < len; i = i + 1) begin
                if (s < 0) begin
                    if (mon_l[base + i] == 2'd2) s = i;
                    else if (mon_l[base + i] != 2'd1) begin
                        $display("  decode_ls: line %0d before PRE SYNC at %0d",
                                 mon_l[base + i], i);
                        dec_errs = dec_errs + 1;
                    end
                end
            end
            if (s < 0) begin
                $display("  decode_ls: no PRE SYNC K found (len=%0d)", len);
                dec_errs = dec_errs + 1;
            end else begin
                dec_first_k = s;
                // ---- PRE: 16 FS bits (SYNC 0x80 + PID 0x3C), 5 clocks/bit
                p = s; prevc = 1; nb = 0;
                while (nb < 16 && p + 4 < len) begin
                    cellv = mon_l[base + p];
                    for (i = 1; i < 5; i = i + 1)
                        if (mon_l[base + p + i] != cellv) begin
                            $display("  decode_ls: PRE cell not constant at %0d",
                                     p + i);
                            dec_errs = dec_errs + 1;
                        end
                    if (cellv == 2'd0 || cellv == 2'd3) begin
                        $display("  decode_ls: PRE has EOP/SE1 at %0d (EOP after PRE?)",
                                 p);
                        dec_errs = dec_errs + 1;
                    end
                    raw = (cellv == prevc) ? 1'b1 : 1'b0;
                    pre_bits[nb] = raw;
                    prevc = cellv;
                    p = p + 5;
                    nb = nb + 1;
                end
                if (nb != 16) begin
                    $display("  decode_ls: PRE truncated (%0d bits)", nb);
                    dec_errs = dec_errs + 1;
                end else begin
                    for (i = 0; i < 8; i = i + 1)
                        if (pre_bits[i] !== ((i == 7) ? 1'b1 : 1'b0)) begin
                            $display("  decode_ls: PRE SYNC bit %0d=%b",
                                     i, pre_bits[i]);
                            dec_errs = dec_errs + 1;
                        end
                    pre_pid = 8'h00;
                    for (i = 0; i < 8; i = i + 1) pre_pid[i] = pre_bits[8 + i];
                    if (pre_pid !== 8'h3C) begin
                        $display("  decode_ls: PRE PID %02x want 3C", pre_pid);
                        dec_errs = dec_errs + 1;
                    end
                end
                dec_pre_end = p;
                // ---- J after PRE until LS SYNC K
                while (p < len && mon_l[base + p] == 2'd1) p = p + 1;
                dec_pre_j = p - dec_pre_end;
                if (p >= len || mon_l[base + p] != 2'd2) begin
                    $display("  decode_ls: after PRE want J then K, got %0d at %0d",
                             (p < len) ? mon_l[base + p] : 2'd0, p);
                    dec_errs = dec_errs + 1;
                end
                dec_ls_k = p;
                // ---- LS stream: 40 clocks per bit
                prevc = 1;
                dec_nbits = 0;
                eop_found = 0;
                while (p + 39 < len && !eop_found) begin
                    cellv = mon_l[base + p];
                    if (cellv == 2'd0) begin
                        dec_eop_start = p;
                        eop_found = 1;
                    end else if (cellv == 2'd3) begin
                        $display("  decode_ls: SE1 at %0d", p);
                        dec_errs = dec_errs + 1;
                        dec_eop_start = p;
                        eop_found = 1;
                    end else begin
                        for (i = 0; i < 40; i = i + 1)
                            if (mon_l[base + p + i] != cellv) begin
                                $display("  decode_ls: LS cell (40 clk) not constant at %0d",
                                         p + i);
                                dec_errs = dec_errs + 1;
                            end
                        raw = (cellv == prevc) ? 1'b1 : 1'b0;
                        if (dec_nbits < 4096) dec_bits[dec_nbits] = raw;
                        dec_nbits = dec_nbits + 1;
                        prevc = cellv;
                        p = p + 40;
                    end
                end
                if (!eop_found) begin
                    $display("  decode_ls: no LS EOP found (len=%0d p=%0d)", len, p);
                    dec_errs = dec_errs + 1;
                end else begin
                    // LS EOP: exactly 80 SE0 + 40 J
                    if (len - p != 120) begin
                        $display("  decode_ls: LS EOP window len=%0d p=%0d (eop=%0d want 120)",
                                 len, p, len - p);
                        dec_errs = dec_errs + 1;
                    end
                    for (i = 0; i < 80 && (p + i) < len; i = i + 1)
                        if (mon_l[base + p + i] != 2'd0) begin
                            $display("  decode_ls: LS SE0 expected at %0d got %0d",
                                     p + i, mon_l[base + p + i]);
                            dec_errs = dec_errs + 1;
                        end
                    for (i = 80; i < 120 && (p + i) < len; i = i + 1)
                        if (mon_l[base + p + i] != 2'd1) begin
                            $display("  decode_ls: LS J expected at %0d got %0d",
                                     p + i, mon_l[base + p + i]);
                            dec_errs = dec_errs + 1;
                        end
                end
                // ---- LS SYNC + destuff + bytes
                if (dec_nbits < 8) begin
                    $display("  decode_ls: too few LS raw bits (%0d)", dec_nbits);
                    dec_errs = dec_errs + 1;
                end else begin
                    for (i = 0; i < 8; i = i + 1)
                        if (dec_bits[i] !== ((i == 7) ? 1'b1 : 1'b0)) begin
                            $display("  decode_ls: LS SYNC bit %0d=%b",
                                     i, dec_bits[i]);
                            dec_errs = dec_errs + 1;
                        end
                    ones = 0; bitpos = 0; sh = 8'h00;
                    stuffcnt = 0; nbytes = 0;
                    for (i = 8; i < dec_nbits; i = i + 1) begin
                        raw = dec_bits[i];
                        if (ones == 6) begin
                            if (raw != 1'b0) begin
                                $display("  decode_ls: LS bit-stuff violation at %0d", i);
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
                        $display("  decode_ls: partial byte (%0d bits)", bitpos);
                        dec_errs = dec_errs + 1;
                    end
                    if (ones == 6) begin
                        $display("  decode_ls: six ones before EOP, no stuff bit");
                        dec_errs = dec_errs + 1;
                    end
                    dec_stuff  = stuffcnt;
                    dec_nbytes = nbytes;
                end
            end
        end
    endtask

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
    integer    rx_end_cyc = 0;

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
                rx_end_cyc  <= cyc;
            end
        end
    end

    // TX source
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

    task wait_mon_pkts;
        input integer n;
        input integer maxc;
        integer c;
        begin
            c = 0;
            while (c < maxc && mon_pkt_cnt < n) begin
                @(posedge clk); c = c + 1;
            end
            if (mon_pkt_cnt < n) begin
                $display("FAIL: monitor captured %0d packets, want %0d",
                         mon_pkt_cnt, n);
                fails = fails + 1;
            end
        end
    endtask

    task sie_issue;
        input [1:0]  kind;
        input [6:0]  addr;
        input [3:0]  ep;
        input        d1;
        input [63:0] din;
        input [3:0]  len;
        begin
            @(negedge clk);
            sie_kind     = kind;
            sie_dev_addr = addr;
            sie_ep       = ep;
            sie_data1    = d1;
            sie_out_buf  = din;
            sie_out_len  = len;
            sie_start    = 1'b1;
            @(negedge clk);
            sie_start    = 1'b0;
        end
    endtask

    task wait_sie_state;
        input [2:0] st_want;
        input integer maxc;
        integer c;
        begin
            c = 0;
            while (c < maxc && sie_st != st_want) begin
                @(posedge clk); c = c + 1;
            end
            if (sie_st != st_want) begin
                $display("FAIL: SIE state %0d timeout waiting %0d", sie_st, st_want);
                fails = fails + 1;
            end
        end
    endtask

    task wait_sie_done;
        input integer maxc;
        integer c;
        begin
            c = 0;
            while (c < maxc && !sie_done_seen) begin
                @(posedge clk); c = c + 1;
            end
            if (!sie_done_seen) begin
                $display("FAIL: SIE done timeout (%0d clocks, st=%0d busy=%b)",
                         maxc, sie_st, sie_busy);
                fails = fails + 1;
            end
        end
    endtask

    task sie_clear_done;
        begin
            @(negedge clk); sie_done_seen = 1'b0;
        end
    endtask

    // ------------------------------------------------------------ tests
    reg [10:0]  field;
    reg [4:0]   c5;
    reg [15:0]  c16;
    reg [127:0] pay;
    reg [63:0]  setup_buf;
    reg [63:0]  rep_buf;
    integer     i, c, d0, a0;
    integer     hold_c;
    integer     gap1, gap2, gap3, gap_se0j;
    integer     t_kstart, t_krel, t_rxend, t_se0start;
    integer     wd_gap, se0_gap, bad_gap;
    reg [15:0]  eopw;

    initial begin
        rst = 1'b1;
        ls_dut = 1'b0;
        sie_hold = 1'b1;
        repeat (10) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;
        repeat (10) @(posedge clk);

        // ============================================================ T1
        $display("=== T1 TX LS IN token (PRE + LS token) ===");
        ls_dut = 1'b1;
        mon_reset;
        field = {4'h3, 7'h12};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h09;       // TXCMD IN
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        tt_n = 3;
        tx_send_pkt;
        wait_tx_done(12000);
        if (tx_oe !== 1'b0) begin
            $display("FAIL T1: tx_oe still high after tx_done");
            fails = fails + 1;
        end
        wait_mon_pkts(1, 100);
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0) begin
            $display("FAIL T1: wire decode errors = %0d", dec_errs);
            fails = fails + 1;
        end
        if (dec_pre_j != 20) begin
            $display("FAIL T1: PRE->LS J length %0d, want 20", dec_pre_j);
            fails = fails + 1;
        end
        if (dec_nbytes != 3 || dec_bytes[0] !== 8'h69 ||
            dec_bytes[1] !== field[7:0] || dec_bytes[2] !== {c5, field[10:8]}) begin
            $display("FAIL T1: bytes n=%0d %02x %02x %02x", dec_nbytes,
                     dec_bytes[0], dec_bytes[1], dec_bytes[2]);
            fails = fails + 1;
        end
        // strict TX-done / EOP timing: tx_done must not overlap tx_oe and
        // must appear one clock after the exact last J sample (80+40 EOP)
        if (tx_done_while_oe != 0) begin
            $display("FAIL T1: tx_done asserted while tx_oe=1 (%0d)",
                     tx_done_while_oe);
            fails = fails + 1;
        end
        if (tx_done_cyc != (mon_tstart[0] + (mon_end[0] - mon_start[0]))) begin
            $display("FAIL T1: tx_done cycle %0d, exact EOP end cycle %0d",
                     tx_done_cyc,
                     mon_tstart[0] + (mon_end[0] - mon_start[0]));
            fails = fails + 1;
        end
        if ((mon_end[0] - mon_start[0]) != (dec_eop_start + 120)) begin
            $display("FAIL T1: burst len=%0d, EOP start=%0d (+120 want %0d)",
                     mon_end[0] - mon_start[0], dec_eop_start,
                     dec_eop_start + 120);
            fails = fails + 1;
        end
        if ({dec_bytes[2][2:0], dec_bytes[1]} !== field ||
            dec_bytes[2][7:3] !== crc5fn({dec_bytes[2][2:0], dec_bytes[1]})) begin
            $display("FAIL T1: token/CRC5 mismatch");
            fails = fails + 1;
        end
        $display("T1: PRE ok, J=%0d, LS nbytes=%0d raw=%0d bytes=%02x %02x %02x errs=%0d, tx_done/EOP timing ok",
                 dec_pre_j, dec_nbytes, dec_nbits, dec_bytes[0], dec_bytes[1],
                 dec_bytes[2], dec_errs);
        repeat (100) @(posedge clk);

        // ============================================================ T2
        $display("=== T2 TX LS DATA0 8x 0xFF (bit stuffing at 40 clk/bit) ===");
        mon_reset;
        pay = 128'd0;
        for (i = 0; i < 8; i = i + 1) pay[8*i +: 8] = 8'hFF;
        c16 = crc16fn(pay, 8'd8);
        tt_bytes[0] = 8'h40 | 8'h03;       // DATA0
        for (i = 0; i < 8; i = i + 1) tt_bytes[1 + i] = 8'hFF;
        tt_bytes[9]  = c16[7:0];
        tt_bytes[10] = c16[15:8];
        tt_n = 11;
        tx_send_pkt;
        wait_tx_done(20000);
        wait_mon_pkts(1, 100);
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 11) begin
            $display("FAIL T2: errs=%0d n=%0d", dec_errs, dec_nbytes);
            fails = fails + 1;
        end else if (dec_bytes[0] !== 8'hC3) begin
            $display("FAIL T2: PID %02x want C3", dec_bytes[0]);
            fails = fails + 1;
        end else begin
            for (i = 0; i < 8; i = i + 1)
                if (dec_bytes[1 + i] !== 8'hFF) begin
                    $display("FAIL T2: payload[%0d]=%02x", i, dec_bytes[1 + i]);
                    fails = fails + 1;
                end
            if (dec_bytes[9] !== c16[7:0] || dec_bytes[10] !== c16[15:8]) begin
                $display("FAIL T2: CRC %02x %02x want %02x %02x",
                         dec_bytes[9], dec_bytes[10], c16[7:0], c16[15:8]);
                fails = fails + 1;
            end
            if (dec_stuff == 0 || dec_stuff != calc_stuff(dec_nbytes)) begin
                $display("FAIL T2: stuff=%0d want %0d",
                         dec_stuff, calc_stuff(dec_nbytes));
                fails = fails + 1;
            end
        end
        $display("T2: nbytes=%0d raw=%0d stuff=%0d preJ=%0d errs=%0d",
                 dec_nbytes, dec_nbits, dec_stuff, dec_pre_j, dec_errs);
        repeat (100) @(posedge clk);

        // ============================================================ T3
        $display("=== T3 speed switch LS -> FS -> LS on one link ===");
        mon_reset;
        // packet 1: LS ACK
        ls_dut = 1'b1;
        tt_bytes[0] = 8'h42; tt_n = 1;
        tx_send_pkt;
        wait_tx_done(6000);
        // packet 2: FS ACK immediately
        ls_dut = 1'b0;
        @(negedge clk);
        tt_bytes[0] = 8'h4A; tt_n = 1;     // NAK
        tx_send_pkt;
        wait_tx_done(4000);
        // packet 3: LS NAK immediately
        ls_dut = 1'b1;
        @(negedge clk);
        tt_bytes[0] = 8'h4A; tt_n = 1;
        tx_send_pkt;
        wait_tx_done(6000);
        wait_mon_pkts(3, 100);
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T3 pkt1 LS: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        gap1 = (mon_tstart[1] + dec_first_k) - mon_tend[0];
        decode_tx_fs(mon_start[1], mon_end[1] - mon_start[1]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'h5A) begin
            $display("FAIL T3 pkt2 FS: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        gap2 = (mon_tstart[2] + dec_first_k) - mon_tend[1];
        decode_tx_ls(mon_start[2], mon_end[2] - mon_start[2]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'h5A) begin
            $display("FAIL T3 pkt3 LS: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        if (gap1 < 80) begin
            $display("FAIL T3: LS->FS gap %0d < 80", gap1);
            fails = fails + 1;
        end
        if (gap2 < 10) begin
            $display("FAIL T3: FS->LS gap %0d < 10", gap2);
            fails = fails + 1;
        end
        $display("T3: LS->FS gap=%0d (>=80), FS->LS gap=%0d (>=10), all 3 packets ok",
                 gap1, gap2);
        repeat (120) @(posedge clk);

        // ============================================================ T4
        $display("=== T4 RX LS DATA0 8 bytes + CRC16 ===");
        ls_dut = 1'b1;
        rx_reset;
        pay = 128'd0;
        pay[7:0]   = 8'h11; pay[15:8]  = 8'h22;
        pay[23:16] = 8'h33; pay[31:24] = 8'h44;
        pay[39:32] = 8'hFF; pay[47:40] = 8'h00;
        pay[55:48] = 8'hAA; pay[63:56] = 8'h55;
        c16 = crc16fn(pay, 8'd8);
        u_phy.send_ls_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b0, 1'b0);
        wait_rx_end(12000);
        if (rx_end_err !== 1'b0) begin
            $display("FAIL T4: rx_err=1 on good LS DATA0");
            fails = fails + 1;
        end
        if (rx_n != 11) begin
            $display("FAIL T4: received %0d bytes, want 11", rx_n);
            fails = fails + 1;
        end else begin
            if (rx_cap[0] !== 8'hC3) begin
                $display("FAIL T4: PID %02x want C3", rx_cap[0]);
                fails = fails + 1;
            end
            for (i = 0; i < 8; i = i + 1)
                if (rx_cap[1 + i] !== pay[8*i +: 8]) begin
                    $display("FAIL T4: payload[%0d]=%02x want %02x",
                             i, rx_cap[1 + i], pay[8*i +: 8]);
                    fails = fails + 1;
                end
            if (rx_cap[9] !== c16[7:0] || rx_cap[10] !== c16[15:8]) begin
                $display("FAIL T4: CRC %02x %02x want %02x %02x",
                         rx_cap[9], rx_cap[10], c16[7:0], c16[15:8]);
                fails = fails + 1;
            end
        end
        $display("T4: n=%0d end=%b err=%b", rx_n, rx_end_seen, rx_end_err);
        repeat (100) @(posedge clk);

        // ============================================================ T5
        $display("=== T5 RX LS errors and handshakes ===");
        // bad CRC16
        rx_reset;
        u_phy.send_ls_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b1, 1'b0);
        wait_rx_end(12000);
        if (rx_end_err !== 1'b1 || rx_n != 11) begin
            $display("FAIL T5 bad CRC: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        // bad bit-stuff (payload 0xFF)
        rx_reset;
        pay = 128'd0;
        pay[7:0] = 8'hFF; pay[15:8] = 8'hFF;
        u_phy.send_ls_packet(4'h3, 2'd0, pay, 8'd2, 11'd0, 1'b0, 1'b1);
        wait_rx_end(12000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T5 bad stuff: err=%b", rx_end_err);
            fails = fails + 1;
        end
        // EOP ending in K
        rx_reset;
        u_phy.send_ls_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                                 16'd80, 2'd0, 1'b0, 1'b1, 1'b0);
        wait_rx_end(8000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T5 EOP->K: err=%b", rx_end_err);
            fails = fails + 1;
        end
        // EOP SE0 -> SE1 instead of J (must be rejected in R_EOPW)
        rx_reset;
        u_phy.send_ls_packet_eop_se1(4'h2, 2'd2, 128'd0, 8'd0, 11'd0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T5 EOP->SE1: err=%b", rx_end_err);
            fails = fails + 1;
        end
        repeat (120) @(posedge clk);
        // SE1 injection
        rx_reset;
        pay = 128'd0; pay[7:0] = 8'h12;
        u_phy.send_ls_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                                 16'd80, 2'd0, 1'b0, 1'b0, 1'b1);
        // rx_end fires at SE1; wait for it and for model to finish
        wait_rx_end(4000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T5 SE1: err=%b", rx_end_err);
            fails = fails + 1;
        end
        repeat (4500) @(posedge clk);     // let R_DEAD swallow LS datum + EOP
        // recovery after SE1
        rx_reset;
        u_phy.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T5 SE1 recovery: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        // LS token CRC5 good / bad
        field = {4'h2, 7'h05};
        c5 = crc5fn(field);
        rx_reset;
        u_phy.send_ls_packet(4'h1, 2'd1, 128'd0, 8'd0, field, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 3 ||
            rx_cap[0] !== 8'hE1 || rx_cap[1] !== field[7:0] ||
            rx_cap[2] !== {c5, field[10:8]}) begin
            $display("FAIL T5 LS token good: n=%0d %02x %02x %02x err=%b",
                     rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_end_err);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_ls_packet(4'h1, 2'd1, 128'd0, 8'd0, field, 1'b1, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T5 LS token bad CRC5: err=%b", rx_end_err);
            fails = fails + 1;
        end
        // ACK / NAK / STALL ok
        rx_reset;
        u_phy.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T5 LS ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_ls_packet(4'hA, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'h5A) begin
            $display("FAIL T5 LS NAK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        rx_reset;
        u_phy.send_ls_packet(4'hE, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'h1E) begin
            $display("FAIL T5 LS STALL: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T5: bad CRC/stuff/EOP->K/SE1 rejected, ACK/NAK/STALL ok");
        repeat (120) @(posedge clk);

        // ============================================================ T6
        $display("=== T6 RX LS EOP widths, SE0 timeout, no-edge watchdog ===");
        // short EOP 40 clocks and nominal 80
        for (i = 0; i < 2; i = i + 1) begin
            if (i == 0) eopw = 8'd40; else eopw = 8'd80;
            rx_reset;
            u_phy.send_ls_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                                     eopw, 2'd0, 1'b0, 1'b0, 1'b0);
            wait_rx_end(4000);
            if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
                $display("FAIL T6 LS EOP=%0d: n=%0d byte=%02x err=%b",
                         eopw, rx_n, rx_cap[0], rx_end_err);
                fails = fails + 1;
            end
        end
        // too-short SE0 (24 clocks < LS threshold 32): no false EOP
        rx_reset;
        u_phy.send_ls_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                                 16'd24, 2'd0, 1'b0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6 LS EOP=24 accepted as good (err=%b)", rx_end_err);
            fails = fails + 1;
        end
        // idle SE0 glitch must not start anything
        rx_reset;
        u_phy.se0_pulse(16'd20);
        repeat (100) @(posedge clk);
        if (rx_end_seen || rx_n != 0) begin
            $display("FAIL T6 idle SE0 glitch triggered RX (n=%0d end=%b)",
                     rx_n, rx_end_seen);
            fails = fails + 1;
        end
        // no-edge watchdog ~352 clocks after K->J transition
        rx_reset;
        fork
            u_phy.k_pulse(8'd100);
            begin
                wait (phy_oe === 1'b1);
                t_kstart = cyc;
                wait (phy_oe === 1'b0);
                t_krel = cyc;
            end
            begin
                wait (rx_end_seen === 1'b1);
                t_rxend = cyc;
            end
        join
        wd_gap = t_rxend - t_krel;
        if (rx_end_err !== 1'b1 || rx_n != 0) begin
            $display("FAIL T6 watchdog: n=%0d err=%b", rx_n, rx_end_err);
            fails = fails + 1;
        end
        if (wd_gap < 340 || wd_gap > 370) begin
            $display("FAIL T6 watchdog gap %0d clocks, want ~352", wd_gap);
            fails = fails + 1;
        end
        repeat (100) @(posedge clk);
        // recovery after watchdog
        rx_reset;
        u_phy.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T6 watchdog recovery: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        // SE0 stuck timeout ~512 clocks
        rx_reset;
        t_se0start = -1;
        fork
            u_phy.send_ls_packet_ext(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0,
                                     16'd700, 2'd0, 1'b0, 1'b0, 1'b0);
            begin
                wait (rx_dp === 1'b0 && rx_dm === 1'b0);
                t_se0start = cyc;
            end
            begin
                wait (rx_end_seen === 1'b1);
                t_rxend = cyc;
            end
        join
        se0_gap = t_rxend - t_se0start;
        if (rx_end_err !== 1'b1) begin
            $display("FAIL T6 SE0 timeout err=%b", rx_end_err);
            fails = fails + 1;
        end
        if (se0_gap < 500 || se0_gap > 580) begin
            $display("FAIL T6 SE0 timeout gap %0d clocks, want ~512+32", se0_gap);
            fails = fails + 1;
        end
        $display("T6: EOP 40/80 ok, 24 rejected, watchdog gap=%0d (~352), SE0 stuck gap=%0d (~512+32)",
                 wd_gap, se0_gap);
        repeat (120) @(posedge clk);

        // ============================================================ T7
        $display("=== T7 LS RX holdoff and TX->TX gap ===");
        // RX LS -> own TX hold >= 80 clocks (measure rx_end to tx_oe rise)
        rx_reset;
        mon_reset;
        hold_c = 0;
        fork
            u_phy.send_ls_packet(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0);
            begin
                wait (rx_end_seen === 1'b1);
                @(negedge clk);
                tx_valid = 1'b1;
                tx_data  = 8'h42;          // ACK TXCMD
                tx_last  = 1'b1;
                while (!tx_ack && hold_c < 400) begin
                    @(posedge clk);
                    hold_c = hold_c + 1;
                end
                if (!tx_ack) begin
                    $display("FAIL T7: tx not accepted within 400 clocks");
                    fails = fails + 1;
                end
                @(negedge clk);
                tx_valid = 1'b0;
                tx_last  = 1'b0;
            end
        join
        wait_tx_done(8000);
        if (hold_c < 75) begin
            $display("FAIL T7: TX accepted too early after LS rx_end (c=%0d)", hold_c);
            fails = fails + 1;
        end
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T7 LS ACK TX: errs=%0d n=%0d pid=%02x",
                     dec_errs, dec_nbytes, dec_bytes[0]);
            fails = fails + 1;
        end
        $display("T7a: wait after LS rx_end = %0d clocks (hold=80), ACK TX ok",
                 hold_c);
        repeat (120) @(posedge clk);

        // TX LS -> next TX gap >= 80 (from EOP release) / >=120 (SE0->J to K)
        mon_reset;
        ls_dut = 1'b1;
        tt_bytes[0] = 8'h42; tt_n = 1;
        tx_send_pkt;
        @(posedge clk);
        while (!tx_done) @(posedge clk);
        tt_bytes[0] = 8'h4A; tt_n = 1;    // next LS NAK immediately
        tx_send_pkt;
        wait_tx_done(8000);
        wait_mon_pkts(2, 100);
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0 || dec_bytes[0] !== 8'hD2) begin
            $display("FAIL T7 pkt1: errs=%0d pid=%02x", dec_errs, dec_bytes[0]);
            fails = fails + 1;
        end
        gap1 = (mon_tstart[1] + dec_first_k) - mon_tend[0];
        gap_se0j = (mon_tstart[1] + dec_first_k) -
                   (mon_tstart[0] + dec_eop_start + 80);
        decode_tx_ls(mon_start[1], mon_end[1] - mon_start[1]);
        if (dec_errs != 0 || dec_bytes[0] !== 8'h5A) begin
            $display("FAIL T7 pkt2: errs=%0d pid=%02x", dec_errs, dec_bytes[0]);
            fails = fails + 1;
        end
        if (gap1 < 80) begin
            $display("FAIL T7: LS TX->TX gap (from EOP end) %0d < 80", gap1);
            fails = fails + 1;
        end
        if (gap_se0j < 120) begin
            $display("FAIL T7: LS TX gap (SE0->J to next K) %0d < 120", gap_se0j);
            fails = fails + 1;
        end
        $display("T7b: LS TX->TX gap=%0d (EOP end), SE0->J gap=%0d", gap1, gap_se0j);
        repeat (120) @(posedge clk);

        // ============================================================ T7c
        // Corrupted LS packet (SE1 -> R_DEAD -> EOP -> R_DEADJ -> R_IDLE):
        // own TX must still wait 2 LS bit-times (80 clocks) after the bad EOP.
        $display("=== T7c LS bad packet (SE1) EOP -> rx_hold 80 before own TX ===");
        ls_dut = 1'b1;
        pay = 128'd0;
        pay[7:0] = 8'h12;
        rx_reset;
        mon_reset;
        dead_exit_cyc = 0;
        tx_acc_cyc = 0;
        fork
            u_phy.send_ls_packet_ext(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0,
                                     16'd80, 2'd0, 1'b0, 1'b0, 1'b1);
            begin
                wait (rx_end_seen === 1'b1);   // SE1 abort
                @(negedge clk);
                tx_valid = 1'b1;
                tx_data  = 8'h42;              // ACK TXCMD
                tx_last  = 1'b1;
                @(posedge clk);
                while (!tx_ack) @(posedge clk);
                @(negedge clk);
                tx_valid = 1'b0;
                tx_last  = 1'b0;
            end
        join
        bad_gap = tx_acc_cyc - dead_exit_cyc;
        if (dead_exit_cyc == 0 || bad_gap < 80) begin
            $display("FAIL T7c: bad-packet rx_hold gap=%0d (dead_exit=%0d acc=%0d), want >=80",
                     bad_gap, dead_exit_cyc, tx_acc_cyc);
            fails = fails + 1;
        end
        wait_tx_done(8000);
        $display("T7c: SE1 bad packet EOP -> tx_ack gap=%0d clocks (hold=80)",
                 bad_gap);
        repeat (120) @(posedge clk);

        // ============================================================ T8
        $display("=== T8 LS loopback blanking / RX holdoff ===");
        loop_en = 1'b1;
        rx_reset;
        mon_reset;
        ls_dut = 1'b1;
        pay = 128'd0;
        pay[7:0] = 8'h5A;
        c16 = crc16fn(pay, 8'd1);
        tt_bytes[0] = 8'h40 | 8'h0B;      // DATA1
        tt_bytes[1] = 8'h5A;
        tt_bytes[2] = c16[7:0];
        tt_bytes[3] = c16[15:8];
        tt_n = 4;
        tx_send_pkt;
        wait_tx_done(20000);
        if (rx_n != 0 || rx_end_seen) begin
            $display("FAIL T8: own LS TX echoed into RX (n=%0d end=%b)",
                     rx_n, rx_end_seen);
            fails = fails + 1;
        end
        repeat (120) @(posedge clk);
        if (rx_n != 0 || rx_end_seen) begin
            $display("FAIL T8: RX activity after own LS TX (n=%0d end=%b)",
                     rx_n, rx_end_seen);
            fails = fails + 1;
        end
        decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
        if (dec_errs != 0) begin
            $display("FAIL T8: LS TX decode errs=%0d", dec_errs);
            fails = fails + 1;
        end
        // device LS ACK after legal gap, loopback still on
        u_phy.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T8 post-TX LS ACK: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T8: loopback LS TX gated, post-TX LS ACK n=%0d byte=%02x err=%b",
                 rx_n, rx_cap[0], rx_end_err);
        loop_en = 1'b0;
        repeat (120) @(posedge clk);

        // T8b: LS device starts its reply exactly 40 clocks after tx_oe falls
        // (2 LS bit times from SE0->J because T_J=40): first K must be received.
        $display("=== T8b LS response starts 40 clocks after tx_oe fall ===");
        rx_reset;
        mon_reset;
        ls_dut = 1'b1;
        tt_bytes[0] = 8'h42;              // own LS ACK
        tt_n = 1;
        fork
            tx_send_pkt;
            begin
                @(negedge tx_oe);
                repeat (40) @(posedge clk);
                u_phy.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0,
                                     1'b0, 1'b0);
            end
        join
        wait_rx_end(4000);
        if (rx_end_err !== 1'b0 || rx_n != 1 || rx_cap[0] !== 8'hD2) begin
            $display("FAIL T8b 40-clk reply: n=%0d byte=%02x err=%b",
                     rx_n, rx_cap[0], rx_end_err);
            fails = fails + 1;
        end
        $display("T8b: LS reply 40 clocks after tx_oe fall: n=%0d byte=%02x err=%b",
                 rx_n, rx_cap[0], rx_end_err);
        repeat (120) @(posedge clk);

        // T8c: speed contract: after LS TX (token), drop live ls=0 one clock
        // after tx_done; the LS device reply must still decode at LS rate
        // using the latched ls_pkt.
        $display("=== T8c LS TX then ls=0 after tx_done: LS reply still decoded ===");
        ls_dut = 1'b1;
        rx_reset;
        mon_reset;
        field = {4'd1, 7'd1};
        c5 = crc5fn(field);
        tt_bytes[0] = 8'h40 | 8'h09;       // IN token
        tt_bytes[1] = field[7:0];
        tt_bytes[2] = {c5, field[10:8]};
        tt_n = 3;
        tx_send_pkt;
        @(posedge clk);
        while (!tx_done) @(posedge clk);
        @(negedge clk);
        ls_dut = 1'b0;                      // 1 clock after tx_done
        repeat (120) @(posedge clk);
        pay = 128'd0;
        pay[7:0] = 8'h5A;
        c16 = crc16fn(pay, 8'd1);
        u_phy.send_ls_packet(4'h3, 2'd0, pay, 8'd1, 11'd0, 1'b0, 1'b0);
        wait_rx_end(12000);
        if (rx_end_err !== 1'b0 || rx_n != 4 ||
            rx_cap[0] !== 8'hC3 || rx_cap[1] !== 8'h5A ||
            rx_cap[2] !== c16[7:0] || rx_cap[3] !== c16[15:8]) begin
            $display("FAIL T8c: LS reply with ls=0 after tx_done: n=%0d bytes=%02x %02x %02x %02x err=%b",
                     rx_n, rx_cap[0], rx_cap[1], rx_cap[2], rx_cap[3], rx_end_err);
            fails = fails + 1;
        end
        $display("T8c: LS reply decoded from latched ls_pkt: n=%0d err=%b",
                 rx_n, rx_end_err);
        repeat (120) @(posedge clk);

        // ============================================================ T9
        $display("=== T9 SIE LS transaction (PRE once per packet, delayed DATA) ===");
        mon_sel_sie = 1'b1;
        @(negedge clk);
        sie_hold = 1'b0;
        repeat (20) @(posedge clk);

        // ---- LS IN: token -> 3000 clock delay -> LS DATA0 (8 B) -> host ACK
        mon_reset;
        sie_clear_done;
        pay = 128'd0;
        pay[7:0]   = 8'hA1; pay[15:8]  = 8'hB2;
        pay[23:16] = 8'hC3; pay[31:24] = 8'hD4;
        pay[39:32] = 8'hE5; pay[47:40] = 8'hF6;
        pay[55:48] = 8'h07; pay[63:56] = 8'h18;
        sie_ls = 1'b1;
        sie_issue(2'd2, 7'd1, 4'd1, 1'b0, 64'd0, 4'd0);   // IN EP1
        wait_sie_state(3'd5, 10000);       // S_RXW: token TX done
        repeat (3000) @(posedge clk);      // old 11-bit timeout would fire
        if (!sie_busy || sie_st != 3'd5) begin
            $display("FAIL T9: SIE timed out before 3000-clock LS response (st=%0d busy=%b)",
                     sie_st, sie_busy);
            fails = fails + 1;
        end
        u_phy_s.send_ls_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b0, 1'b0);
        wait_sie_done(30000);
        if (sie_result !== 2'd0 || sie_rx_len !== 4'd8 ||
            sie_rx_pid[3:0] !== 4'h3 || sie_in_buf !== pay) begin
            $display("FAIL T9 LS IN: res=%0d len=%0d pid=%02x buf=%016x want %016x",
                     sie_result, sie_rx_len, sie_rx_pid, sie_in_buf, pay);
            fails = fails + 1;
        end
        repeat (20) @(posedge clk);
        if (mon_pkt_cnt != 2) begin
            $display("FAIL T9 LS IN: host sent %0d packets, want 2 (IN token + ACK)",
                     mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 3 ||
                dec_bytes[0] !== 8'h69) begin
                $display("FAIL T9 LS IN token: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end else begin
                field = {4'd1, 7'd1};
                if (dec_bytes[1] !== field[7:0] ||
                    dec_bytes[2] !== {crc5fn(field), field[10:8]}) begin
                    $display("FAIL T9 LS IN token field: %02x %02x",
                             dec_bytes[1], dec_bytes[2]);
                    fails = fails + 1;
                end
            end
            decode_tx_ls(mon_start[1], mon_end[1] - mon_start[1]);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 1 ||
                dec_bytes[0] !== 8'hD2) begin
                $display("FAIL T9 LS ACK: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
        end
        $display("T9 LS IN: res=%0d len=%0d in=%016x host_pkts=%0d (PRE once each)",
                 sie_result, sie_rx_len, sie_in_buf, mon_pkt_cnt);
        repeat (120) @(posedge clk);

        // ---- LS SETUP: token + DATA0 (8 bytes), device ACK
        mon_reset;
        sie_clear_done;
        setup_buf = 64'h0000_0000_0001_0500;   // SET_ADDRESS(1)
        sie_ls = 1'b1;
        sie_issue(2'd0, 7'd1, 4'd0, 1'b0, setup_buf, 4'd8);  // SETUP
        wait_sie_state(3'd4, 8000);        // S_ACKW: token + DATA done
        repeat (20) @(posedge clk);
        if (mon_pkt_cnt != 2) begin
            $display("FAIL T9 LS SETUP: host sent %0d packets before ACK, want 2",
                     mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 3 ||
                dec_bytes[0] !== 8'h2D) begin
                $display("FAIL T9 LS SETUP token: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end else begin
                field = {4'd0, 7'd1};
                if (dec_bytes[1] !== field[7:0] ||
                    dec_bytes[2] !== {crc5fn(field), field[10:8]}) begin
                    $display("FAIL T9 LS SETUP token field: %02x %02x",
                             dec_bytes[1], dec_bytes[2]);
                    fails = fails + 1;
                end
            end
            decode_tx_ls(mon_start[1], mon_end[1] - mon_start[1]);
            c16 = crc16fn(setup_buf, 8'd8);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 11 ||
                dec_bytes[0] !== 8'hC3) begin
                $display("FAIL T9 LS SETUP DATA: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end else begin
                for (i = 0; i < 8; i = i + 1)
                    if (dec_bytes[1 + i] !== setup_buf[8*i +: 8]) begin
                        $display("FAIL T9 LS SETUP payload[%0d]=%02x",
                                 i, dec_bytes[1 + i]);
                        fails = fails + 1;
                    end
                if (dec_bytes[9] !== c16[7:0] || dec_bytes[10] !== c16[15:8]) begin
                    $display("FAIL T9 LS SETUP CRC %02x %02x want %02x %02x",
                             dec_bytes[9], dec_bytes[10], c16[7:0], c16[15:8]);
                    fails = fails + 1;
                end
            end
        end
        repeat (120) @(posedge clk);
        u_phy_s.send_ls_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_sie_done(10000);
        if (sie_result !== 2'd0) begin
            $display("FAIL T9 LS SETUP: res=%0d want 0", sie_result);
            fails = fails + 1;
        end
        $display("T9 LS SETUP: res=%0d host_pkts=%0d (PRE once each)",
                 sie_result, mon_pkt_cnt);
        repeat (120) @(posedge clk);

        // ---- FS IN right after: no PRE, normal FS timings
        mon_reset;
        sie_clear_done;
        sie_ls = 1'b0;
        sie_issue(2'd2, 7'd1, 4'd1, 1'b1, 64'd0, 4'd0);   // IN EP1
        wait_sie_state(3'd5, 10000);
        repeat (120) @(posedge clk);
        u_phy_s.send_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b0, 1'b0);
        wait_sie_done(20000);
        if (sie_result !== 2'd0 || sie_rx_len !== 4'd8 ||
            sie_rx_pid[3:0] !== 4'h3 || sie_in_buf !== pay) begin
            $display("FAIL T9 FS IN: res=%0d len=%0d pid=%02x buf=%016x",
                     sie_result, sie_rx_len, sie_rx_pid, sie_in_buf);
            fails = fails + 1;
        end
        repeat (20) @(posedge clk);
        if (mon_pkt_cnt != 2) begin
            $display("FAIL T9 FS IN: host sent %0d packets, want 2", mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx_fs(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0 || dec_nbytes != 3 ||
                dec_bytes[0] !== 8'h69) begin
                $display("FAIL T9 FS IN token (PRE leaked?): errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end else begin
                field = {4'd1, 7'd1};
                if (dec_bytes[1] !== field[7:0] ||
                    dec_bytes[2] !== {crc5fn(field), field[10:8]}) begin
                    $display("FAIL T9 FS IN token field: %02x %02x",
                             dec_bytes[1], dec_bytes[2]);
                    fails = fails + 1;
                end
            end
            decode_tx_fs(mon_start[1], mon_end[1] - mon_start[1]);
            if (dec_errs != 0 || dec_nbytes != 1 || dec_bytes[0] !== 8'hD2) begin
                $display("FAIL T9 FS ACK (PRE leaked?): errs=%0d n=%0d pid=%02x",
                         dec_errs, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
        end
        $display("T9 FS IN: res=%0d len=%0d in=%016x host_pkts=%0d (no PRE)",
                 sie_result, sie_rx_len, sie_in_buf, mon_pkt_cnt);
        repeat (120) @(posedge clk);

        // ---- FS OUT with ACK delayed 3000 clocks: FS timeout is 2047 clocks
        mon_reset;
        sie_clear_done;
        sie_ls = 1'b0;
        sie_issue(2'd1, 7'd1, 4'd1, 1'b0, 64'h0000_0000_0000_005A, 4'd1); // OUT
        wait_sie_state(3'd4, 8000);        // S_ACKW: token + DATA done
        repeat (3000) @(posedge clk);
        u_phy_s.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        repeat (40) @(posedge clk);
        if (sie_result !== 2'd3 || !sie_done_seen) begin
            $display("FAIL T9 FS OUT late ACK: res=%0d seen=%b (want timeout 3)",
                     sie_result, sie_done_seen);
            fails = fails + 1;
        end
        $display("T9 FS OUT late ACK(3000): res=%0d (timeout, not accepted)",
                 sie_result);
        repeat (120) @(posedge clk);

        // ---- FS OUT with fast ACK (~20 clocks): must succeed
        mon_reset;
        sie_clear_done;
        sie_ls = 1'b0;
        sie_issue(2'd1, 7'd1, 4'd1, 1'b1, 64'h0000_0000_0000_00A5, 4'd1); // OUT
        wait_sie_state(3'd4, 8000);
        repeat (20) @(posedge clk);
        u_phy_s.send_packet(4'h2, 2'd2, 128'd0, 8'd0, 11'd0, 1'b0, 1'b0);
        wait_sie_done(5000);
        if (sie_result !== 2'd0) begin
            $display("FAIL T9 FS OUT fast ACK: res=%0d want 0", sie_result);
            fails = fails + 1;
        end
        $display("T9 FS OUT fast ACK: res=%0d", sie_result);
        repeat (120) @(posedge clk);

        // ---- T9d: LS IN, drop live ls=0 after token tx_done, reply after
        // 3000 clocks.  SIE must use start-latched ls_q for the LS timeout,
        // accept LS DATA, result=0 and send LS ACK (ls restored before reply
        // so the ACK TXCMD sees ls=1 per the link contract).
        $display("=== T9d SIE LS IN: ls=0 during 3000-clk wait (ls_q timeout) ===");
        mon_reset;
        sie_clear_done;
        pay = 128'd0;
        pay[7:0]   = 8'h21; pay[15:8]  = 8'h32;
        pay[23:16] = 8'h43; pay[31:24] = 8'h54;
        pay[39:32] = 8'h65; pay[47:40] = 8'h76;
        pay[55:48] = 8'h87; pay[63:56] = 8'h98;
        sie_ls = 1'b1;
        sie_issue(2'd2, 7'd1, 4'd1, 1'b0, 64'd0, 4'd0);   // IN EP1 LS
        wait_sie_state(3'd5, 10000);       // S_RXW after token tx_done
        @(negedge clk);
        sie_ls = 1'b0;                     // drop live ls after token tx_done
        repeat (3000) @(posedge clk);
        if (!sie_busy || sie_st != 3'd5) begin
            $display("FAIL T9d: SIE timed out with ls=0 (res=%0d st=%0d busy=%b)",
                     sie_result, sie_st, sie_busy);
            fails = fails + 1;
        end
        @(negedge clk);
        sie_ls = 1'b1;                     // ACK TXCMD must see ls=1
        u_phy_s.send_ls_packet(4'h3, 2'd0, pay, 8'd8, 11'd0, 1'b0, 1'b0);
        wait_sie_done(30000);
        if (sie_result !== 2'd0 || sie_rx_len !== 4'd8 ||
            sie_rx_pid[3:0] !== 4'h3 || sie_in_buf !== pay) begin
            $display("FAIL T9d LS IN: res=%0d len=%0d pid=%02x buf=%016x want %016x",
                     sie_result, sie_rx_len, sie_rx_pid, sie_in_buf, pay);
            fails = fails + 1;
        end
        repeat (20) @(posedge clk);
        if (mon_pkt_cnt != 2) begin
            $display("FAIL T9d: host sent %0d packets, want 2 (LS IN + LS ACK)",
                     mon_pkt_cnt);
            fails = fails + 1;
        end else begin
            decode_tx_ls(mon_start[0], mon_end[0] - mon_start[0]);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 3 ||
                dec_bytes[0] !== 8'h69) begin
                $display("FAIL T9d IN token: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
            decode_tx_ls(mon_start[1], mon_end[1] - mon_start[1]);
            if (dec_errs != 0 || dec_pre_j != 20 || dec_nbytes != 1 ||
                dec_bytes[0] !== 8'hD2) begin
                $display("FAIL T9d LS ACK: errs=%0d preJ=%0d n=%0d pid=%02x",
                         dec_errs, dec_pre_j, dec_nbytes, dec_bytes[0]);
                fails = fails + 1;
            end
        end
        $display("T9d: ls=0 during wait -> res=%0d len=%0d in=%016x pkts=%0d (LS token+ACK)",
                 sie_result, sie_rx_len, sie_in_buf, mon_pkt_cnt);

        if (fails == 0) $display("TEST PASS");
        else            $display("TEST FAIL (%0d)", fails);
        $finish;
    end

    initial begin
        #50000000;
        $display("TEST FAIL: timeout at %0t", $time);
        $finish;
    end

endmodule

`default_nettype wire