`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_usb_host_ser.v -- G1 testbench: FS USB host on the serial-mode link.
//
//   usb_host_ser (BUS_RESET=2000, RESET_REC=300, SOF=6000, POLL=20000)
//      |  rx/tx raw DP/DM levels
//   ser_fs_dev_model (bit-level FS HID boot keyboard)
//
// T1  bus reset: host drives SE0 >= BUS_RESET_CYCLES
// T2  enumeration: ok/typ=1/dbg=6, device saw SET_ADDRESS(1),
//     SET_CONFIGURATION(1), SET_PROTOCOL(0), SET_REPORT(LED on, 0x01)
// T3  report 00 00 04 ... -> report pulse, key1=0x04, dbg_hid_report
// T4  all-zero report -> key1=0
// T5  NAK polling first (no report), then queued report arrives
// T6  device ignores one EP1 IN -> host timeout, stays RUN, next report ok
// T7  LS idle (DP=0, DM=1) after reset -> conerr/dbg=15, no enumeration,
//     host does not hang or transmit; recovers when line returns to J
// T8  multi-key report unpacks key1..key4 and modifiers
//============================================================================

module tb_usb_host_ser;

    localparam integer BUS_RESET_CYCLES     = 2000;
    localparam integer RESET_REC_CYCLES     = 5000;    // > 2 x SOF_CYCLES
    localparam integer ADDR_REC_CYCLES      = 300;     // 2 ms in real host
    localparam integer SOF_CYCLES           = 2000;
    localparam integer POLL_CYCLES          = 20000;
    localparam integer CTL_RETRY_DLY_CYCLES = 200;

    reg clk = 1'b0;
    always #8.333 clk = ~clk;              // 60 MHz

    reg rst = 1'b1;

    // ------------------------------------------------------------ DUT
    wire        host_tx_en, host_tx_dp, host_tx_dm;
    wire [1:0]  typ;
    wire        report;
    wire        conerr;
    wire [7:0]  key_modifiers, key1, key2, key3, key4;
    wire [7:0]  mouse_btn;
    wire signed [7:0] mouse_dx, mouse_dy;
    wire        game_l, game_r, game_u, game_d;
    wire        game_a, game_b, game_x, game_y, game_sel, game_sta;
    wire [63:0] dbg_hid_report;
    wire [3:0]  dbg;
    wire        ok;
    wire [3:0]  dbg_ctl;
    wire [2:0]  dbg_sie, dbg_link;

    // ------------------------------------------------------------ device model
    wire dev_tx_en, dev_tx_dp, dev_tx_dm;

    // bus resolution: host levels, else idle J (or test fault levels:
    // force_ls = low-speed K, force_se0_line = device absent / SE0 line).
    reg force_ls = 1'b0;
    reg force_se0_line = 1'b0;
    wire bus_dp = host_tx_en ? host_tx_dp :
                  (force_se0_line ? 1'b0 :
                   (force_ls ? 1'b0 : (dev_tx_en ? dev_tx_dp : 1'b1)));
    wire bus_dm = host_tx_en ? host_tx_dm :
                  (force_se0_line ? 1'b0 :
                   (force_ls ? 1'b1 : (dev_tx_en ? dev_tx_dm : 1'b0)));

    usb_host_ser #(
        .BUS_RESET_CYCLES     (BUS_RESET_CYCLES),
        .RESET_REC_CYCLES     (RESET_REC_CYCLES),
        .ADDR_REC_CYCLES      (ADDR_REC_CYCLES),
        .SOF_CYCLES           (SOF_CYCLES),
        .POLL_CYCLES          (POLL_CYCLES),
        .CTL_RETRY_DLY_CYCLES (CTL_RETRY_DLY_CYCLES)
    ) u_dut (
        .clk            (clk),
        .rst            (rst),
        .rx_dp          (bus_dp),
        .rx_dm          (bus_dm),
        .rx_rcv         (bus_dp & ~bus_dm),
        .tx_en          (host_tx_en),
        .tx_dp          (host_tx_dp),
        .tx_dm          (host_tx_dm),
        .typ            (typ),
        .report         (report),
        .conerr         (conerr),
        .key_modifiers  (key_modifiers),
        .key1           (key1),
        .key2           (key2),
        .key3           (key3),
        .key4           (key4),
        .mouse_btn      (mouse_btn),
        .mouse_dx       (mouse_dx),
        .mouse_dy       (mouse_dy),
        .game_l         (game_l),
        .game_r         (game_r),
        .game_u         (game_u),
        .game_d         (game_d),
        .game_a         (game_a),
        .game_b         (game_b),
        .game_x         (game_x),
        .game_y         (game_y),
        .game_sel       (game_sel),
        .game_sta       (game_sta),
        .dbg_hid_report (dbg_hid_report),
        .dbg            (dbg),
        .ok             (ok),
        .dbg_ctl        (dbg_ctl),
        .dbg_sie        (dbg_sie),
        .dbg_link       (dbg_link)
    );

    ser_fs_dev_model u_dev (
        .clk        (clk),
        .host_tx_en (host_tx_en),
        .host_tx_dp (host_tx_dp),
        .host_tx_dm (host_tx_dm),
        .dev_tx_en  (dev_tx_en),
        .dev_tx_dp  (dev_tx_dp),
        .dev_tx_dm  (dev_tx_dm)
    );

    // S_ADDRR (pst == 4'd5) duration: must follow ADDR_REC_CYCLES, not
    // RESET_REC_CYCLES (10 ms would suspend the device)
    integer addrrec_cycles = 0;
    always @(posedge clk) begin
        if (u_dut.pst == 4'd5) addrrec_cycles = addrrec_cycles + 1;
    end

    // SOF keep-alive during reset recovery: model must see SOF while it has
    // not yet received the first SETUP (setups == 0)
    reg sof_pre_setup = 1'b0;
    always @(posedge clk) begin
        if (u_dev.setups == 0 && u_dev.sof_count > 0)
            sof_pre_setup <= 1'b1;
    end

    // T7 quiet window: in LS idle / while waiting J for S_RST the host must
    // not send any packet; only the automatic S_RST SE0 burst is allowed
    reg ls_quiet_chk = 1'b0;
    reg ls_bad_tx    = 1'b0;
    always @(posedge clk) begin
        if (ls_quiet_chk && host_tx_en && (host_tx_dp || host_tx_dm))
            ls_bad_tx <= 1'b1;
    end

    // host TX packet monitor: counts every TX burst from the first clock
    // after reset release (no blanking/skip window, also right after SE0)
    integer host_pkt_cnt = 0;
    reg host_tx_en_q = 1'b0;
    always @(posedge clk) begin
        if (host_tx_en && !host_tx_en_q) host_pkt_cnt = host_pkt_cnt + 1;
        host_tx_en_q <= host_tx_en;
    end

    // ------------------------------------------------------------ monitors
    integer fails = 0;
    integer rep_cnt = 0;
    reg [63:0] last_rep = 64'd0;
    reg report_q = 1'b0;
    integer ok_drops = 0;
    reg ok_q = 1'b0;
    reg dbg15_q = 1'b0;
    integer dbg15_cnt = 0;

    always @(posedge clk) begin
        if (report && report_q) begin
            $display("FAIL: report pulse longer than 1 clock");
            fails = fails + 1;
        end
        report_q <= report;
        if (report) begin
            rep_cnt  = rep_cnt + 1;
            last_rep = dbg_hid_report;
        end
        if (ok_q && !ok) ok_drops = ok_drops + 1;
        ok_q <= ok;
        if (dbg == 4'd15 && !dbg15_q) dbg15_cnt = dbg15_cnt + 1;
        dbg15_q <= (dbg == 4'd15);
    end

    // ------------------------------------------------------------ helpers
    task reset_dut;
        begin
            @(negedge clk);
            rst = 1'b1;
            repeat (8) @(posedge clk);
            @(negedge clk);
            rst = 1'b0;
        end
    endtask

    // measures the SE0 run driven by the host right after reset release
    integer se0_cnt;
    task measure_reset_se0;
        begin
            se0_cnt = 0;
            @(posedge clk);
            while (!(host_tx_en && !host_tx_dp && !host_tx_dm))
                @(posedge clk);
            while (host_tx_en && !host_tx_dp && !host_tx_dm) begin
                se0_cnt = se0_cnt + 1;
                @(posedge clk);
            end
        end
    endtask

    task wait_ok;
        input integer maxc;
        input [255:0] name;
        integer n;
        begin
            n = 0;
            while (!ok && n < maxc) begin
                @(posedge clk);
                n = n + 1;
            end
            if (!ok) begin
                $display("FAIL %0s: timeout waiting ok (dbg=%0d ok=%b conerr=%b)",
                         name, dbg, ok, conerr);
                fails = fails + 1;
            end
        end
    endtask

    task wait_dev_idle;
        integer n;
        begin
            n = 0;
            while ((u_dev.await_ack || u_dev.q_cnt != 0) && n < 20000) begin
                @(posedge clk);
                n = n + 1;
            end
            @(negedge clk);
        end
    endtask

    task push_report;
        input [63:0] r;
        begin
            wait_dev_idle;
            u_dev.queue_report(r);
        end
    endtask

    task push_report_len;
        input [63:0] r;
        input [3:0]  len;
        begin
            wait_dev_idle;
            u_dev.queue_report_len(r, len);
        end
    endtask

    task expect_report;
        input [63:0]  exp_rep;
        input [7:0]   exp_mods;
        input [7:0]   e1, e2, e3, e4;
        input [255:0] name;
        input integer maxc;
        integer r0, n;
        begin
            r0 = rep_cnt;
            n  = 0;
            while (rep_cnt == r0 && n < maxc) begin
                @(posedge clk);
                n = n + 1;
            end
            if (rep_cnt == r0) begin
                $display("FAIL %0s: no report pulse within %0d clocks", name, maxc);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                if (key_modifiers !== exp_mods ||
                    key1 !== e1 || key2 !== e2 || key3 !== e3 || key4 !== e4 ||
                    dbg_hid_report !== exp_rep) begin
                    $display("FAIL %0s: mods=%02x k=%02x %02x %02x %02x rep=%016x want mods=%02x k=%02x %02x %02x %02x rep=%016x",
                             name, key_modifiers, key1, key2, key3, key4,
                             dbg_hid_report, exp_mods, e1, e2, e3, e4, exp_rep);
                    fails = fails + 1;
                end else begin
                    $display("PASS %0s: mods=%02x k=%02x %02x %02x %02x rep=%016x",
                             name, key_modifiers, key1, key2, key3, key4,
                             dbg_hid_report);
                end
            end
        end
    endtask

    localparam [63:0] SU_ADDR  = 64'h0000_0000_0001_0500,
                      SU_CFG   = 64'h0000_0000_0001_0900,
                      SU_PROTO = 64'h0000_0000_0000_0B21,
                      SU_LED   = 64'h0001_0000_0200_0921;

    integer n, p0, d0, t12_bad;
    reg any_tx;

    initial begin
        rst = 1'b1;
        force_ls = 1'b0;
        repeat (10) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // ==================================================== T1 bus reset
        $display("=== T1 bus reset SE0 ===");
        measure_reset_se0;
        $display("T1: SE0 driven for %0d clocks (want %0d)",
                 se0_cnt, BUS_RESET_CYCLES);
        if (se0_cnt < BUS_RESET_CYCLES) begin
            $display("FAIL T1: SE0 shorter than BUS_RESET_CYCLES");
            fails = fails + 1;
        end
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T1: SE0 length %0d, want exactly %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end

        // ==================================================== T2 enumeration
        $display("=== T2 enumeration ===");
        wait_ok(400000, "T2");
        if (ok) begin
            @(negedge clk);
            if (dbg !== 4'd6) begin
                $display("FAIL T2: dbg=%0d want 6", dbg);
                fails = fails + 1;
            end
            if (typ !== 2'd1) begin
                $display("FAIL T2: typ=%0d want 1", typ);
                fails = fails + 1;
            end
            if (u_dev.addr !== 7'd1) begin
                $display("FAIL T2: device addr=%0d want 1", u_dev.addr);
                fails = fails + 1;
            end
            if (!u_dev.configured || !u_dev.cfg_on) begin
                $display("FAIL T2: device not configured");
                fails = fails + 1;
            end
            if (!u_dev.proto_seen || u_dev.proto !== 8'h00) begin
                $display("FAIL T2: SET_PROTOCOL(0) not seen (seen=%b proto=%02x)",
                         u_dev.proto_seen, u_dev.proto);
                fails = fails + 1;
            end
            if (!u_dev.led_seen || u_dev.led !== 8'h01) begin
                $display("FAIL T2: SET_REPORT LED not seen (seen=%b led=%02x)",
                         u_dev.led_seen, u_dev.led);
                fails = fails + 1;
            end
            if (u_dev.setups < 4) begin
                $display("FAIL T2: %0d SETUP packets, want >=4", u_dev.setups);
                fails = fails + 1;
            end else begin
                if (u_dev.setup_log[0] !== SU_ADDR ||
                    u_dev.setup_log[1] !== SU_CFG ||
                    u_dev.setup_log[2] !== SU_PROTO ||
                    u_dev.setup_log[3] !== SU_LED) begin
                    $display("FAIL T2: setup packets %016x %016x %016x %016x",
                             u_dev.setup_log[0], u_dev.setup_log[1],
                             u_dev.setup_log[2], u_dev.setup_log[3]);
                    $display("              want %016x %016x %016x %016x",
                             SU_ADDR, SU_CFG, SU_PROTO, SU_LED);
                    fails = fails + 1;
                end
            end
            if (addrrec_cycles != ADDR_REC_CYCLES) begin
                $display("FAIL T2: S_ADDRR took %0d clocks, want ADDR_REC_CYCLES=%0d (not RESET_REC=%0d)",
                         addrrec_cycles, ADDR_REC_CYCLES, RESET_REC_CYCLES);
                fails = fails + 1;
            end else begin
                $display("PASS T2 ADDR recovery: %0d clocks (ADDR_REC_CYCLES)",
                         addrrec_cycles);
            end
            if (u_dev.bad_pkts != 0) begin
                $display("FAIL T2: device saw %0d bad packets", u_dev.bad_pkts);
                fails = fails + 1;
            end
            if (u_dev.reports_sent != 0 || rep_cnt != 0) begin
                $display("FAIL T2: unexpected reports (%0d/%0d)",
                         u_dev.reports_sent, rep_cnt);
                fails = fails + 1;
            end
            if (!sof_pre_setup || u_dev.sof_count < 1) begin
                $display("FAIL T2: no SOF before first SETUP (sof_count=%0d pre=%b)",
                         u_dev.sof_count, sof_pre_setup);
                fails = fails + 1;
            end
            if (u_dev.sof_count < 2) begin
                $display("FAIL T2: expected >=2 SOFs during reset recovery, got %0d",
                         u_dev.sof_count);
                fails = fails + 1;
            end else begin
                $display("PASS T2 SOF keep-alive: %0d SOF(s) before first SETUP (pre=%b)",
                         u_dev.sof_count, sof_pre_setup);
            end
            if (fails == 0) begin
                $display("PASS T2: ok=%b typ=%0d dbg=%0d addr=%0d cfg=%0d proto=%02x led=%02x setups=%0d",
                         ok, typ, dbg, u_dev.addr, u_dev.configured,
                         u_dev.proto, u_dev.led, u_dev.setups);
            end
        end

        // ==================================================== T3 key press
        $display("=== T3 report: 'a' (0x04) ===");
        push_report(64'h0000_0000_0004_0000);
        expect_report(64'h0000_0000_0004_0000, 8'h00,
                      8'h04, 8'h00, 8'h00, 8'h00, "T3 key a", 40000);

        // ==================================================== T4 release
        $display("=== T4 release report ===");
        push_report(64'd0);
        expect_report(64'd0, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00,
                      "T4 release", 40000);

        // ==================================================== T5 NAK then report
        $display("=== T5 NAK polling then report ===");
        wait_dev_idle;
        d0 = rep_cnt;
        n  = 0;
        while (u_dev.ep1_naks < 2 && n < POLL_CYCLES * 4) begin
            @(posedge clk);
            n = n + 1;
        end
        if (u_dev.ep1_naks < 2) begin
            $display("FAIL T5: host polled EP1 with NAK only %0d times",
                     u_dev.ep1_naks);
            fails = fails + 1;
        end
        if (rep_cnt != d0) begin
            $display("FAIL T5: report emitted during empty (NAK) polling");
            fails = fails + 1;
        end
        if (!ok || dbg !== 4'd6) begin
            $display("FAIL T5: host left RUN during NAK polling (ok=%b dbg=%0d)",
                     ok, dbg);
            fails = fails + 1;
        end
        $display("T5: NAK polls=%0d, no report emitted (rep_cnt=%0d)",
                 u_dev.ep1_naks, rep_cnt);
        push_report(64'h0000_0000_0006_0000);
        expect_report(64'h0000_0000_0006_0000, 8'h00,
                      8'h06, 8'h00, 8'h00, 8'h00, "T5 report after NAK", 40000);

        // ==================================================== T6 missed IN
        $display("=== T6 device ignores one EP1 IN ===");
        wait_dev_idle;
        ok_drops = 0;
        dbg15_cnt = 0;
        @(negedge clk);
        u_dev.skip_next_in = 1'b1;
        n = 0;
        while (u_dev.skip_next_in && n < POLL_CYCLES * 3) begin
            @(posedge clk);
            n = n + 1;
        end
        if (u_dev.skip_next_in) begin
            $display("FAIL T6: host never polled EP1 to hit the skipped IN");
            fails = fails + 1;
        end
        // host SIE times out (~2048 clocks) and must stay in RUN
        repeat (3000) @(posedge clk);
        if (!ok || dbg !== 4'd6) begin
            $display("FAIL T6: host hung/left RUN after missed IN (ok=%b dbg=%0d conerr=%b)",
                     ok, dbg, conerr);
            fails = fails + 1;
        end
        if (ok_drops != 0 || dbg15_cnt != 0) begin
            $display("FAIL T6: host re-enumerated after one missed IN");
            fails = fails + 1;
        end else begin
            $display("T6: missed IN handled, host still RUN");
        end
        push_report(64'h0000_0000_0007_0000);
        expect_report(64'h0000_0000_0007_0000, 8'h00,
                      8'h07, 8'h00, 8'h00, 8'h00, "T6 report after miss", 40000);
        if (!ok || ok_drops != 0) begin
            $display("FAIL T6: host did not stay in RUN");
            fails = fails + 1;
        end

        // ==================================================== T7 LS idle
        $display("=== T7 LS idle after reset (unsupported) ===");
        force_ls = 1'b1;
        reset_dut;
        measure_reset_se0;
        any_tx = 1'b0;
        // after the SE0 reset the bus is K (LS idle)
        repeat (10) @(posedge clk);
        if (conerr !== 1'b1 || dbg !== 4'd15 || ok !== 1'b0 || typ !== 2'd0) begin
            $display("FAIL T7: want conerr=1 dbg=15 ok=0 typ=0, got conerr=%b dbg=%0d ok=%b typ=%0d",
                     conerr, dbg, ok, typ);
            fails = fails + 1;
        end
        n = 0;
        while (n < RESET_REC_CYCLES + 2000) begin
            @(posedge clk);
            if (host_tx_en) any_tx = 1'b1;
            n = n + 1;
        end
        if (any_tx) begin
            $display("FAIL T7: host transmitted while LS idle");
            fails = fails + 1;
        end
        if (conerr !== 1'b1 || dbg !== 4'd15 || ok !== 1'b0) begin
            $display("FAIL T7: host did not stay in error state (conerr=%b dbg=%0d ok=%b)",
                     conerr, dbg, ok);
            fails = fails + 1;
        end
        $display("PASS T7: LS idle -> conerr=1 dbg=15, no TX");
        // Line back to idle J, NO external reset: S_WAITLS must count
        // RESET_REC_CYCLES of J, enter S_RST by itself and drive SE0 for
        // exactly BUS_RESET_CYCLES, then re-enumerate autonomously.
        // While in S_WAITLS / waiting for S_RST no packet may be sent; only
        // the automatic SE0 burst is allowed.
        @(negedge clk);
        ls_quiet_chk  = 1'b1;
        ls_bad_tx     = 1'b0;
        sof_pre_setup = 1'b0;
        force_ls = 1'b0;
        if (rst !== 1'b0) begin
            $display("FAIL T7 recover: TB reset must not be toggled");
            fails = fails + 1;
        end
        measure_reset_se0;
        @(negedge clk);
        ls_quiet_chk = 1'b0;
        if (ls_bad_tx) begin
            $display("FAIL T7: host sent a non-SE0 packet while LS idle / before S_RST");
            fails = fails + 1;
        end
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T7 recover: automatic SE0 length %0d want exactly %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end else if (rst !== 1'b0) begin
            $display("FAIL T7 recover: reset toggled during automatic recovery");
            fails = fails + 1;
        end else begin
            $display("T7 recover: S_WAITLS -> S_RST SE0 %0d clocks (no test reset, no packets)",
                     se0_cnt);
        end
        wait_ok(400000, "T7 recover");
        if (!ok) begin
            $display("FAIL T7 recover: enumeration after LS did not complete");
            fails = fails + 1;
        end else begin
            @(negedge clk);
            if (!sof_pre_setup || u_dev.sof_count < 1) begin
                $display("FAIL T7 recover: no SOF keep-alive before first SETUP (sof_count=%0d pre=%b)",
                         u_dev.sof_count, sof_pre_setup);
                fails = fails + 1;
            end
            if (typ !== 2'd1 || u_dev.addr !== 7'd1 || !u_dev.configured) begin
                $display("FAIL T7 recover: typ=%0d addr=%0d cfg=%0d",
                         typ, u_dev.addr, u_dev.configured);
                fails = fails + 1;
            end else begin
                $display("PASS T7 recover: re-enumerated after LS idle (no reset, SOF pre=%b)",
                         sof_pre_setup);
            end
        end

        // ==================================================== T8 multi-key report
        $display("=== T8 multi-key report ===");
        push_report(64'h0000_0706_0504_0002);
        expect_report(64'h0000_0706_0504_0002, 8'h02,
                      8'h04, 8'h05, 8'h06, 8'h07, "T8 multi-key", 40000);

        // ==================================================== T9 SOF
        $display("=== T9 SOF on the wire ===");
        begin : t9_sof
            integer s0, tries;
            reg [10:0] f0, f1;
            s0 = u_dev.sof_count;
            tries = 0;
            while (u_dev.sof_count < s0 + 2 && tries < SOF_CYCLES * 6) begin
                @(posedge clk);
                tries = tries + 1;
            end
            @(negedge clk);
            if (u_dev.sof_count < s0 + 2) begin
                $display("FAIL T9: saw %0d new SOFs, want >=2",
                         u_dev.sof_count - s0);
                fails = fails + 1;
            end else begin
                f0 = u_dev.sof_frames[s0 & 15];
                f1 = u_dev.sof_frames[(s0 + 1) & 15];
                if (f1 !== ((f0 + 11'd1) & 11'h7FF)) begin
                    $display("FAIL T9: SOF frames %03x then %03x (want +1 mod 2048)",
                             f0, f1);
                    fails = fails + 1;
                end else if (u_dev.bad_pkts != 0) begin
                    $display("FAIL T9: bad packets=%0d (SOF CRC5?)",
                             u_dev.bad_pkts);
                    fails = fails + 1;
                end else begin
                    $display("PASS T9: %0d SOFs, frames %03x -> %03x (+1), CRC5 ok",
                             u_dev.sof_count, f0, f1);
                end
            end
        end

        // ==================================================== T10 bad EP1 length
        $display("=== T10 EP1 report with wrong length must not publish ===");
        wait_dev_idle;
        d0 = rep_cnt;
        p0 = u_dev.reports_sent;
        push_report_len(64'h0000_0000_0006_0000, 4'd3);
        n = 0;
        while (u_dev.reports_sent == p0 && n < POLL_CYCLES * 3) begin
            @(posedge clk);
            n = n + 1;
        end
        repeat (50) @(posedge clk);
        if (u_dev.reports_sent == p0) begin
            $display("FAIL T10: device never delivered the short report");
            fails = fails + 1;
        end
        if (rep_cnt != d0) begin
            $display("FAIL T10: host published a report with rx_len != 8 (%0d pulses)",
                     rep_cnt - d0);
            fails = fails + 1;
        end else if (!ok || dbg !== 4'd6) begin
            $display("FAIL T10: host left RUN after short report (ok=%b dbg=%0d)",
                     ok, dbg);
            fails = fails + 1;
        end else begin
            $display("PASS T10: short (3-byte) EP1 packet dropped, no report pulse");
        end
        // next valid 8-byte report must still be published (toggle in sync)
        push_report(64'h0000_0000_0008_0000);
        expect_report(64'h0000_0000_0008_0000, 8'h00,
                      8'h08, 8'h00, 8'h00, 8'h00, "T10 report after bad len", 40000);

        // ==================================================== T11 no device (SE0)
        $display("=== T11 SE0 (device absent): S_REC timeout -> bus reset retry ===");
        wait_dev_idle;
        @(negedge clk);
        force_ls = 1'b0;
        force_se0_line = 1'b1;
        reset_dut;
        measure_reset_se0;
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T11: first SE0 length %0d want %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end
        // host is in S_REC with SE0 on the bus: must not reach SETUP; it has
        // to time out and retry the bus reset with a fresh SE0 burst
        n = 0; any_tx = 1'b0;
        while (n < RESET_REC_CYCLES + 3000 &&
               !(host_tx_en && !host_tx_dp && !host_tx_dm)) begin
            @(posedge clk);
            n = n + 1;
            if (host_tx_en && (host_tx_dp || host_tx_dm)) any_tx = 1'b1;
        end
        if (!(host_tx_en && !host_tx_dp && !host_tx_dm)) begin
            $display("FAIL T11: no retried SE0 burst after S_REC no-J timeout (n=%0d pst=%0d setups=%0d)",
                     n, u_dut.pst, u_dev.setups);
            fails = fails + 1;
        end else begin
            se0_cnt = 0;
            while (host_tx_en && !host_tx_dp && !host_tx_dm) begin
                se0_cnt = se0_cnt + 1;
                @(posedge clk);
            end
            if (se0_cnt != BUS_RESET_CYCLES) begin
                $display("FAIL T11: retried SE0 length %0d want %0d",
                         se0_cnt, BUS_RESET_CYCLES);
                fails = fails + 1;
            end
            if (n < RESET_REC_CYCLES / 2 || n > RESET_REC_CYCLES + 50) begin
                $display("FAIL T11: S_REC timeout after %0d clocks (RESET_REC=%0d)",
                         n, RESET_REC_CYCLES);
                fails = fails + 1;
            end
            if (u_dev.setups != 0) begin
                $display("FAIL T11: host reached SETUP while device absent (%0d)",
                         u_dev.setups);
                fails = fails + 1;
            end
            if (any_tx) begin
                $display("FAIL T11: host sent a non-SE0 packet during SE0 wait");
                fails = fails + 1;
            end
            $display("PASS T11: S_REC no-J timeout %0d clocks -> S_RST SE0 %0d",
                     n, se0_cnt);
        end
        // line back to idle J: host must enumerate after the retried reset
        @(negedge clk);
        force_se0_line = 1'b0;
        sof_pre_setup = 1'b0;
        wait_ok(400000, "T11 recover");
        if (!ok) begin
            $display("FAIL T11 recover: enumeration did not complete");
            fails = fails + 1;
        end else begin
            @(negedge clk);
            if (typ !== 2'd1 || u_dev.addr !== 7'd1 || !u_dev.configured ||
                !sof_pre_setup) begin
                $display("FAIL T11 recover: typ=%0d addr=%0d cfg=%0d sof_pre=%b",
                         typ, u_dev.addr, u_dev.configured, sof_pre_setup);
                fails = fails + 1;
            end else begin
                $display("PASS T11 recover: enumerated after retried reset");
            end
        end

        // ==================================================== T12 K on Q_SOF_GO
        $display("=== T12 K appears exactly on Q_SOF_GO (S_REC) ===");
        @(negedge clk);
        force_ls = 1'b0;
        force_se0_line = 1'b0;
        reset_dut;
        measure_reset_se0;
        n = 0;
        while (!(u_dut.pst == 4'd1 && u_dut.qf == 3'd1) &&
               n < RESET_REC_CYCLES + 100) begin
            @(negedge clk);
            n = n + 1;
        end
        if (!(u_dut.pst == 4'd1 && u_dut.qf == 3'd1)) begin
            $display("FAIL T12: never reached S_REC/Q_SOF_GO");
            fails = fails + 1;
        end
        d0 = host_pkt_cnt;
        force_ls = 1'b1;            // K while the host is not driving
        @(posedge clk);             // race edge: S_REC->S_WAITLS, ru_start<=1
        @(negedge clk);
        if (u_dut.sie_start !== 1'b0) begin
            $display("FAIL T12: sie_start high in S_WAITLS (ru_start leaked)");
            fails = fails + 1;
        end
        t12_bad = 0;
        repeat (200) begin
            @(posedge clk);
            if (u_dut.dbg_sie !== 3'd0 || u_dut.u_sie.busy !== 1'b0)
                t12_bad = 1;
        end
        if (t12_bad) begin
            $display("FAIL T12: SIE started on K/Q_SOF_GO race (st=%0d busy=%b)",
                     u_dut.dbg_sie, u_dut.u_sie.busy);
            fails = fails + 1;
        end
        if (host_pkt_cnt != d0) begin
            $display("FAIL T12: host transmitted a packet after K in S_REC");
            fails = fails + 1;
        end
        if (u_dut.pst !== 4'd2 || conerr !== 1'b1 || dbg !== 4'd15) begin
            $display("FAIL T12: want S_WAITLS/conerr=1/dbg=15, got pst=%0d conerr=%b dbg=%0d",
                     u_dut.pst, conerr, dbg);
            fails = fails + 1;
        end else if (!t12_bad) begin
            $display("PASS T12: K on Q_SOF_GO -> S_WAITLS, SIE not started, no TX");
        end
        // back to J: S_WAITLS -> S_RST (SE0) -> re-enumerate
        force_ls = 1'b0;
        measure_reset_se0;
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T12: SE0 after S_WAITLS length %0d want %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end
        wait_ok(400000, "T12 recover");
        if (!ok) begin
            $display("FAIL T12 recover: enumeration did not complete");
            fails = fails + 1;
        end else begin
            $display("PASS T12 recover: re-enumerated after K race");
        end

        // ==================================================== T12b K on Q_SOFW
        $display("=== T12b K one tick later: S_REC && qf==Q_SOFW ===");
        @(negedge clk);
        force_ls = 1'b0;
        force_se0_line = 1'b0;
        reset_dut;
        measure_reset_se0;
        n = 0;
        while (!(u_dut.pst == 4'd1 && u_dut.qf == 3'd2) &&
               n < RESET_REC_CYCLES + 100) begin
            @(negedge clk);
            n = n + 1;
        end
        if (!(u_dut.pst == 4'd1 && u_dut.qf == 3'd2)) begin
            $display("FAIL T12b: never reached S_REC/Q_SOFW");
            fails = fails + 1;
        end
        // SOF already handed to the SIE (ru_start=1, accepted on this edge);
        // force K now so the link holds the packet (line not idle J)
        force_ls = 1'b1;
        @(posedge clk);             // sequencer S_REC -> S_WAITLS
        repeat (5) @(posedge clk);
        if (u_dut.pst !== 4'd2 || conerr !== 1'b1 || dbg !== 4'd15) begin
            $display("FAIL T12b: want S_WAITLS/conerr=1/dbg=15, got pst=%0d conerr=%b dbg=%0d",
                     u_dut.pst, conerr, dbg);
            fails = fails + 1;
        end
        if (u_dut.dbg_sie !== 3'd0 || u_dut.u_sie.busy !== 1'b0) begin
            $display("FAIL T12b: SIE not reset in S_WAITLS (st=%0d busy=%b)",
                     u_dut.dbg_sie, u_dut.u_sie.busy);
            fails = fails + 1;
        end
        d0 = host_pkt_cnt;
        p0 = u_dev.sof_count;
        // return to idle J well before the SIE TX watchdog (~16 clocks of K)
        repeat (10) @(posedge clk);
        force_ls = 1'b0;
        t12_bad = 0;
        repeat (1000) begin
            @(posedge clk);
            if (u_dut.dbg_sie !== 3'd0 || u_dut.u_sie.busy !== 1'b0)
                t12_bad = 1;
        end
        if (t12_bad) begin
            $display("FAIL T12b: SIE active in S_WAITLS after J returned");
            fails = fails + 1;
        end
        if (host_pkt_cnt != d0) begin
            $display("FAIL T12b: postponed SOF was sent in S_WAITLS (%0d TX bursts)",
                     host_pkt_cnt - d0);
            fails = fails + 1;
        end
        if (u_dev.sof_count != p0) begin
            $display("FAIL T12b: device saw SOF in S_WAITLS (+%0d)",
                     u_dev.sof_count - p0);
            fails = fails + 1;
        end
        if (u_dut.pst !== 4'd2) begin
            $display("FAIL T12b: left S_WAITLS too early (pst=%0d)", u_dut.pst);
            fails = fails + 1;
        end else if (!t12_bad && host_pkt_cnt == d0 &&
                     u_dev.sof_count == p0) begin
            $display("PASS T12b: K on Q_SOFW -> S_WAITLS, SIE reset, no postponed SOF");
        end
        // J persists: S_WAITLS -> S_RST (SE0 2000) -> re-enumerate
        measure_reset_se0;
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T12b: SE0 after S_WAITLS length %0d want %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end
        wait_ok(400000, "T12b recover");
        if (!ok) begin
            $display("FAIL T12b recover: enumeration did not complete");
            fails = fails + 1;
        end else begin
            $display("PASS T12b recover: re-enumerated after Q_SOFW race");
        end

        if (u_dev.bad_pkts != 0) begin
            $display("FAIL: device bad_pkts=%0d at end", u_dev.bad_pkts);
            fails = fails + 1;
        end
        $display("host TX bursts seen: %0d", host_pkt_cnt);
        if (host_pkt_cnt < 4) begin
            $display("FAIL: TX monitor lost packets (host_pkt_cnt=%0d)",
                     host_pkt_cnt);
            fails = fails + 1;
        end
        if (fails == 0) begin
            $display("TEST PASS");
        end else begin
            $display("TEST FAIL: %0d errors", fails);
        end
        $finish;
    end

    // global timeout
    initial begin
        #50000000;
        $display("TEST FAIL: timeout at %0t (ok=%b dbg=%0d conerr=%b)",
                 $time, ok, dbg, conerr);
        $finish;
    end

endmodule

`default_nettype wire
