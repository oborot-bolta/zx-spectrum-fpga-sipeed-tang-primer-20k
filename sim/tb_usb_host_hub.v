`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_usb_host_hub.v -- M9 G2.2 testbench: usb_host_hub + ser_hub_model.
//
//   T1  root reset (exact SE0 length), FS hub enumeration:
//       device 8/18, config 9/full, SET_ADDRESS(1), SET_CONFIGURATION,
//       GET_HUB_DESCRIPTOR, PORT_POWER(1,2), SOF keep-alive before SETUP
//   T2  downstream LS keyboard on port 1: debounce, CLEAR C_CONNECTION,
//       PORT_RESET, poll until ENABLE/C_RESET, LOW_SPEED=1, clear C_RESET/
//       C_ENABLE/C_CONNECTION, TRSTRCY, child enumeration via PRE+LS
//       (device 8/18, config 9/full, SET_ADDRESS(2), SET_CONFIGURATION,
//       SET_PROTOCOL boot, SET_REPORT LED), ok/typ=1
//   T3  reports: 'A' (key1=0x04), release, multi-key mods+keys
//   T4  NAK polling, skipped IN timeout, duplicate DATA (same toggle) not
//       published, EP1 STALL not fatal
//   T5  unplug/replug: CONNECTION=0 -> typ=0/keys released/report 0;
//       reconnect with LED STALL (non-fatal) -> re-enumerated and works
//   T6  SOF keep-alive counted on the wire during long debounce and port
//       reset phases
//   T7  direct FS keyboard at the root (root_kbd_mode=1, no hub)
//   T8  PRE monitor: every host LS packet to the child had PRE
//       (pre_pkts == child_pkts), no PRE to hub/SOF, ack speed match
//============================================================================

module tb_usb_host_hub;

    localparam integer MS_CYCLES        = 1000;
    localparam integer BUS_RESET_CYCLES = 2000;
    localparam integer RESET_REC_CYCLES = 3000;
    localparam integer ADDR_REC_CYCLES  = 300;
    localparam integer DEBOUNCE_MS      = 100;
    localparam integer PORT_RESET_MS    = 10;
    localparam integer SOF_CYCLES       = 60000;
    localparam integer POLL_MS          = 10;
    localparam integer HUB_POLL_MS      = 2;
    localparam integer CTL_RETRY_MS     = 2;
    localparam integer FRAME_GUARD_CYCLES = 27000;
    localparam integer QUARANTINE_RETRY_MS = 100;
    localparam integer QUARANTINE_TRIES    = 2;
    localparam integer MODEL_RESET_DELAY = 10 * MS_CYCLES;   // 10 ms in TB scale

    reg clk = 1'b0;
    always #8.333 clk = ~clk;              // 60 MHz

    reg rst = 1'b1;

    // ------------------------------------------------------------ DUT
    wire        host_tx_en, host_tx_dp, host_tx_dm;
    wire [1:0]  typ;
    wire        report;
    wire        kbd_on, mouse_on, game_on;
    wire        kbd_report, mouse_report;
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
    wire [5:0]  dbg_stage;

    wire        dev_tx_en, dev_tx_dp, dev_tx_dm;
    reg         port1_connected = 1'b1;
    reg         root_kbd_mode   = 1'b0;

    wire bus_dp = host_tx_en ? host_tx_dp :
                  (dev_tx_en ? dev_tx_dp : 1'b1);
    wire bus_dm = host_tx_en ? host_tx_dm :
                  (dev_tx_en ? dev_tx_dm : 1'b0);

    usb_host_hub #(
        .MS_CYCLES        (MS_CYCLES),
        .BUS_RESET_CYCLES (BUS_RESET_CYCLES),
        .RESET_REC_CYCLES (RESET_REC_CYCLES),
        .ADDR_REC_CYCLES  (ADDR_REC_CYCLES),
        .DEBOUNCE_MS      (DEBOUNCE_MS),
        .PORT_RESET_MS    (PORT_RESET_MS),
        .SOF_CYCLES       (SOF_CYCLES),
        .POLL_MS          (POLL_MS),
        .HUB_POLL_MS      (HUB_POLL_MS),
        .CTL_RETRY_MS     (CTL_RETRY_MS),
        .FRAME_GUARD_CYCLES (FRAME_GUARD_CYCLES),
        .QUARANTINE_RETRY_MS (QUARANTINE_RETRY_MS),
        .QUARANTINE_TRIES    (QUARANTINE_TRIES)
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
        .kbd_on         (kbd_on),
        .mouse_on       (mouse_on),
        .game_on        (game_on),
        .report         (report),
        .kbd_report     (kbd_report),
        .mouse_report   (mouse_report),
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
        .dbg_link       (dbg_link),
        .dbg_stage      (dbg_stage)
    );

    ser_hub_model #(.DOWNSTREAM_LS(1)) u_model (
        .clk            (clk),
        .host_tx_en     (host_tx_en),
        .host_tx_dp     (host_tx_dp),
        .host_tx_dm     (host_tx_dm),
        .dev_tx_en      (dev_tx_en),
        .dev_tx_dp      (dev_tx_dp),
        .dev_tx_dm      (dev_tx_dm),
        .port1_connected(port1_connected),
        .root_kbd_mode  (root_kbd_mode)
    );

    // ------------------------------------------------------------ monitors
    integer fails = 0;
    integer rep_cnt = 0;
    integer krep_cnt = 0;
    integer mrep_cnt = 0;
    always @(posedge clk) begin
        if (kbd_report)   krep_cnt = krep_cnt + 1;
        if (mouse_report) mrep_cnt = mrep_cnt + 1;
    end
    reg [63:0] last_rep = 64'd0;
    reg report_q = 1'b0;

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
    end

    // SOF gap / guard monitors
    integer max_sof_gap = 0;
    integer last_sof_cyc = -1;
    integer sof_prev_cnt = 0;
    integer guard_viol = 0;
    integer guard_blocks = 0;
    integer stin_dly_cycles = 0;
    integer cyc_mon = 0;
    integer cyc_gap = 0;
    always @(posedge clk) begin
        cyc_mon <= cyc_mon + 1;
        if (u_dut.cst == 4'd7) stin_dly_cycles = stin_dly_cycles + 1;
        if (u_dut.core_rst) last_sof_cyc = -1;
        else if (u_model.sof_count != sof_prev_cnt) begin
            if (u_model.sof_count < sof_prev_cnt) begin
                last_sof_cyc = -1;
            end else if (last_sof_cyc >= 0) begin
                cyc_gap = cyc_mon - last_sof_cyc;
                if (cyc_gap > max_sof_gap) max_sof_gap = cyc_gap;
            end
            last_sof_cyc = cyc_mon;
        end
        sof_prev_cnt <= u_model.sof_count;
        if (u_dut.sof_enable && !u_dut.sof_pend) begin
            if (((SOF_CYCLES - u_dut.sof_cnt) <= (FRAME_GUARD_CYCLES + 1)) &&
                u_dut.arb_st == 2'd0 && !u_dut.sie_start &&
                (u_dut.p_req || u_dut.c_req))
                guard_blocks = guard_blocks + 1;
            if (((SOF_CYCLES - u_dut.sof_cnt) <= FRAME_GUARD_CYCLES) &&
                u_dut.sie_start && (u_dut.arb_kind != 2'd3))
                guard_viol = guard_viol + 1;
        end
    end

    // SOF abort monitor: every granted SOF must finish (sie_done) before an
    // rst_abort/txn_rst; a timeout must never truncate the SOF packet.
    integer sof_grant_cnt = 0;
    integer sof_abort_err = 0;
    integer sof_pending = 0;
    always @(posedge clk) begin
        if (u_dut.core_rst) begin
            sof_pending <= 1'b0;
        end else if (u_dut.s_gnt && (u_dut.arb_owner == 2'd0)) begin
            sof_grant_cnt = sof_grant_cnt + 1;
            if (u_dut.rst_abort) begin
                sof_abort_err = sof_abort_err + 1;
                sof_pending <= 1'b0;
            end else begin
                sof_pending <= 1'b1;
            end
        end else if (sof_pending) begin
            if (u_dut.rst_abort) begin
                sof_abort_err = sof_abort_err + 1;
                sof_pending <= 1'b0;
            end else if (u_dut.sie_done && (u_dut.arb_owner == 2'd0) &&
                         (u_dut.arb_st == 2'd2)) begin
                sof_pending <= 1'b0;
            end
        end
    end

    // sticky flag: port 1 quarantine retry was used
    integer q_retry_seen = 0;
    always @(posedge clk) begin
        if (u_dut.port_q_tries[0] != 4'd0)
            q_retry_seen = 1;
    end

    // TB-owned counters independent of model counters (model clears on SE0)
    integer host_se0_episodes = 0;
    integer host_se0_len = 0;
    reg     host_se0_active = 1'b0;
    always @(posedge clk) begin
        if (host_tx_en && !host_tx_dp && !host_tx_dm) begin
            host_se0_len = host_se0_len + 1;
            if (!host_se0_active && host_se0_len > 100) begin
                host_se0_active  = 1'b1;
                host_se0_episodes = host_se0_episodes + 1;
            end
        end else begin
            host_se0_active = 1'b0;
            host_se0_len = 0;
        end
    end
    integer setrst_ack_p1 = 0;
    integer setrst_ack_p2 = 0;
    always @(posedge clk) begin
        if (u_dut.pst == 6'd28 && u_dut.c_ok) begin
            if (u_dut.cur_port == 2'd0) setrst_ack_p1 = setrst_ack_p1 + 1;
            if (u_dut.cur_port == 2'd1) setrst_ack_p2 = setrst_ack_p2 + 1;
        end
    end
    // P_ESCD drain witness: in-flight real transaction must complete before SE0.
    integer escd_busy_seen = 0;
    integer escd_done_seen = 0;
    integer escd_grant_err = 0;
    integer escd_abort_err = 0;
    always @(posedge clk) begin
        if (u_dut.pst == 6'd56) begin
            if (u_dut.arb_st != 2'd0 || u_dut.s_gnt) escd_busy_seen = 1;
            if (u_dut.s_gnt || u_dut.sie_start) escd_grant_err = 1;
            if (u_dut.rst_abort) escd_abort_err = 1;
            if (u_dut.sie_done && u_dut.arb_owner == 2'd0 &&
                u_dut.arb_st == 2'd2 && u_dut.sie_result == 2'd0)
                escd_done_seen = 1;
        end
    end

    // directed model check (FS->LS routing, CS_SOUT length)
    reg  rm_oe = 1'b0, rm_dp = 1'b0, rm_dm = 1'b0;
    wire rm_dev_en, rm_dev_dp, rm_dev_dm;
    integer rm_tx_count = 0;
    reg rm_dev_en_q = 1'b0;
    always @(posedge clk) begin
        rm_dev_en_q <= rm_dev_en;
        if (rm_dev_en && !rm_dev_en_q) rm_tx_count = rm_tx_count + 1;
    end
    ser_hub_model #(.DOWNSTREAM_LS(1)) u_route_model (
        .clk            (clk),
        .host_tx_en     (rm_oe),
        .host_tx_dp     (rm_dp),
        .host_tx_dm     (rm_dm),
        .dev_tx_en      (rm_dev_en),
        .dev_tx_dp      (rm_dev_dp),
        .dev_tx_dm      (rm_dev_dm),
        .port1_connected(1'b1),
        .root_kbd_mode  (1'b0)
    );

    // SE0 reset length monitor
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

    // debounce / reset phase SOF monitors (pst values from usb_host_hub)
    localparam [5:0] PS_DEBOUNCE = 6'd24;
    localparam [5:0] PS_CLR16W   = 6'd27;
    localparam [5:0] PS_ISOW     = 6'd50;
    integer deb_cycles;
    integer deb_sof_delta;
    integer deb_max_cycles;
    integer deb_count;
    integer rst_cycles;
    integer rst_sof_delta;
    integer rst_max_cycles;
    integer rst_count;
    reg [5:0] pst_q = 6'd0;
    integer deb_start_cyc, deb_start_sof, rst_start_sof;
    integer cyc = 0;
    reg sof_active = 1'b0;

    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (!sof_active) begin
            if (u_dut.pst == PS_DEBOUNCE && pst_q != PS_DEBOUNCE) begin
                deb_start_cyc = cyc;
                deb_start_sof = u_model.sof_count;
                deb_count = deb_count + 1;
            end
            if (pst_q == PS_DEBOUNCE && u_dut.pst != PS_DEBOUNCE) begin
                if ((cyc - deb_start_cyc) > (deb_cycles + 0) ||
                    deb_cycles == 0) begin
                    deb_cycles     = cyc - deb_start_cyc;
                    deb_sof_delta  = u_model.sof_count - deb_start_sof;
                end
                if ((cyc - deb_start_cyc) > deb_max_cycles)
                    deb_max_cycles = cyc - deb_start_cyc;
            end
            if (u_dut.pst == PS_CLR16W && pst_q != PS_CLR16W) begin
                if (rst_cycles == 0) rst_start_sof = u_model.sof_count;
            end
            if (pst_q == PS_ISOW && u_dut.pst != PS_ISOW) begin
                // capture at end of isolate/clear: use port reset phase span
            end
        end
        pst_q <= u_dut.pst;
    end

    // SOF during port-reset sequence: count between first entry into
    // P_CLR16W and entry into P_TRSTRCY (both in sequencer)
    localparam [5:0] PS_TRSTRCY = 6'd35;
    integer prst_in = 0;
    integer prst_start_sof;
    integer prst_sof_delta;
    integer prst_cycles;
    integer prst_start_cyc;
    integer prst_max_cycles;
    always @(posedge clk) begin
        if (u_dut.pst == PS_CLR16W && pst_q != PS_CLR16W && prst_in == 0) begin
            prst_in = 1;
            prst_start_sof = u_model.sof_count;
            prst_start_cyc = cyc;
        end
        if (u_dut.pst == PS_TRSTRCY && pst_q != PS_TRSTRCY && prst_in == 1) begin
            prst_in = 0;
            prst_cycles    = cyc - prst_start_cyc;
            prst_sof_delta = u_model.sof_count - prst_start_sof;
            if (prst_cycles > prst_max_cycles) prst_max_cycles = prst_cycles;
        end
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

    task wait_typ1;
        input integer maxc;
        input [255:0] name;
        integer n;
        begin
            n = 0;
            while (!(typ === 2'd1 && ok) && n < maxc) begin
                @(posedge clk);
                n = n + 1;
            end
            if (!(typ === 2'd1 && ok)) begin
                $display("FAIL %0s: timeout waiting typ=1/ok (typ=%0d ok=%b conerr=%b dbg=%0d stage=%0d pst=%0d iso=%b phd=%b mrst=%b men=%b mchg=%b%b%b addr=%0d cfg=%b)",
                         name, typ, ok, conerr, dbg, dbg_stage, u_dut.pst,
                         u_dut.port_isolated[0], u_dut.port_have_dev[0],
                         u_model.port_reset[1], u_model.port_enable[1],
                         u_model.change_conn[1], u_model.change_enable[1],
                         u_model.change_reset[1], u_model.d_addr[1], u_model.d_cfg_on[1]);
                fails = fails + 1;
            end
        end
    endtask

    task wait_typ0;
        input integer maxc;
        input [255:0] name;
        integer n;
        begin
            n = 0;
            while (!(typ === 2'd0) && n < maxc) begin
                @(posedge clk);
                n = n + 1;
            end
            if (typ !== 2'd0) begin
                $display("FAIL %0s: timeout waiting typ=0 (typ=%0d ok=%b stage=%0d)",
                         name, typ, ok, dbg_stage);
                fails = fails + 1;
            end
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

    task expect_no_report_for;
        input integer ncyc;
        input [255:0] name;
        integer r0, n;
        begin
            r0 = rep_cnt;
            for (n = 0; n < ncyc; n = n + 1) @(posedge clk);
            if (rep_cnt != r0) begin
                $display("FAIL %0s: unexpected report pulse (%0d)",
                         name, rep_cnt - r0);
                fails = fails + 1;
            end else begin
                $display("PASS %0s: no report pulse", name);
            end
        end
    endtask

    function [7:0] setup_req;
        input [63:0] s;
        begin setup_req = s[15:8]; end
    endfunction
    function [7:0] setup_bm;
        input [63:0] s;
        begin setup_bm = s[7:0]; end
    endfunction
    function [15:0] setup_wval;
        input [63:0] s;
        begin setup_wval = s[31:16]; end
    endfunction
    function [7:0] setup_widx_lo;
        input [63:0] s;
        begin setup_widx_lo = s[39:32]; end
    endfunction
    function [15:0] setup_wlen;
        input [63:0] s;
        begin setup_wlen = s[63:48]; end
    endfunction

    task find_setup_root;
        input [63:0] match_req;    // match on bRequest (and bm if nonzero?)
        input [7:0]  req;
        input [7:0]  bm_or_zero;
        input [255:0] name;
        integer i, hits;
        begin
            hits = 0;
            for (i = 0; i < u_model.root_setups && i < 16; i = i + 1) begin
                if (u_model.root_setup_log[i][15:8] == req &&
                    (bm_or_zero == 8'd0 ||
                     u_model.root_setup_log[i][7:0] == bm_or_zero))
                    hits = hits + 1;
            end
            if (hits == 0) begin
                $display("FAIL %0s: root setup req=%02x bm=%02x not seen (setups=%0d)",
                         name, req, bm_or_zero, u_model.root_setups);
                fails = fails + 1;
            end else begin
                $display("PASS %0s: root setup req=%02x bm=%02x seen %0d time(s)",
                         name, req, bm_or_zero, hits);
            end
        end
    endtask

    task find_setup_child;
        input [7:0]  req;
        input [7:0]  bm_or_zero;
        input [255:0] name;
        integer i, hits;
        begin
            hits = 0;
            for (i = 0; i < u_model.child_setups && i < 16; i = i + 1) begin
                if (u_model.child_setup_log[i][15:8] == req &&
                    (bm_or_zero == 8'd0 ||
                     u_model.child_setup_log[i][7:0] == bm_or_zero))
                    hits = hits + 1;
            end
            if (hits == 0) begin
                $display("FAIL %0s: child setup req=%02x bm=%02x not seen (setups=%0d)",
                         name, req, bm_or_zero, u_model.child_setups);
                fails = fails + 1;
            end else begin
                $display("PASS %0s: child setup req=%02x bm=%02x seen %0d time(s)",
                         name, req, bm_or_zero, hits);
            end
        end
    endtask

    task set_model_cfg;
        input [7:0] mps;
        input [7:0] cfglen;
        input [2:0] scen;
        input [2:0] nports;
        begin
            u_model.root_mps_cfg = mps;
            u_model.root_cfg_len = cfglen;
            u_model.cfg_scenario = scen;
            u_model.hub_nports_cfg = nports;
            u_model.cfg_binterval = 8'd10;
        end
    endtask

    task reset_and_sync;
        begin
            reset_dut;
            measure_reset_se0;
        end
    endtask

    task wait_ok_only;
        input integer maxc;
        input [255:0] name;
        integer w;
        begin
            w = 0;
            while (!ok && w < maxc) begin
                @(posedge clk);
                w = w + 1;
            end
            if (!ok) begin
                $display("FAIL %0s: timeout waiting ok (typ=%0d conerr=%b dbg=%0d stage=%0d)",
                         name, typ, conerr, dbg, dbg_stage);
                fails = fails + 1;
            end
        end
    endtask

    integer rep_cfg_idx, rep_req_idx, rep_req_hits, rep_any_hits, rep_req_bad;
    task scan_hid_rep_req;
        input integer c;
        input [7:0] want_if;
        integer w, lim;
        reg [63:0] e;
        begin
            rep_cfg_idx = -1;
            rep_req_idx = -1;
            rep_req_hits = 0;
            rep_any_hits = 0;
            rep_req_bad = 0;
            lim = u_model.ctx_setups[c];
            if (lim > 64) lim = 64;
            for (w = 0; w < lim; w = w + 1) begin
                e = u_model.ctx_setup_log[c*64 + w];
                if (e[15:0] == 16'h0900)
                    rep_cfg_idx = w;
                if (e[31:16] == 16'h2200) begin
                    rep_any_hits = rep_any_hits + 1;
                    if (e[15:0] == 16'h0681 &&
                        e[47:32] === {8'h00, want_if}) begin
                        rep_req_hits = rep_req_hits + 1;
                        if (rep_req_idx < 0) rep_req_idx = w;
                        if (e[63:48] !== 16'd6)
                            rep_req_bad = 1;
                    end
                end
            end
        end
    endtask

    integer cnt_tmp;
    task count_root_req;
        input [7:0] req;
        input [7:0] bm;
        integer w, lim;
        begin
            cnt_tmp = 0;
            lim = (u_model.root_setups > 64) ? 64 : u_model.root_setups;
            for (w = 0; w < lim; w = w + 1)
                if (u_model.root_setup_log[w][15:8] == req &&
                    u_model.root_setup_log[w][7:0] == bm)
                    cnt_tmp = cnt_tmp + 1;
        end
    endtask

    integer cnt_tmp2;
    task count_child_req;
        input [7:0] req;
        input [7:0] bm;
        integer w, lim;
        begin
            cnt_tmp2 = 0;
            lim = (u_model.child_setups > 64) ? 16 : u_model.child_setups;
            for (w = 0; w < lim; w = w + 1)
                if (u_model.child_setup_log[w][15:8] == req &&
                    u_model.child_setup_log[w][7:0] == bm)
                    cnt_tmp2 = cnt_tmp2 + 1;
        end
    endtask

    integer wlen_hits;
    task scan_setup_wlen;
        input integer child;
        input [7:0] req;
        input [7:0] bm;
        input [15:0] want_wlen;
        integer w, lim;
        begin
            wlen_hits = 0;
            lim = child ? u_model.child_setups : u_model.root_setups;
            if (lim > 64) lim = 64;
            for (w = 0; w < lim; w = w + 1) begin
                if (child) begin
                    if (u_model.child_setup_log[w][15:8] == req &&
                        u_model.child_setup_log[w][7:0] == bm &&
                        u_model.child_setup_log[w][63:48] == want_wlen)
                        wlen_hits = wlen_hits + 1;
                end else begin
                    if (u_model.root_setup_log[w][15:8] == req &&
                        u_model.root_setup_log[w][7:0] == bm &&
                        u_model.root_setup_log[w][63:48] == want_wlen)
                        wlen_hits = wlen_hits + 1;
                end
            end
        end
    endtask

    // directed bit-level FS packet driver for u_route_model
    function [4:0] crc5_tb;
        input [10:0] v;
        integer w;
        reg [4:0] r;
        reg fb;
        begin
            r = 5'b11111;
            for (w = 0; w < 11; w = w + 1) begin
                fb = r[0] ^ v[w];
                r  = {1'b0, r[4:1]};
                if (fb) r = r ^ 5'b10100;
            end
            crc5_tb = ~r;
        end
    endfunction

    function [15:0] crc16_tb;
        input [127:0] data;
        input [7:0]   nbytes;
        integer w, k;
        reg [15:0] r;
        reg [7:0] by;
        begin
            r = 16'hFFFF;
            for (w = 0; w < 16; w = w + 1) begin
                if (w < nbytes) begin
                    by = data[8*w +: 8];
                    for (k = 0; k < 8; k = k + 1)
                        r = (r[0] ^ by[k]) ? ((r >> 1) ^ 16'hA001) : (r >> 1);
                end
            end
            crc16_tb = ~r;
        end
    endfunction

    reg [7:0]  rm_bytes [0:63];
    reg        rm_bits  [0:1023];
    integer    rm_nbits;
    task rm_build;
        input integer nbytes;
        integer w, bb, nb, ones;
        reg [7:0] by;
        reg raw;
        begin
            nb = 0; ones = 0;
            for (w = 0; w < 8; w = w + 1) begin
                rm_bits[nb] = (w == 7) ? 1'b1 : 1'b0;
                nb = nb + 1;
            end
            for (w = 0; w < nbytes; w = w + 1) begin
                by = rm_bytes[w];
                for (bb = 0; bb < 8; bb = bb + 1) begin
                    raw = by[bb];
                    if (ones == 6) begin
                        rm_bits[nb] = 1'b0;
                        nb = nb + 1;
                        ones = 0;
                    end
                    rm_bits[nb] = raw;
                    nb = nb + 1;
                    ones = raw ? (ones + 1) : 0;
                end
            end
            if (ones == 6) begin
                rm_bits[nb] = 1'b0;
                nb = nb + 1;
            end
            rm_nbits = nb;
        end
    endtask

    task rm_drive;
        integer w;
        reg lk;
        begin
            lk = 1'b0;
            rm_oe = 1'b1;
            rm_dp = 1'b1; rm_dm = 1'b0;
            repeat (6) @(posedge clk);
            for (w = 0; w < rm_nbits; w = w + 1) begin
                if (!rm_bits[w]) lk = ~lk;
                @(negedge clk);
                rm_dp = ~lk; rm_dm = lk;
                repeat (5) @(posedge clk);
            end
            @(negedge clk); rm_dp = 1'b0; rm_dm = 1'b0;
            repeat (10) @(posedge clk);
            lk = 1'b0;
            @(negedge clk); rm_dp = 1'b1; rm_dm = 1'b0;
            repeat (5) @(posedge clk);
            @(negedge clk); rm_oe = 1'b0; rm_dp = 1'b0; rm_dm = 1'b0;
            repeat (25) @(posedge clk);
        end
    endtask

    task rm_send_token;
        input [3:0] pid;
        input [10:0] field;
        reg [4:0] c5;
        begin
            c5 = crc5_tb(field);
            rm_bytes[0] = {~pid, pid};
            rm_bytes[1] = field[7:0];
            rm_bytes[2] = {c5, field[10:8]};
            rm_build(3);
            rm_drive;
        end
    endtask

    task rm_drive_ls;
        integer w;
        reg lk;
        reg raw;
        reg [7:0] pidb;
        begin
            pidb = 8'h3C;
            lk = 1'b0;
            rm_oe = 1'b1;
            rm_dp = 1'b1; rm_dm = 1'b0;
            repeat (6) @(posedge clk);
            // FS PRE: SYNC 0x80 + PID 0x3C, 5 clocks/bit
            for (w = 0; w < 16; w = w + 1) begin
                raw = (w < 8) ? ((w == 7) ? 1'b1 : 1'b0) : pidb[w - 8];
                if (!raw) lk = ~lk;
                @(negedge clk);
                rm_dp = ~lk; rm_dm = lk;
                repeat (5) @(posedge clk);
            end
            // J for 20 clocks, then LS SYNC/PID/bytes at 40 clocks/bit
            lk = 1'b0;
            @(negedge clk); rm_dp = 1'b1; rm_dm = 1'b0;
            repeat (20) @(posedge clk);
            for (w = 0; w < rm_nbits; w = w + 1) begin
                if (!rm_bits[w]) lk = ~lk;
                @(negedge clk);
                rm_dp = ~lk; rm_dm = lk;
                repeat (40) @(posedge clk);
            end
            @(negedge clk); rm_dp = 1'b0; rm_dm = 1'b0;
            repeat (80) @(posedge clk);
            lk = 1'b0;
            @(negedge clk); rm_dp = 1'b1; rm_dm = 1'b0;
            repeat (40) @(posedge clk);
            @(negedge clk); rm_oe = 1'b0; rm_dp = 1'b0; rm_dm = 1'b0;
            repeat (25) @(posedge clk);
        end
    endtask

    task rm_send_token_ls;
        input [3:0] pid;
        input [10:0] field;
        reg [4:0] c5;
        begin
            c5 = crc5_tb(field);
            rm_bytes[0] = {~pid, pid};
            rm_bytes[1] = field[7:0];
            rm_bytes[2] = {c5, field[10:8]};
            rm_build(3);
            rm_drive_ls;
        end
    endtask

    task rm_send_data;
        input [3:0] pid;
        input [7:0] pay0;
        input integer len;
        reg [15:0] c16;
        begin
            rm_bytes[0] = {~pid, pid};
            if (len > 0) rm_bytes[1] = pay0;
            c16 = crc16_tb({120'd0, pay0}, len[7:0]);
            rm_bytes[1 + len] = c16[7:0];
            rm_bytes[2 + len] = c16[15:8];
            rm_build(len + 3);
            rm_drive;
        end
    endtask

    integer n, p0, d0, r0, s0, k;
    integer i2, found, pp_cnt, rel_seen;
    integer t0, t1, resets0, poll1_0, poll2_0, badflag, rtim0;
    integer resets_iso, child0, sof0, sof_grant0;
    integer child_after, addr2_0;
    integer se0_base, setrst_base;
    reg [7:0] pp_idx [0:3];
    reg [63:0] exp_su;
    integer child_setups_at_t2;
    initial begin
        deb_cycles = 0; deb_sof_delta = 0; deb_max_cycles = 0; deb_count = 0;
        prst_cycles = 0; prst_sof_delta = 0; prst_max_cycles = 0;
        rst = 1'b1;
        root_kbd_mode = 1'b0;
        port1_connected = 1'b1;
        repeat (10) @(posedge clk);
        u_model.root_mps_cfg = 8'd8;
        u_model.root_cfg_len = 8'd25;
        u_model.cfg_binterval = 8'd10;
        u_model.cfg_scenario = 3'd0;
        u_model.hub_nports_cfg = 3'd2;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        @(negedge clk);
        rst = 1'b0;

        // ==================================================== T1 root reset + hub enum
        $display("=== T1 root reset + hub enumeration ===");
        measure_reset_se0;
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T1: SE0 length %0d want exactly %0d",
                     se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end else begin
            $display("PASS T1: root SE0 reset %0d clocks", se0_cnt);
        end
        n = 0;
        while (!ok && n < 200000) begin
            @(posedge clk);
            n = n + 1;
        end
        if (!ok) begin
            $display("FAIL T1: hub did not reach ok (dbg=%0d stage=%0d conerr=%b pst=%0d)",
                     dbg, dbg_stage, conerr, u_dut.pst);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            if (u_model.d_addr[0] !== 7'd1)
                begin $display("FAIL T1: root hub addr=%0d want 1", u_model.d_addr[0]); fails = fails + 1; end
            if (u_model.d_cfg[0] !== 1'b1 || u_model.d_cfg_on[0] !== 1'b1)
                begin $display("FAIL T1: root hub not configured"); fails = fails + 1; end
            if (u_model.d_proto_seen[0] !== 1'b0)
                begin $display("FAIL T1: hub got SET_PROTOCOL?"); fails = fails + 1; end
            if (!u_model.port_powered[1] || !u_model.port_powered[2])
                begin $display("FAIL T1: ports not powered p1=%b p2=%b",
                               u_model.port_powered[1], u_model.port_powered[2]); fails = fails + 1; end
            $display("PASS T1: hub enumerated ok (addr=1 cfg=1 ports powered, SOFs=%0d setups=%0d)",
                     u_model.sof_count, u_model.root_setups);
            find_setup_root(64'd0, 8'h06, 8'h80, "T1 GET_DESCRIPTOR");
            find_setup_root(64'd0, 8'h05, 8'h00, "T1 SET_ADDRESS");
            find_setup_root(64'd0, 8'h09, 8'h00, "T1 SET_CONFIGURATION");
            find_setup_root(64'd0, 8'h06, 8'hA0, "T1 GET_HUB_DESCRIPTOR");
            find_setup_root(64'd0, 8'h03, 8'h23, "T1 SET_FEATURE PORT_POWER");
            if (u_model.bad_pkts != 0)
                begin $display("FAIL T1: model bad_pkts=%0d", u_model.bad_pkts); fails = fails + 1; end
        end

        // ==================================================== T2 child LS keyboard
        $display("=== T2 downstream LS keyboard enumeration ===");
        wait_typ1(1200000, "T2");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_model.d_addr[1] !== 7'd2)
                begin $display("FAIL T2: child addr=%0d want 2", u_model.d_addr[1]); fails = fails + 1; end
            if (u_model.d_cfg[1] !== 1'b1 || u_model.d_cfg_on[1] !== 1'b1)
                begin $display("FAIL T2: child not configured"); fails = fails + 1; end
            if (!u_model.d_proto_seen[1] || u_model.d_proto[1] !== 8'h00)
                begin $display("FAIL T2: SET_PROTOCOL(0) not seen (%b/%02x)",
                               u_model.d_proto_seen[1], u_model.d_proto[1]); fails = fails + 1; end
            if (!u_model.d_led_seen[1] || u_model.d_led[1] !== 8'h01)
                begin $display("FAIL T2: LED not seen (%b/%02x)",
                               u_model.d_led_seen[1], u_model.d_led[1]); fails = fails + 1; end
            if (!u_model.port_low_speed[1] || !u_model.port_enable[1])
                begin $display("FAIL T2: port1 low_speed=%b enable=%b",
                               u_model.port_low_speed[1], u_model.port_enable[1]); fails = fails + 1; end
            if (u_model.change_conn[1] || u_model.change_enable[1] || u_model.change_reset[1])
                begin $display("FAIL T2: change bits not cleared conn=%b en=%b rst=%b",
                               u_model.change_conn[1], u_model.change_enable[1],
                               u_model.change_reset[1]); fails = fails + 1; end
            if (u_model.bad_pkts != 0)
                begin $display("FAIL T2: model bad_pkts=%0d", u_model.bad_pkts); fails = fails + 1; end
            if (u_model.child_setups < 8)
                begin $display("FAIL T2: child setups=%0d want >=8", u_model.child_setups); fails = fails + 1; end
            else begin
                $display("PASS T2: child enumerated typ=%0d ok=%b addr=2 cfg=1 proto=0 led=1 low_speed=1 setups=%0d",
                         typ, ok, u_model.child_setups);
            end
            find_setup_child(8'h05, 8'h00, "T2 child SET_ADDRESS");
            find_setup_child(8'h09, 8'h00, "T2 child SET_CONFIGURATION");
            find_setup_child(8'h0B, 8'h21, "T2 child SET_PROTOCOL");
            find_setup_child(8'h09, 8'h21, "T2 child SET_REPORT LED");
            if (u_dut.slot_period[0] !== 8'd10) begin
                $display("FAIL T2: bInterval not applied (period=%0d want 10)",
                         u_dut.slot_period[0]);
                fails = fails + 1;
            end else begin
                $display("PASS T2: bInterval=10 saved, slot_period=%0d ms",
                         u_dut.slot_period[0]);
            end
            if (deb_cycles < DEBOUNCE_MS * MS_CYCLES - MS_CYCLES) begin
                $display("FAIL T2: debounce too short (%0d clocks, want >= %0d)",
                         deb_cycles, DEBOUNCE_MS * MS_CYCLES - MS_CYCLES);
                fails = fails + 1;
            end else begin
                $display("PASS T2: debounce %0d clocks (>= %0d), SOF delta=%0d",
                         deb_cycles, DEBOUNCE_MS * MS_CYCLES - MS_CYCLES,
                         deb_sof_delta);
            end
            child_setups_at_t2 = u_model.child_setups;
        end
`ifdef MUT_STOP
        if (fails != 0) begin
            $display("TEST FAIL: %0d errors", fails);
            $finish;
        end
`endif

        // ==================================================== T3 reports
        $display("=== T3 child keyboard reports ===");
        u_model.queue_child(64'h0000_0000_0004_0000);   // 'a' key1=0x04
        expect_report(64'h0000_0000_0004_0000, 8'h00,
                      8'h04, 8'h00, 8'h00, 8'h00, "T3 key a", 80000);

        u_model.queue_child(64'd0);
        expect_report(64'd0, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00,
                      "T3 release", 80000);

        u_model.queue_child(64'h0000_0706_0504_0002);   // mods=02 keys 04..07
        expect_report(64'h0000_0706_0504_0002, 8'h02,
                      8'h04, 8'h05, 8'h06, 8'h07, "T3 multi-key", 80000);
`ifdef MUT_STOP
        if (fails != 0) begin
            $display("TEST FAIL: %0d errors", fails);
            $finish;
        end
`endif

        // ==================================================== T4 NAK/skip/dup/STALL
        $display("=== T4 NAK polling, skipped IN, duplicate DATA, STALL ===");
        wait_typ1(1000, "T4 start");
        // NAK polling: drain queue, wait for >=2 NAKs with no report
        r0 = rep_cnt;
        n  = 0;
        k  = u_model.ep1_naks[1];
        while (u_model.ep1_naks[1] < k + 2 && n < 200000) begin
            @(posedge clk);
            n = n + 1;
        end
        if (u_model.ep1_naks[1] < k + 2) begin
            $display("FAIL T4: host polled EP1 with NAK only %0d times", u_model.ep1_naks[1] - k);
            fails = fails + 1;
        end
        if (rep_cnt != r0) begin
            $display("FAIL T4: report emitted during NAK polling");
            fails = fails + 1;
        end
        if (typ !== 2'd1 || !ok) begin
            $display("FAIL T4: host left typ=1/ok during NAK polling (typ=%0d ok=%b)", typ, ok);
            fails = fails + 1;
        end else begin
            $display("PASS T4: %0d NAK polls, no report, host stays ok/typ=1",
                     u_model.ep1_naks[1] - k);
        end

        // skipped IN: device ignores one poll -> SIE timeout, host stays alive
        @(negedge clk);
        u_model.skip_next_in[1] = 1'b1;
        n = 0;
        while (u_model.skip_next_in[1] && n < 200000) begin
            @(posedge clk);
            n = n + 1;
        end
        if (u_model.skip_next_in[1]) begin
            $display("FAIL T4: host never polled EP1 to hit skipped IN");
            fails = fails + 1;
        end
        // wait for the LS timeout to finish and a next poll
        repeat (30000) @(posedge clk);
        if (typ !== 2'd1 || !ok || conerr) begin
            $display("FAIL T4: host left run after skipped IN (typ=%0d ok=%b conerr=%b)",
                     typ, ok, conerr);
            fails = fails + 1;
        end else begin
            $display("PASS T4: skipped IN timeout handled, host still RUN");
        end
        u_model.queue_child(64'h0000_0000_0006_0000);
        expect_report(64'h0000_0000_0006_0000, 8'h00,
                      8'h06, 8'h00, 8'h00, 8'h00, "T4 report after skip", 80000);

        // duplicate DATA (same old toggle) must NOT be published
        @(negedge clk);
        r0 = rep_cnt;
        u_model.inject_dup[1] = 1'b1;
        n = 0;
        while ((u_model.inject_dup[1] || u_model.dup_await[1]) && n < 150000) begin
            @(posedge clk);
            n = n + 1;
        end
        if (u_model.inject_dup[1] || u_model.dup_await[1]) begin
            $display("FAIL T4: duplicate DATA injection not consumed");
            fails = fails + 1;
        end
        // give the host a full poll cycle after the duplicate
        repeat (30000) @(posedge clk);
        if (rep_cnt != r0) begin
            $display("FAIL T4: duplicate DATA was published (%0d pulses)", rep_cnt - r0);
            fails = fails + 1;
        end else begin
            $display("PASS T4: duplicate DATA (old toggle) not published");
        end
`ifdef MUT_STOP
        if (fails != 0) begin
            $display("TEST FAIL: %0d errors", fails);
            $finish;
        end
`endif
        // next real report must use the expected (flipped) toggle and publish
        u_model.queue_child(64'h0000_0000_0007_0000);
        expect_report(64'h0000_0000_0007_0000, 8'h00,
                      8'h07, 8'h00, 8'h00, 8'h00, "T4 report after duplicate", 80000);

        // EP1 STALL: not fatal
        @(negedge clk);
        r0 = rep_cnt;
        p0 = u_model.ep1_polls[1];
        u_model.stall_ep1[1] = 1'b1;
        n = 0;
        while (u_model.ep1_polls[1] == p0 && n < 150000) begin
            @(posedge clk);
            n = n + 1;
        end
        @(negedge clk);
        u_model.stall_ep1[1] = 1'b0;
        repeat (200) @(posedge clk);
        if (typ !== 2'd1 || !ok || conerr) begin
            $display("FAIL T4: host left run after EP1 STALL (typ=%0d ok=%b conerr=%b)",
                     typ, ok, conerr);
            fails = fails + 1;
        end else if (u_model.ep1_polls[1] == p0) begin
            $display("FAIL T4: host never polled EP1 to hit STALL");
            fails = fails + 1;
        end else if (rep_cnt != r0) begin
            $display("FAIL T4: STALL produced a report");
            fails = fails + 1;
        end else begin
            $display("PASS T4: EP1 STALL non-fatal");
        end
        u_model.queue_child(64'h0000_0000_0008_0000);
        expect_report(64'h0000_0000_0008_0000, 8'h00,
                      8'h08, 8'h00, 8'h00, 8'h00, "T4 report after STALL", 80000);

        // ==================================================== T8 PRE monitor
        $display("=== T8 PRE/PID/speed monitor (hub LS child) ===");
        @(negedge clk);
        if (u_model.pre_to_hub != 0) begin
            $display("FAIL T8: PRE seen on hub packet(s) (%0d)", u_model.pre_to_hub);
            fails = fails + 1;
        end
        if (u_model.pre_sof_err != 0) begin
            $display("FAIL T8: PRE seen on SOF (%0d)", u_model.pre_sof_err);
            fails = fails + 1;
        end
        if (u_model.ack_speed_err != 0) begin
            $display("FAIL T8: host ACK speed mismatch (%0d)", u_model.ack_speed_err);
            fails = fails + 1;
        end
        if (u_model.pre_pkts != u_model.child_pkts) begin
            $display("FAIL T8: LS packets with PRE=%0d != child packets=%0d",
                     u_model.pre_pkts, u_model.child_pkts);
            fails = fails + 1;
        end
        if (u_model.child_pkts < 20 || u_model.hub_pkts < 20 || u_model.fs_pkts < 20)
            begin $display("FAIL T8: packet counters too small pre=%0d child=%0d hub=%0d fs=%0d",
                           u_model.pre_pkts, u_model.child_pkts,
                           u_model.hub_pkts, u_model.fs_pkts); fails = fails + 1; end
        else
            $display("PASS T8: pre=%0d == child=%0d, hub=%0d, fs=%0d, pre_to_hub=0, pre_sof=0, ack_speed_err=0",
                     u_model.pre_pkts, u_model.child_pkts,
                     u_model.hub_pkts, u_model.fs_pkts);

        // ==================================================== T5 unplug/replug
        $display("=== T5 unplug -> release, replug with LED STALL -> re-enum ===");
        @(negedge clk);
        r0 = rep_cnt;
        port1_connected = 1'b0;
        wait_typ0(120000, "T5 unplug");
        if (typ === 2'd0) begin
            if (rep_cnt == r0) begin
                $display("FAIL T5: no release report on unplug");
                fails = fails + 1;
            end else if (last_rep !== 64'd0 || key_modifiers !== 8'd0 ||
                         key1 !== 8'd0 || key4 !== 8'd0) begin
                $display("FAIL T5: unplug did not release keys (rep=%016x mods=%02x k1=%02x)",
                         last_rep, key_modifiers, key1);
                fails = fails + 1;
            end else begin
                $display("PASS T5: unplug released keys/report, typ=0");
            end
            // wait for C_PORT_CONNECTION to be cleared by host
            n = 0;
            while (u_model.change_conn[1] && n < 120000) begin
                @(posedge clk);
                n = n + 1;
            end
            if (u_model.change_conn[1]) begin
                $display("FAIL T5: C_PORT_CONNECTION not cleared after unplug");
                fails = fails + 1;
            end else begin
                $display("PASS T5: C_PORT_CONNECTION cleared after unplug");
            end
        end
        // replug with LED STALL: SET_REPORT returns STALL -> non-fatal
        @(negedge clk);
        u_model.stall_led[1] = 1'b1;
        child_setups_at_t2 = u_model.child_setups;
        port1_connected = 1'b1;
        wait_typ1(1500000, "T5 replug");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1])
                begin $display("FAIL T5 replug: child addr=%0d cfg=%b",
                               u_model.d_addr[1], u_model.d_cfg_on[1]); fails = fails + 1; end
            if (!u_model.port_low_speed[1] || !u_model.port_enable[1])
                begin $display("FAIL T5 replug: low_speed=%b enable=%b",
                               u_model.port_low_speed[1], u_model.port_enable[1]); fails = fails + 1; end
            if (u_model.d_led_seen[1] !== 1'b0)
                begin $display("FAIL T5 replug: LED seen despite stall_led"); fails = fails + 1; end
            if (!u_model.d_proto_seen[1] || u_model.d_proto[1] !== 8'h00)
                begin $display("FAIL T5 replug: SET_PROTOCOL not seen"); fails = fails + 1; end
            if (u_model.change_conn[1] || u_model.change_enable[1] || u_model.change_reset[1])
                begin $display("FAIL T5 replug: change bits not cleared"); fails = fails + 1; end
            if (u_model.child_setups <= child_setups_at_t2)
                begin $display("FAIL T5 replug: no new child setups"); fails = fails + 1; end
            else
                $display("PASS T5: replug re-enumerated (LED STALL non-fatal), setups=%0d",
                         u_model.child_setups);
            @(negedge clk);
            u_model.stall_led[1] = 1'b0;
            u_model.queue_child(64'h0000_0000_0009_0000);
            expect_report(64'h0000_0000_0009_0000, 8'h00,
                          8'h09, 8'h00, 8'h00, 8'h00, "T5 report after replug", 80000);
        end

        // ==================================================== T6 SOF keep-alive
        $display("=== T6 SOF keep-alive during debounce/port reset ===");
        if (deb_cycles < DEBOUNCE_MS * MS_CYCLES - MS_CYCLES) begin
            $display("FAIL T6: debounce duration %0d too short", deb_cycles);
            fails = fails + 1;
        end
        if (deb_max_cycles < DEBOUNCE_MS * MS_CYCLES - MS_CYCLES) begin
            $display("FAIL T6: max debounce duration %0d too short", deb_max_cycles);
            fails = fails + 1;
        end
        if (deb_sof_delta < 1) begin
            $display("FAIL T6: SOF count grew by only %0d during debounce", deb_sof_delta);
            fails = fails + 1;
        end else begin
            $display("PASS T6: SOF keep-alive during debounce: +%0d SOFs in %0d clocks",
                     deb_sof_delta, deb_cycles);
        end
        if (prst_max_cycles == 0) begin
            $display("FAIL T6: port reset phase never observed");
            fails = fails + 1;
        end else if (prst_max_cycles >= SOF_CYCLES) begin
            if (prst_sof_delta < 1) begin
                $display("FAIL T6: SOF count grew by only %0d during port reset (%0d clocks)",
                         prst_sof_delta, prst_max_cycles);
                fails = fails + 1;
            end else begin
                $display("PASS T6: SOF keep-alive during port reset: +%0d SOFs in %0d clocks",
                         prst_sof_delta, prst_max_cycles);
            end
        end else begin
            $display("PASS T6: port reset phase %0d clocks < SOF period; global max gap checked",
                     prst_max_cycles);
        end

        if (u_model.bad_pkts != 0) begin
            $display("FAIL: model bad_pkts=%0d at end of hub tests", u_model.bad_pkts);
            fails = fails + 1;
        end

        // ==================================================== T7 direct FS keyboard
        $display("=== T7 direct FS boot keyboard at root (no hub) ===");
        @(negedge clk);
        root_kbd_mode = 1'b1;
        port1_connected = 1'b0;
        reset_dut;
        measure_reset_se0;
        if (se0_cnt != BUS_RESET_CYCLES) begin
            $display("FAIL T7: SE0 length %0d want %0d", se0_cnt, BUS_RESET_CYCLES);
            fails = fails + 1;
        end
        wait_typ1(800000, "T7 root kbd");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_model.d_addr[0] !== 7'd1)
                begin $display("FAIL T7: root kbd addr=%0d want 1", u_model.d_addr[0]); fails = fails + 1; end
            if (!u_model.d_cfg_on[0])
                begin $display("FAIL T7: root kbd not configured"); fails = fails + 1; end
            if (!u_model.d_proto_seen[0] || u_model.d_proto[0] !== 8'h00)
                begin $display("FAIL T7: root kbd SET_PROTOCOL not seen"); fails = fails + 1; end
            if (!u_model.d_led_seen[0] || u_model.d_led[0] !== 8'h01)
                begin $display("FAIL T7: root kbd LED not seen"); fails = fails + 1; end
            if (u_model.root_setups != 8)
                begin $display("FAIL T7: root kbd setups=%0d want 8 (no hub requests)",
                               u_model.root_setups); fails = fails + 1; end
            if (u_model.pre_pkts != 0 || u_model.child_pkts != 0)
                begin $display("FAIL T7: direct FS kbd used PRE/child (pre=%0d child=%0d)",
                               u_model.pre_pkts, u_model.child_pkts); fails = fails + 1; end
            if (u_dut.slot_period[0] !== 8'd10)
                begin $display("FAIL T7: FS bInterval=10 not applied (period=%0d)",
                               u_dut.slot_period[0]); fails = fails + 1; end
            if (u_model.hub_pkts < 10)
                begin $display("FAIL T7: root kbd packets too small (%0d)", u_model.hub_pkts); fails = fails + 1; end
            else
                $display("PASS T7: root FS keyboard enumerated (addr=1 cfg=1 proto=0 led=1 setups=8, no PRE, FS bInterval=10ms)");
            u_model.queue_root(64'h0000_0000_0004_0000);
            expect_report(64'h0000_0000_0004_0000, 8'h00,
                          8'h04, 8'h00, 8'h00, 8'h00, "T7 root key a", 80000);
            u_model.queue_root(64'd0);
            expect_report(64'd0, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00,
                          "T7 root release", 80000);
        end

        // ==================================================== T9 MPS64/128 control-read
        $display("=== T9 FS 64-byte DATA / MPS=64 / 128B control-read ===");
        root_kbd_mode = 1'b0; port1_connected = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        // T9a: MPS=64, config total 64 -> one 64-byte DATA packet
        set_model_cfg(8'd64, 8'd64, 3'd0, 3'd2);
        reset_and_sync;
        wait_ok_only(300000, "T9a MPS64 len64");
        if (ok) begin
            @(negedge clk);
            if (u_model.max_ep0_len[0] < 64 || !u_model.d_cfg_on[0])
                begin $display("FAIL T9a: max_ep0_len=%0d cfg=%b", u_model.max_ep0_len[0], u_model.d_cfg_on[0]); fails = fails + 1; end
            scan_setup_wlen(0, 8'h06, 8'h80, 16'd64);
            if (wlen_hits == 0)
                begin $display("FAIL T9a: config full wLength=64 not seen"); fails = fails + 1; end
            if (u_model.bad_pkts == 0)
                $display("PASS T9a: MPS64 config 64B read (max_ep0=%0d, bad_pkts=0)",
                         u_model.max_ep0_len[0]);
            else begin $display("FAIL T9a: bad_pkts=%0d", u_model.bad_pkts); fails = fails + 1; end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T9b: MPS=64, config total 128, boot interface/endpoint only in the
        // second 64-byte packet (offset 64..79) -> root direct FS keyboard must
        // be accepted only if the second packet is written to rxbuf
        root_kbd_mode = 1'b1;
        port1_connected = 1'b0;
        set_model_cfg(8'd64, 8'd128, 3'd6, 3'd2);
        reset_and_sync;
        wait_typ1(600000, "T9b MPS64 len128 tail");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            scan_setup_wlen(0, 8'h06, 8'h80, 16'd128);
            if (u_model.max_ep0_len[0] < 64 || wlen_hits == 0 ||
                !u_model.d_cfg_on[0] || u_model.bad_pkts != 0 ||
                u_dut.slot_ep[0] !== 4'd1 || u_dut.root_iface !== 8'd0)
                begin $display("FAIL T9b: max=%0d wlen_hits=%0d cfg=%b bad=%0d ep=%0d iface=%0d",
                               u_model.max_ep0_len[0], wlen_hits, u_model.d_cfg_on[0],
                               u_model.bad_pkts, u_dut.slot_ep[0], u_dut.root_iface);
                      fails = fails + 1; end
            else begin
                $display("PASS T9b: MPS64 128B read, interface/EP from 2nd 64B packet parsed");
                u_model.queue_root(64'h0000_0000_000D_0000);
                expect_report(64'h0000_0000_000D_0000, 8'h00,
                              8'h0D, 8'h00, 8'h00, 8'h00, "T9b report", 80000);
            end
        end
        root_kbd_mode = 1'b0;
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T9c: MPS=8, config total 128 -> 16x8-byte packets
        set_model_cfg(8'd8, 8'd128, 3'd0, 3'd2);
        reset_and_sync;
        wait_ok_only(400000, "T9c MPS8 len128");
        if (ok) begin
            @(negedge clk);
            scan_setup_wlen(0, 8'h06, 8'h80, 16'd128);
            if (u_model.max_ep0_len[0] != 8 || wlen_hits == 0 ||
                !u_model.d_cfg_on[0] || u_model.bad_pkts != 0)
                begin $display("FAIL T9c: max=%0d wlen_hits=%0d cfg=%b bad=%0d",
                               u_model.max_ep0_len[0], wlen_hits,
                               u_model.d_cfg_on[0], u_model.bad_pkts);
                      fails = fails + 1; end
            else
                $display("PASS T9c: MPS8 128B read (16x8B DATA, max=8)");
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // ==================================================== T10 hub reinit / power / timeout
        $display("=== T10 hub reinit (pwr_idx), 4 ports, reset timeout/disconnect ===");
        // T10a: re-enumeration after hub loss must power ports 1,2 in order
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b0; u_model.hub_stall = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        reset_and_sync;
        wait_ok_only(200000, "T10a init");
        @(negedge clk);
        u_model.hub_stall = 1'b1;
        n = 0;
        while (!conerr && n < 300000) begin @(posedge clk); n = n + 1; end
        if (!conerr) begin $display("FAIL T10a: hub did not report conerr on forced STALL"); fails = fails + 1; end
        @(negedge clk);
        u_model.hub_stall = 1'b0;
        wait_ok_only(300000, "T10a reinit");
        if (ok) begin
            @(negedge clk);
            pp_cnt = 0;
            for (i2 = 0; i2 < ((u_model.root_setups > 64) ? 64 : u_model.root_setups); i2 = i2 + 1) begin
                if (u_model.root_setup_log[i2][15:8] == 8'h03 &&
                    u_model.root_setup_log[i2][7:0]  == 8'h23 &&
                    u_model.root_setup_log[i2][31:16] == 16'h0008) begin
                    if (pp_cnt < 4) pp_idx[pp_cnt] = u_model.root_setup_log[i2][39:32];
                    pp_cnt = pp_cnt + 1;
                end
            end
            if (pp_cnt != 2 || pp_idx[0] != 8'd1 || pp_idx[1] != 8'd2 ||
                !u_model.port_powered[1] || !u_model.port_powered[2])
                begin $display("FAIL T10a reinit PORT_POWER: cnt=%0d idx=%0d,%0d pwr=%b%b",
                               pp_cnt, pp_idx[0], pp_idx[1],
                               u_model.port_powered[2], u_model.port_powered[1]);
                      fails = fails + 1; end
            else
                $display("PASS T10a: reinit powered ports 1,2 in order");
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T10b: 4-port hub powers ports 1..4 once and polls port 4
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd4);
        port1_connected = 1'b0;
        reset_and_sync;
        wait_ok_only(300000, "T10b 4port init");
        found = 0;
        for (n = 0; n < 200000 && !found; n = n + 1) begin
            @(posedge clk);
            if ((n % 32) == 0) begin
                for (i2 = 0; i2 < ((u_model.root_setups > 64) ? 64 : u_model.root_setups); i2 = i2 + 1) begin
                    if (u_model.root_setup_log[i2][15:8] == 8'h00 &&
                        u_model.root_setup_log[i2][7:0]  == 8'hA3 &&
                        u_model.root_setup_log[i2][39:32] == 8'd4)
                        found = 1;
                end
            end
        end
        @(negedge clk);
        pp_cnt = 0;
        for (i2 = 0; i2 < ((u_model.root_setups > 64) ? 64 : u_model.root_setups); i2 = i2 + 1) begin
            if (u_model.root_setup_log[i2][15:8] == 8'h03 &&
                u_model.root_setup_log[i2][7:0]  == 8'h23 &&
                u_model.root_setup_log[i2][31:16] == 16'h0008) begin
                if (pp_cnt < 4) pp_idx[pp_cnt] = u_model.root_setup_log[i2][39:32];
                pp_cnt = pp_cnt + 1;
            end
        end
        if (pp_cnt != 4 || pp_idx[0] != 1 || pp_idx[1] != 2 ||
            pp_idx[2] != 3 || pp_idx[3] != 4 ||
            !u_model.port_powered[1] || !u_model.port_powered[2] ||
            !u_model.port_powered[3] || !u_model.port_powered[4] || !found)
            begin $display("FAIL T10b 4-port: pp_cnt=%0d idx=%0d,%0d,%0d,%0d pwr=%b%b%b%b port4poll=%0d",
                           pp_cnt, pp_idx[0], pp_idx[1], pp_idx[2], pp_idx[3],
                           u_model.port_powered[4], u_model.port_powered[3],
                           u_model.port_powered[2], u_model.port_powered[1], found);
                  fails = fails + 1; end
        else
            $display("PASS T10b: 4 ports powered 1..4 in order and port 4 polled");
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T10c: port reset never completes -> timeout, isolate, clear change bits,
        // poll other port
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1; u_model.hub_stall = 1'b0;
        u_model.force_reset_stuck = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_ok_only(800000, "T10c root");
        @(negedge clk);
        u_model.root_setups = 0;
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10c: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            n = 0;
            while (!(u_dut.pst == 6'd21 &&
                     !u_model.change_reset[1] && !u_model.change_enable[1] &&
                     !u_model.change_conn[1] && u_dut.port_isolated[0]) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd21 &&
                  !u_model.change_reset[1] && !u_model.change_enable[1] &&
                  !u_model.change_conn[1] && u_dut.port_isolated[0])) begin
                $display("FAIL T10c: reset timeout hung or change bits not cleared (pst=%0d rst=%b chg=%b%b%b)",
                         u_dut.pst, u_model.port_reset[1],
                         u_model.change_reset[1], u_model.change_enable[1],
                         u_model.change_conn[1]);
                fails = fails + 1;
            end else begin
                found = 0;
                for (n = 0; n < 400000 && !found; n = n + 1) begin
                    @(posedge clk);
                    if ((n % 32) == 0) begin
                        for (i2 = 0; i2 < ((u_model.root_setups > 64) ? 64 : u_model.root_setups); i2 = i2 + 1)
                            if (u_model.root_setup_log[i2][15:8] == 8'h00 &&
                                u_model.root_setup_log[i2][7:0]  == 8'hA3 &&
                                u_model.root_setup_log[i2][39:32] == 8'd2)
                                found = 1;
                    end
                end
                if (typ !== 2'd0 || !ok || !u_model.port_powered[1] || !found)
                    begin $display("FAIL T10c: typ=%0d ok=%b port2poll=%0d", typ, ok, found); fails = fails + 1; end
                else
                    $display("PASS T10c: reset timeout isolated port, cleared C_* bits, port 2 polled");
            end
        end
        @(negedge clk);
        u_model.force_reset_stuck = 1'b0;
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T10d: device disappears during reset -> cleanup, no hang
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = 16'd20000;
        reset_and_sync;
        wait_ok_only(800000, "T10d root");
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10d: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            @(negedge clk);
            port1_connected = 1'b0;      // device disappears mid-reset
            n = 0;
            while (!(u_dut.pst == 6'd21 && !u_dut.port_have_dev[0] &&
                     !u_model.change_conn[1] && !u_model.port_reset[1] &&
                     !u_model.port_enable[1]) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd21 && !u_dut.port_have_dev[0] &&
                  !u_model.change_conn[1] && !u_model.port_reset[1] &&
                  !u_model.port_enable[1]))
                begin $display("FAIL T10d: disconnect during reset hung (pst=%0d phd=%b chg=%b rst=%b en=%b)",
                               u_dut.pst, u_dut.port_have_dev[0],
                               u_model.change_conn[1], u_model.port_reset[1],
                               u_model.port_enable[1]);
                      fails = fails + 1; end
            else
                $display("PASS T10d: disconnect during reset isolated port, no hang");
        end
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T10e: reset completes at 10 ms -> success (checked by normal bring-up);
        // reset needs > timeout (50 ms > 32 ms) -> isolate, clear bits, poll port 2
        $display("=== T10e reset time-based timeout (delay 50ms > timeout 32ms) ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = 16'd50000;
        reset_and_sync;
        wait_ok_only(800000, "T10e root");
        @(negedge clk);
        u_model.root_setups = 0;
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10e: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            // wait for rst_ms start (P_RSTDLY first entry) and cleanup start
            n = 0;
            while (u_dut.pst != 6'd29 && n < 200000) begin @(posedge clk); n = n + 1; end
            t0 = cyc_mon;
            n = 0;
            while (u_dut.pst != 6'd50 && n < 200000) begin
                @(posedge clk); n = n + 1;
            end
            t1 = cyc_mon;
            $display("T10e: reset timeout measured %0d clocks (%0d ms model, timeout=%0d ms)",
                     t1 - t0, (t1 - t0) / MS_CYCLES, (2 * PORT_RESET_MS) + 12);
            if ((t1 - t0) < (28 * MS_CYCLES) || (t1 - t0) > (36 * MS_CYCLES)) begin
                $display("FAIL T10e: timeout isolation latency %0d clocks outside 28..36 ms",
                         t1 - t0);
                fails = fails + 1;
            end
            n = 0;
            while (!(u_dut.pst == 6'd21 &&
                     !u_model.change_reset[1] && !u_model.change_enable[1] &&
                     !u_model.change_conn[1] && u_dut.port_isolated[0]) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd21 &&
                  !u_model.change_reset[1] && !u_model.change_enable[1] &&
                  !u_model.change_conn[1] && u_dut.port_isolated[0])) begin
                $display("FAIL T10e: 50ms reset not isolated by 30ms timeout (pst=%0d rst=%b chg=%b%b%b)",
                         u_dut.pst, u_model.port_reset[1], u_model.change_reset[1],
                         u_model.change_enable[1], u_model.change_conn[1]);
                fails = fails + 1;
            end else begin
                found = 0;
                for (n = 0; n < 400000 && !found; n = n + 1) begin
                    @(posedge clk);
                    if ((n % 32) == 0) begin
                        for (i2 = 0; i2 < ((u_model.root_setups > 64) ? 64 : u_model.root_setups); i2 = i2 + 1)
                            if (u_model.root_setup_log[i2][15:8] == 8'h00 &&
                                u_model.root_setup_log[i2][7:0]  == 8'hA3 &&
                                u_model.root_setup_log[i2][39:32] == 8'd2)
                                found = 1;
                    end
                end
                if (typ !== 2'd0 || !ok || !found)
                    begin $display("FAIL T10e: typ=%0d ok=%b port2poll=%0d", typ, ok, found); fails = fails + 1; end
                else
                    $display("PASS T10e: 50ms reset timed out by 32ms wall-clock timeout, isolated, port 2 polled");
            end
        end
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T10f: device reconnects during P_ISOW before last CLEAR C_CONNECTION;
        // after cleanup/scan it must re-enumerate and work
        $display("=== T10f reconnect during P_ISOW cleanup ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_ok_only(800000, "T10f root");
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10f: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            // wait after step 0 (CLEAR C_PORT_CONNECTION) -> clr_step==1
            n = 0;
            while (!(u_dut.pst == 6'd51 && u_dut.clr_step == 3'd1) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd51 && u_dut.clr_step == 3'd1)) begin
                $display("FAIL T10f: never reached P_ISOWW clr_step=1 (pst=%0d step=%0d)",
                         u_dut.pst, u_dut.clr_step);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                port1_connected = 1'b0;
                repeat (30) @(posedge clk);
                @(negedge clk);
                port1_connected = 1'b1;      // reconnect before last CLEAR C_CONNECTION
                u_model.force_reset_stuck = 1'b0;
                q_retry_seen = 0;
                wait_typ1(1500000, "T10f re-enum");
                if (typ === 2'd1 && ok) begin
                    @(negedge clk);
                    if (u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1] ||
                        u_dut.slot_ep[0] !== 4'd1 || u_model.change_conn[1] ||
                        q_retry_seen != 0)
                        begin $display("FAIL T10f: re-enum addr=%0d cfg=%b ep=%0d chg=%b retry=%0d",
                                       u_model.d_addr[1], u_model.d_cfg_on[1],
                                       u_dut.slot_ep[0], u_model.change_conn[1],
                                       q_retry_seen);
                              fails = fails + 1; end
                    else begin
                        $display("PASS T10f: reconnect during P_ISOW re-enumerated and works");
                        u_model.queue_child(64'h0000_0000_000E_0000);
                        expect_report(64'h0000_0000_000E_0000, 8'h00,
                                      8'h0E, 8'h00, 8'h00, 8'h00, "T10f report", 80000);
                    end
                end
            end
        end
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // T10g: unsupported device stays connected after isolation -> quarantine
        // with limited bring-up retries (QUARANTINE_TRIES), then silent;
        // polling continues, then unplug/replug supported keyboard enumerates
        $display("=== T10g quarantine of unsupported device (limited retries) ===");
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
                 !u_model.change_conn[1] && !u_model.change_enable[1] &&
                 !u_model.change_reset[1]) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
              !u_model.change_conn[1] && !u_model.change_enable[1] &&
              !u_model.change_reset[1])) begin
            $display("FAIL T10g: unsupported device not isolated/quarantined (pst=%0d iso=%b phd=%b en=%b chg=%b%b%b)",
                     u_dut.pst, u_dut.port_isolated[0], u_dut.port_have_dev[0],
                     u_model.port_enable[1], u_model.change_conn[1],
                     u_model.change_enable[1], u_model.change_reset[1]);
            fails = fails + 1;
        end else begin
            // wait briefly for the first retry; a no-retry build stays at
            // tries=0 and is allowed through to T10h (retry-specific test)
            n = 0;
            while ((u_dut.port_q_tries[0] == 4'd0) && n < 300 * MS_CYCLES) begin
                @(posedge clk); n = n + 1;
            end
            if (u_dut.port_q_tries[0] != 4'd0) begin
                n = 0;
                while (!(u_dut.port_q_tries[0] == QUARANTINE_TRIES &&
                         u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                         !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
                         !u_model.change_conn[1] && !u_model.change_enable[1] &&
                         !u_model.change_reset[1]) && n < 2500 * MS_CYCLES) begin
                    @(posedge clk); n = n + 1;
                end
            end
            // allow any in-flight poll to finish so a no-retry build is
            // observed at a settled P_RUN point
            n = 0;
            while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                     !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
                     !u_model.change_conn[1] && !u_model.change_enable[1] &&
                     !u_model.change_reset[1]) && n < 50 * MS_CYCLES) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                  !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
                  !u_model.change_conn[1] && !u_model.change_enable[1] &&
                  !u_model.change_reset[1])) begin
                $display("FAIL T10g retry exhaustion: tries=%0d pst=%0d iso=%b phd=%b en=%b chg=%b%b%b",
                         u_dut.port_q_tries[0], u_dut.pst, u_dut.port_isolated[0],
                         u_dut.port_have_dev[0], u_model.port_enable[1],
                         u_model.change_conn[1], u_model.change_enable[1],
                         u_model.change_reset[1]);
                fails = fails + 1;
            end else if (u_model.port_reset_cmds[1] > (1 + QUARANTINE_TRIES)) begin
                $display("FAIL T10g: too many PORT_RESET (%0d > 1+%0d)",
                         u_model.port_reset_cmds[1], QUARANTINE_TRIES);
                fails = fails + 1;
            end else begin
                resets0 = u_model.port_reset_cmds[1];
                poll1_0 = u_model.port_status_polls[1];
                poll2_0 = u_model.port_status_polls[2];
                p0 = u_dut.port_q_tries[0];
                badflag = 0;
                for (n = 0; n < 300 * MS_CYCLES; n = n + 1) begin
                    @(posedge clk);
                    if (u_dut.pst == 6'd24 || u_dut.pst == 6'd28)
                        badflag = 1;
                    if (u_dut.port_isolated[0] !== 1'b1)
                        badflag = 1;
                    if (u_dut.port_q_tries[0] != p0)
                        badflag = 1;
                end
                if (u_model.port_reset_cmds[1] != resets0 || badflag) begin
                    $display("FAIL T10g final quarantine: resets +%0d bad=%0d (pst=%0d iso=%b tries=%0d)",
                             u_model.port_reset_cmds[1] - resets0, badflag,
                             u_dut.pst, u_dut.port_isolated[0], u_dut.port_q_tries[0]);
                    fails = fails + 1;
                end else if (u_model.port_status_polls[1] <= poll1_0 ||
                             u_model.port_status_polls[2] <= poll2_0) begin
                    $display("FAIL T10g: port polling starved p1=%0d->%0d p2=%0d->%0d",
                             poll1_0, u_model.port_status_polls[1],
                             poll2_0, u_model.port_status_polls[2]);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10g: quarantined after %0d resets (<= 1+%0d, tries=%0d), silent 300 ms, polls p1 +%0d p2 +%0d",
                             u_model.port_reset_cmds[1], QUARANTINE_TRIES,
                             u_dut.port_q_tries[0],
                             u_model.port_status_polls[1] - poll1_0,
                             u_model.port_status_polls[2] - poll2_0);
                    // unplug until host sees CONNECTION=0 and clears quarantine
                    @(negedge clk);
                    port1_connected = 1'b0;
                    n = 0;
                    while ((u_dut.port_isolated[0] || u_model.change_conn[1]) && n < 600000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (u_dut.port_isolated[0] || u_model.change_conn[1]) begin
                        $display("FAIL T10g: disconnect did not clear quarantine/chg (iso=%b chg=%b)",
                                 u_dut.port_isolated[0], u_model.change_conn[1]);
                        fails = fails + 1;
                    end
                    // reconnect supported keyboard
                    @(negedge clk);
                    u_model.cfg_scenario = 3'd0;
                    port1_connected = 1'b1;
                    wait_typ1(1800000, "T10g replug");
                    if (typ === 2'd1 && ok) begin
                        @(negedge clk);
                        if (u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1] ||
                            u_dut.slot_ep[0] !== 4'd1 || u_dut.port_isolated[0])
                            begin $display("FAIL T10g replug: addr=%0d cfg=%b ep=%0d iso=%b",
                                           u_model.d_addr[1], u_model.d_cfg_on[1],
                                           u_dut.slot_ep[0], u_dut.port_isolated[0]);
                                  fails = fails + 1; end
                        else begin
                            $display("PASS T10g: unplug/replug supported keyboard re-enumerated");
                            u_model.queue_child(64'h0000_0000_0011_0000);
                            expect_report(64'h0000_0000_0011_0000, 8'h00,
                                          8'h11, 8'h00, 8'h00, 8'h00, "T10g report", 80000);
                        end
                    end
                end
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // T10h: reconnect before the first CLEAR_FEATURE(C_PORT_CONNECTION)
        // executes -> the sole C_CONNECTION event is lost; limited quarantine
        // retry must still bring the keyboard up
        $display("=== T10h reconnect before first CLEAR C_PORT_CONNECTION (event lost) ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_ok_only(800000, "T10h root");
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10h: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            n = 0;
            while (!(u_dut.pst == 6'd50 && u_dut.clr_step == 3'd0) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd50 && u_dut.clr_step == 3'd0)) begin
                $display("FAIL T10h: never reached cleanup step 0 P_ISOW (pst=%0d step=%0d)",
                         u_dut.pst, u_dut.clr_step);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                port1_connected = 1'b0;
                repeat (6) @(posedge clk);
                @(negedge clk);
                port1_connected = 1'b1;   // reconnect before CLR16 reaches model
                u_model.force_reset_stuck = 1'b0;
                q_retry_seen = 0;
                n = 0;
                while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                         !u_dut.port_have_dev[0] && port1_connected &&
                         !u_model.port_enable[1] && !u_model.port_reset[1] &&
                         !u_model.change_conn[1] && !u_model.change_enable[1] &&
                         !u_model.change_reset[1]) && n < 800000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                      !u_dut.port_have_dev[0] && port1_connected &&
                      !u_model.port_enable[1] && !u_model.port_reset[1] &&
                      !u_model.change_conn[1] && !u_model.change_enable[1] &&
                      !u_model.change_reset[1])) begin
                    $display("FAIL T10h: reconnect did not settle into quarantine (pst=%0d iso=%b chg=%b%b%b rst=%b)",
                             u_dut.pst, u_dut.port_isolated[0],
                             u_model.change_conn[1], u_model.change_enable[1],
                             u_model.change_reset[1], u_model.port_reset[1]);
                    fails = fails + 1;
                end else if (u_dut.port_q_tries[0] != 4'd0 || q_retry_seen != 0) begin
                    $display("FAIL T10h: retry already used at quarantine entry (tries=%0d seen=%0d)",
                             u_dut.port_q_tries[0], q_retry_seen);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10h: reconnect event lost (C_CONNECTION cleared), quarantine entered");
                    wait_typ1(2000000, "T10h quarantine retry");
                    if (typ === 2'd1 && ok) begin
                        @(negedge clk);
                        if (u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1] ||
                            u_dut.slot_ep[0] !== 4'd1 || u_dut.port_isolated[0] ||
                            q_retry_seen == 0)
                            begin $display("FAIL T10h retry: addr=%0d cfg=%b ep=%0d iso=%b retry=%0d",
                                           u_model.d_addr[1], u_model.d_cfg_on[1],
                                           u_dut.slot_ep[0], u_dut.port_isolated[0],
                                           q_retry_seen);
                                  fails = fails + 1; end
                        else begin
                            $display("PASS T10h: quarantine retry re-enumerated keyboard");
                            u_model.queue_child(64'h0000_0000_0013_0000);
                            expect_report(64'h0000_0000_0013_0000, 8'h00,
                                          8'h13, 8'h00, 8'h00, 8'h00, "T10h report", 80000);
                        end
                    end
                end
            end
        end
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // T10i: reset timeout coinciding with SOF must not abort the SOF
        $display("=== T10i reset timeout during SOF (SOF must complete) ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_ok_only(800000, "T10i root");
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10i: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            n = 0;
            while (!(u_dut.pst == 6'd29 && u_dut.arb_st == 2'd0 &&
                     !u_dut.sof_pend && !u_dut.sie_start && !u_dut.s_gnt &&
                     u_dut.cst == 4'd0) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd29 && u_dut.arb_st == 2'd0 &&
                  !u_dut.sof_pend && !u_dut.sie_start && !u_dut.s_gnt &&
                  u_dut.cst == 4'd0)) begin
                $display("FAIL T10i: could not find quiet P_RSTDLY point (pst=%0d arb=%0d cst=%0d)",
                         u_dut.pst, u_dut.arb_st, u_dut.cst);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                sof0 = u_model.sof_count;
                sof_grant0 = sof_grant_cnt;
                u_dut.sof_cnt = SOF_CYCLES - 2;   // force SOF in a few clocks
                n = 0;
                while (!(u_dut.s_gnt && (u_dut.arb_owner == 2'd0)) && n < 2000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.s_gnt && (u_dut.arb_owner == 2'd0))) begin
                    $display("FAIL T10i: forced SOF was not granted (sof_cnt=%0d pend=%b)",
                             u_dut.sof_cnt, u_dut.sof_pend);
                    fails = fails + 1;
                end else begin
                    @(negedge clk);
                    // make the reset timeout due while SOF is in flight
                    u_dut.rst_ms = (2 * PORT_RESET_MS) + 12;
                    n = 0;
                    while (u_dut.pst != 6'd50 && n < 100000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (u_dut.pst != 6'd50) begin
                        $display("FAIL T10i: reset timeout did not reach cleanup (pst=%0d rstms=%0d)",
                                 u_dut.pst, u_dut.rst_ms);
                        fails = fails + 1;
                    end else begin
                        n = 0;
                        while (!(u_dut.pst == 6'd21 &&
                                 u_dut.port_isolated[0] == 1'b1 &&
                                 !u_dut.port_have_dev[0] &&
                                 !u_model.port_enable[1] &&
                                 !u_model.change_conn[1] &&
                                 !u_model.change_enable[1] &&
                                 !u_model.change_reset[1]) && n < 500000) begin
                            @(posedge clk); n = n + 1;
                        end
                        if (sof_abort_err != 0 || u_model.sof_count <= sof0) begin
                            $display("FAIL T10i: SOF interrupted by reset timeout abort (abort_err=%0d sof %0d->%0d grants %0d->%0d)",
                                     sof_abort_err, sof0, u_model.sof_count,
                                     sof_grant0, sof_grant_cnt);
                            fails = fails + 1;
                        end else if (!(u_dut.pst == 6'd21 &&
                                       u_dut.port_isolated[0] == 1'b1 &&
                                       !u_dut.port_have_dev[0])) begin
                            $display("FAIL T10i: cleanup did not isolate (pst=%0d iso=%b phd=%b)",
                                     u_dut.pst, u_dut.port_isolated[0],
                                     u_dut.port_have_dev[0]);
                            fails = fails + 1;
                        end else begin
                            $display("PASS T10i: reset timeout deferred until SOF completed (sof %0d->%0d, abort_err=0)",
                                     sof0, u_model.sof_count);
                        end
                    end
                end
            end
        end
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10j: reset completes after cleanup -> quarantine must clear
        // PORT_ENABLE and change bits; no new PORT_RESET, no addr0 enumeration
        $display("=== T10j late reset completion after cleanup ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = 16'd60000;
        reset_and_sync;
        wait_ok_only(800000, "T10j root");
        n = 0;
        while (!u_model.port_reset[1] && n < 800000) begin @(posedge clk); n = n + 1; end
        if (!u_model.port_reset[1]) begin
            $display("FAIL T10j: host never issued PORT_RESET"); fails = fails + 1;
        end else begin
            // force timeout early so cleanup completes well before the
            // model's 60 ms reset completion (tests late-reset cleanup)
            n = 0;
            while (!(u_dut.pst == 6'd29 && u_dut.arb_st == 2'd0 &&
                     !u_dut.sof_pend && !u_dut.s_gnt && !u_dut.sie_start &&
                     u_dut.cst == 4'd0) && n < 200000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pst == 6'd29 && u_dut.arb_st == 2'd0 &&
                  !u_dut.sof_pend && !u_dut.s_gnt && !u_dut.sie_start &&
                  u_dut.cst == 4'd0)) begin
                $display("FAIL T10j: no quiet P_RSTDLY point (pst=%0d arb=%0d)",
                         u_dut.pst, u_dut.arb_st);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                u_dut.rst_ms = (2 * PORT_RESET_MS) + 12;
                n = 0;
                while (u_dut.pst != 6'd50 && n < 100000) begin
                    @(posedge clk); n = n + 1;
                end
                if (u_dut.pst != 6'd50) begin
                    $display("FAIL T10j: early timeout did not reach cleanup (pst=%0d)",
                             u_dut.pst);
                    fails = fails + 1;
                end else begin
                    n = 0;
                    while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                             !u_dut.port_have_dev[0] && !u_model.change_conn[1] &&
                             !u_model.change_enable[1] && !u_model.change_reset[1] &&
                             u_dut.port_q_tries[0] == 4'd0) && n < 800000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                          !u_dut.port_have_dev[0] && !u_model.change_conn[1] &&
                          !u_model.change_enable[1] && !u_model.change_reset[1] &&
                          u_dut.port_q_tries[0] == 4'd0)) begin
                        $display("FAIL T10j: timeout cleanup/quarantine not reached before retry (pst=%0d iso=%b tries=%0d)",
                                 u_dut.pst, u_dut.port_isolated[0], u_dut.port_q_tries[0]);
                        fails = fails + 1;
                    end else if (!u_model.port_reset[1] || u_model.port_enable[1]) begin
                        $display("FAIL T10j: model reset completed too early (rst=%b en=%b)",
                                 u_model.port_reset[1], u_model.port_enable[1]);
                        fails = fails + 1;
                    end else begin
                        resets_iso = u_model.port_reset_cmds[1];
                        child0 = u_model.child_setups;
                        n = 0;
                        while ((u_model.port_reset[1] || !u_model.port_enable[1]) && n < 500000) begin
                            @(posedge clk); n = n + 1;
                        end
                        if (u_model.port_reset[1] || !u_model.port_enable[1]) begin
                            $display("FAIL T10j: late reset never completed (rst=%b en=%b)",
                                     u_model.port_reset[1], u_model.port_enable[1]);
                            fails = fails + 1;
                        end else begin
                            n = 0;
                            while (!(u_dut.pst == 6'd21 &&
                                     !u_model.change_reset[1] &&
                                     !u_model.change_enable[1] &&
                                     !u_model.change_conn[1]) && n < 300000) begin
                                @(posedge clk); n = n + 1;
                            end
                            if (!(u_dut.pst == 6'd21 &&
                                  !u_model.change_reset[1] &&
                                  !u_model.change_enable[1] &&
                                  !u_model.change_conn[1])) begin
                                $display("FAIL T10j: change bits not cleared in quarantine (pst=%0d chg=%b%b%b)",
                                         u_dut.pst, u_model.change_conn[1],
                                         u_model.change_enable[1], u_model.change_reset[1]);
                                fails = fails + 1;
                            end else if (u_model.port_enable[1] !== 1'b0) begin
                                $display("FAIL T10j: PORT_ENABLE not cleared after late reset (en=%b pst=%0d iso=%b)",
                                         u_model.port_enable[1], u_dut.pst, u_dut.port_isolated[0]);
                                fails = fails + 1;
                            end else if (u_model.port_reset_cmds[1] != resets_iso ||
                                         u_model.child_setups != child0 ||
                                         u_dut.port_isolated[0] !== 1'b1 ||
                                         u_dut.port_q_tries[0] != 4'd0) begin
                                $display("FAIL T10j: quarantined cleanup bad (resets %0d->%0d child %0d->%0d iso=%b tries=%0d)",
                                         resets_iso, u_model.port_reset_cmds[1], child0,
                                         u_model.child_setups, u_dut.port_isolated[0],
                                         u_dut.port_q_tries[0]);
                                fails = fails + 1;
                            end else begin
                                $display("PASS T10j: late reset completion cleaned in quarantine (en=0, resets unchanged, no addr0 enum)");
                            end
                        end
                    end
                end
            end
        end
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // ------------------------------------------------------------------
        // G2.3 multi-slot tests: slot index = hub port index (port 1 -> slot 0,
        // address 2; port 2 -> slot 1, address 3; port 3 -> slot 2, address 4)

        // T10k: port1 quarantined (unsupported device) and a supported port2
        // keyboard gets its own slot (slot 1, addr 3); port1 quarantine
        // retries do not disturb port2; port1 retry as a second keyboard is
        // isolated by the single-source-per-type rule
        $display("=== T10k port1 quarantine + port2 keyboard on own slot ===");
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd2);
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
                 !u_model.port_enable[1] && !u_model.change_conn[1] &&
                 !u_model.change_enable[1] && !u_model.change_reset[1] &&
                 u_dut.port_q_tries[0] == 4'd0) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
              !u_model.port_enable[1] && !u_model.change_conn[1] &&
              !u_model.change_enable[1] && !u_model.change_reset[1] &&
              u_dut.port_q_tries[0] == 4'd0)) begin
            $display("FAIL T10k setup: port1 not quarantined (pst=%0d iso=%b tries=%0d)",
                     u_dut.pst, u_dut.port_isolated[0], u_dut.port_q_tries[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_scenario = 3'd0;       // port2 is a supported keyboard
            u_model.port2_connected = 1'b1;
            wait_typ1(4000000, "T10k port2 enum");
            if (!(typ === 2'd1 && ok) || u_model.d_addr[2] !== 7'd3 ||
                !u_model.d_cfg_on[2] || u_dut.slot_ep[1] !== 4'd1 ||
                !u_dut.slot_valid[1]) begin
                $display("FAIL T10k port2: typ=%0d ok=%b addr=%0d cfg=%b ep=%0d slot=%b",
                         typ, ok, u_model.d_addr[2], u_model.d_cfg_on[2],
                         u_dut.slot_ep[1], u_dut.slot_valid[1]);
                fails = fails + 1;
            end else begin
                u_model.queue_ctx(2, 64'h0000_0000_0014_0000, 4'd8);
                expect_report(64'h0000_0000_0014_0000, 8'h00,
                              8'h14, 8'h00, 8'h00, 8'h00, "T10k port2 report", 200000);
                badflag = 0;
                for (n = 0; n < ((3 * QUARANTINE_RETRY_MS) + 100) * MS_CYCLES; n = n + 1) begin
                    @(posedge clk);
                    if (!u_dut.slot_valid[1] || u_dut.slot_ep[1] !== 4'd1 ||
                        u_model.d_addr[2] !== 7'd3 || !u_model.d_cfg_on[2])
                        badflag = 1;
                    if (u_dut.slot_valid[0])
                        badflag = 1;        // second keyboard must stay isolated
                end
                if (badflag) begin
                    $display("FAIL T10k: port2 slot disturbed or second kbd loaded (slot1=%b slot0=%b)",
                             u_dut.slot_valid[1], u_dut.slot_valid[0]);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10k: port2 slot (slot 1, addr 3) intact; port1 second kbd isolated");
                    // port1 disconnect must not reset port2 context
                    @(negedge clk);
                    port1_connected = 1'b0;
                    repeat (20) @(posedge clk);
                    if (u_model.d_addr[2] !== 7'd3 || !u_model.d_cfg_on[2] ||
                        !u_dut.slot_valid[1] || typ !== 2'd1) begin
                        $display("FAIL T10k minor: port1 disconnect reset port2 ctx (addr=%0d cfg=%b slot=%b typ=%0d)",
                                 u_model.d_addr[2], u_model.d_cfg_on[2],
                                 u_dut.slot_valid[1], typ);
                        fails = fails + 1;
                    end else begin
                        u_model.queue_ctx(2, 64'h0000_0000_0019_0000, 4'd8);
                        expect_report(64'h0000_0000_0019_0000, 8'h00,
                                      8'h19, 8'h00, 8'h00, 8'h00,
                                      "T10k report after port1 disconnect", 200000);
                        $display("PASS T10k minor: port1 disconnect kept port2 keyboard reports");
                    end
                    @(negedge clk);
                    u_model.port2_connected = 1'b0;
                    n = 0;
                    while ((u_dut.slot_valid[1] || u_model.port_enable[2]) && n < 800000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (u_dut.slot_valid[1] || u_model.port_enable[2]) begin
                        $display("FAIL T10k: port2 unplug did not free slot 1 (slot=%b en2=%b)",
                                 u_dut.slot_valid[1], u_model.port_enable[2]);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T10k: port2 unplug freed slot 1");
                    end
                end
            end
        end
        @(negedge clk);
        u_model.port2_connected = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10l: poll FSM recovers from txn_rst during an active poll IN
        $display("=== T10l poll FSM recovers after abort during poll IN ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b0;
        u_model.port2_connected = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(4000000, "T10l port2 kbd");
        if (!(typ === 2'd1 && ok) || !u_dut.slot_valid[1] ||
            u_model.d_addr[2] !== 7'd3 || !u_model.d_cfg_on[2] ||
            u_dut.slot_ep[1] !== 4'd1) begin
            $display("FAIL T10l setup: typ=%0d ok=%b slot=%b addr=%0d cfg=%b ep=%0d",
                     typ, ok, u_dut.slot_valid[1], u_model.d_addr[2],
                     u_model.d_cfg_on[2], u_dut.slot_ep[1]);
            fails = fails + 1;
        end else begin
            n = 0;
            while (!(u_dut.pol_st == 2'd2 && u_dut.arb_owner == 2'd1 &&
                     u_dut.arb_st == 2'd2 && !u_dut.sie_done) && n < 400000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.pol_st == 2'd2 && u_dut.arb_owner == 2'd1 &&
                  u_dut.arb_st == 2'd2 && !u_dut.sie_done)) begin
                $display("FAIL T10l: active poll IN not observed (pol=%0d own=%0d arb=%0d)",
                         u_dut.pol_st, u_dut.arb_owner, u_dut.arb_st);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                u_dut.rst_abort = 1'b1;   // forced reset-timeout abort (txn_rst)
                @(posedge clk);
                @(negedge clk);
                if (u_dut.pol_st != 2'd0) begin
                    $display("FAIL T10l: poll FSM stuck after txn_rst (pol_st=%0d)",
                             u_dut.pol_st);
                    fails = fails + 1;
                end else if (!u_dut.slot_valid[1] || u_dut.typ !== 2'd1 ||
                             u_dut.slot_ep[1] !== 4'd1) begin
                    $display("FAIL T10l: slot/typ corrupted by abort (slot=%b typ=%0d ep=%0d)",
                             u_dut.slot_valid[1], u_dut.typ, u_dut.slot_ep[1]);
                    fails = fails + 1;
                end else begin
                    u_model.queue_ctx(2, 64'h0000_0000_0015_0000, 4'd8);
                    expect_report(64'h0000_0000_0015_0000, 8'h00,
                                  8'h15, 8'h00, 8'h00, 8'h00, "T10l report after abort", 200000);
                    if (typ === 2'd1 && ok) begin
                        u_model.queue_ctx(2, 64'h0000_0000_0016_0000, 4'd8);
                        expect_report(64'h0000_0000_0016_0000, 8'h00,
                                      8'h16, 8'h00, 8'h00, 8'h00, "T10l second report", 200000);
                        if (typ === 2'd1 && ok)
                            $display("PASS T10l: poll FSM recovered after txn_rst during poll IN (reports continue)");
                    end
                end
            end
        end
        @(negedge clk);
        u_model.port2_connected = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10m: failed quarantine retry (GET_PORT_STATUS error) must stay
        // quarantined, bounded by tries, then recover after replug
        $display("=== T10m failed retry keeps quarantine (GET_PORT_STATUS errors) ===");
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd2);
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
                 !u_model.port_enable[1] && !u_model.change_conn[1] &&
                 !u_model.change_enable[1] && !u_model.change_reset[1] &&
                 u_dut.port_q_tries[0] == 4'd0) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
              !u_model.port_enable[1] && !u_model.change_conn[1] &&
              !u_model.change_enable[1] && !u_model.change_reset[1] &&
              u_dut.port_q_tries[0] == 4'd0)) begin
            $display("FAIL T10m setup: port1 not quarantined (pst=%0d iso=%b tries=%0d)",
                     u_dut.pst, u_dut.port_isolated[0], u_dut.port_q_tries[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_scenario = 3'd0;   // device would be supported
            // retry #1: wait P_CHKCONNW after debounce, then force GETSTAT errors
            n = 0;
            while (u_dut.pst != 6'd25 && n < 800000) begin @(posedge clk); n = n + 1; end
            if (u_dut.pst != 6'd25) begin
                $display("FAIL T10m: retry #1 never reached P_CHKCONNW (pst=%0d)", u_dut.pst);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                u_model.getstat_stall = 1'b1;
                n = 0;
                while (!(u_dut.pst == 6'd21 && u_dut.port_q_tries[0] == 4'd1) && n < 800000) begin
                    @(posedge clk); n = n + 1;
                end
                @(negedge clk);
                u_model.getstat_stall = 1'b0;
                if (!(u_dut.pst == 6'd21 && u_dut.port_q_tries[0] == 4'd1)) begin
                    $display("FAIL T10m: retry #1 did not return to P_RUN (pst=%0d tries=%0d)",
                             u_dut.pst, u_dut.port_q_tries[0]);
                    fails = fails + 1;
                end else if (u_dut.port_isolated[0] !== 1'b1) begin
                    $display("FAIL T10m: quarantine cleared on retry #1 error (iso=%b)",
                             u_dut.port_isolated[0]);
                    fails = fails + 1;
                end else begin
                    // retry #2
                    n = 0;
                    while (u_dut.pst != 6'd25 && n < 800000) begin @(posedge clk); n = n + 1; end
                    if (u_dut.pst != 6'd25) begin
                        $display("FAIL T10m: retry #2 never reached P_CHKCONNW (pst=%0d)", u_dut.pst);
                        fails = fails + 1;
                    end else begin
                        @(negedge clk);
                        u_model.getstat_stall = 1'b1;
                        n = 0;
                        while (!(u_dut.pst == 6'd21 && u_dut.port_q_tries[0] == 4'd2) && n < 800000) begin
                            @(posedge clk); n = n + 1;
                        end
                        @(negedge clk);
                        u_model.getstat_stall = 1'b0;
                        if (!(u_dut.pst == 6'd21 && u_dut.port_q_tries[0] == 4'd2)) begin
                            $display("FAIL T10m: retry #2 did not return to P_RUN (pst=%0d tries=%0d)",
                                     u_dut.pst, u_dut.port_q_tries[0]);
                            fails = fails + 1;
                        end else if (u_dut.port_isolated[0] !== 1'b1) begin
                            $display("FAIL T10m: quarantine cleared on retry #2 error (iso=%b)",
                                     u_dut.port_isolated[0]);
                            fails = fails + 1;
                        end else begin
                            resets0 = u_model.port_reset_cmds[1];
                            p0 = u_dut.port_q_tries[0];
                            badflag = 0;
                            for (n = 0; n < ((2 * QUARANTINE_RETRY_MS) + 100) * MS_CYCLES; n = n + 1) begin
                                @(posedge clk);
                                if (u_dut.pst == 6'd24 || u_dut.pst == 6'd28)
                                    badflag = 1;
                                if (u_dut.port_isolated[0] !== 1'b1)
                                    badflag = 1;
                                if (u_dut.port_q_tries[0] != p0)
                                    badflag = 1;
                            end
                            if (badflag || u_model.port_reset_cmds[1] != resets0) begin
                                $display("FAIL T10m: quarantine not stable after exhausted retries (bad=%0d resets %0d->%0d iso=%b tries=%0d)",
                                         badflag, resets0, u_model.port_reset_cmds[1],
                                         u_dut.port_isolated[0], u_dut.port_q_tries[0]);
                                fails = fails + 1;
                            end else begin
                                $display("PASS T10m: failed retry keeps quarantine (iso=1, tries=%0d, no extra debounce/reset)",
                                         p0);
                                @(negedge clk);
                                port1_connected = 1'b0;
                                n = 0;
                                while ((u_dut.port_isolated[0] || u_model.change_conn[1]) && n < 800000) begin
                                    @(posedge clk); n = n + 1;
                                end
                                if (u_dut.port_isolated[0] || u_model.change_conn[1]) begin
                                    $display("FAIL T10m: unplug did not clear quarantine (iso=%b chg=%b)",
                                             u_dut.port_isolated[0], u_model.change_conn[1]);
                                    fails = fails + 1;
                                end else begin
                                    @(negedge clk);
                                    port1_connected = 1'b1;
                                    wait_typ1(4000000, "T10m replug");
                                    if (typ === 2'd1 && ok &&
                                        u_model.d_addr[1] === 7'd2 &&
                                        u_model.d_cfg_on[1] &&
                                        u_dut.slot_ep[0] === 4'd1 &&
                                        !u_dut.port_isolated[0]) begin
                                        $display("PASS T10m: recovery after unplug/replug re-enumerated");
                                        u_model.queue_child(64'h0000_0000_0017_0000);
                                        expect_report(64'h0000_0000_0017_0000, 8'h00,
                                                      8'h17, 8'h00, 8'h00, 8'h00, "T10m report", 200000);
                                    end else begin
                                        $display("FAIL T10m replug: typ=%0d ok=%b addr=%0d cfg=%b ep=%0d iso=%b",
                                                 typ, ok, u_model.d_addr[1], u_model.d_cfg_on[1],
                                                 u_dut.slot_ep[0], u_dut.port_isolated[0]);
                                        fails = fails + 1;
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        @(negedge clk);
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.port2_connected = 1'b0;
        u_model.child_mute = 1'b0;
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10n: port2 slot lost by HID poll errors (muted ctx2); port1 later
        // retries and enumerates its own supported keyboard on slot 0 / addr 2
        $display("=== T10n port2 slot lost by mute; port1 retries on slot 0 ===");
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd2);
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
                 !u_model.port_enable[1] && !u_model.change_conn[1] &&
                 !u_model.change_enable[1] && !u_model.change_reset[1] &&
                 u_dut.port_q_tries[0] == 4'd0) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              !u_dut.port_have_dev[0] && !u_dut.slot_valid[0])) begin
            $display("FAIL T10n setup: port1 not quarantined (pst=%0d iso=%b tries=%0d)",
                     u_dut.pst, u_dut.port_isolated[0], u_dut.port_q_tries[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_scenario = 3'd0;
            u_model.port2_connected = 1'b1;
            wait_typ1(4000000, "T10n port2 enum");
            if (!(typ === 2'd1 && ok) || u_model.d_addr[2] !== 7'd3 ||
                !u_model.d_cfg_on[2] || u_dut.slot_ep[1] !== 4'd1 ||
                !u_dut.slot_valid[1]) begin
                $display("FAIL T10n port2: typ=%0d ok=%b addr=%0d cfg=%b ep=%0d",
                         typ, ok, u_model.d_addr[2], u_model.d_cfg_on[2],
                         u_dut.slot_ep[1]);
                fails = fails + 1;
            end else begin
                u_model.queue_ctx(2, 64'h0000_0000_001A_0000, 4'd8);
                expect_report(64'h0000_0000_001A_0000, 8'h00,
                              8'h1A, 8'h00, 8'h00, 8'h00, "T10n pre-mute report", 200000);
                if (typ === 2'd1 && ok) begin
                    @(negedge clk);
                    u_model.mute_ctx = 4'b0100;   // mute ctx2 only (port2 kbd)
                    n = 0;
                    while (!(u_dut.slot_valid[1] == 1'b0 &&
                             u_dut.port_have_dev[1] == 1'b1) && n < 2000000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (!(u_dut.slot_valid[1] == 1'b0 &&
                          u_dut.port_have_dev[1] == 1'b1 &&
                          u_dut.slot_valid[0] == 1'b0)) begin
                        $display("FAIL T10n mute: slot1=%b phd2=%b slot0=%b",
                                 u_dut.slot_valid[1], u_dut.port_have_dev[1],
                                 u_dut.slot_valid[0]);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T10n mute: slot 1 cleared, port_have_dev[1]=1");
                        @(negedge clk);
                        u_model.mute_ctx = 4'b0000;
                        u_model.port2_connected = 1'b0;
                        n = 0;
                        while ((u_dut.port_have_dev[1] || u_model.port_enable[2] ||
                                u_model.change_conn[2]) && n < 800000) begin
                            @(posedge clk); n = n + 1;
                        end
                        if (u_dut.port_have_dev[1] || u_model.port_enable[2] ||
                            u_model.change_conn[2]) begin
                            $display("FAIL T10n: port2 unplug did not clear port_have_dev[1]");
                            fails = fails + 1;
                        end else begin
                            $display("PASS T10n: port2 unplug cleared port_have_dev[1]");
                            wait_typ1(5000000, "T10n port1 retry");
                            if (typ === 2'd1 && ok &&
                                u_model.d_addr[1] === 7'd2 &&
                                u_model.d_cfg_on[1] &&
                                u_dut.slot_valid[0] && u_dut.slot_ep[0] === 4'd1 &&
                                !u_dut.port_isolated[0]) begin
                                $display("PASS T10n: port1 retry enumerated supported keyboard on slot 0");
                                u_model.queue_child(64'h0000_0000_001B_0000);
                                expect_report(64'h0000_0000_001B_0000, 8'h00,
                                              8'h1B, 8'h00, 8'h00, 8'h00,
                                              "T10n port1 report", 200000);
                            end else begin
                                $display("FAIL T10n retry: typ=%0d ok=%b addr=%0d cfg=%b slot=%b ep=%0d iso=%b",
                                         typ, ok, u_model.d_addr[1], u_model.d_cfg_on[1],
                                         u_dut.slot_valid[0], u_dut.slot_ep[0],
                                         u_dut.port_isolated[0]);
                                fails = fails + 1;
                            end
                        end
                    end
                end
            end
        end
        @(negedge clk);
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10o: 3-port hub: port2 keyboard active in slot 1; a second keyboard
        // on port3 is isolated (single active source per HID type) and does
        // not disturb port2's slot
        $display("=== T10o 3-port: second keyboard on port3 isolated, port2 slot intact ===");
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd3);
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_dut.slot_valid[0] &&
                 !u_model.port_enable[1] && !u_model.change_conn[1] &&
                 !u_model.change_enable[1] && !u_model.change_reset[1] &&
                 u_dut.port_q_tries[0] == 4'd0) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              !u_dut.port_have_dev[0] && !u_dut.slot_valid[0])) begin
            $display("FAIL T10o setup: port1 not quarantined (pst=%0d iso=%b)",
                     u_dut.pst, u_dut.port_isolated[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_scenario = 3'd0;
            u_model.port2_connected = 1'b1;
            wait_typ1(4000000, "T10o port2 enum");
            if (!(typ === 2'd1 && ok) || u_model.d_addr[2] !== 7'd3 ||
                !u_model.d_cfg_on[2] || u_dut.slot_ep[1] !== 4'd1 ||
                !u_dut.slot_valid[1]) begin
                $display("FAIL T10o port2: typ=%0d ok=%b addr=%0d cfg=%b ep=%0d",
                         typ, ok, u_model.d_addr[2], u_model.d_cfg_on[2],
                         u_dut.slot_ep[1]);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                u_model.port3_connected = 1'b1;
                n = 0;
                while (!(u_dut.port_isolated[2] == 1'b1 &&
                         !u_dut.port_have_dev[2] &&
                         !u_dut.slot_valid[2] &&
                         !u_model.port_enable[3]) && n < 4000000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.port_isolated[2] == 1'b1 &&
                      !u_dut.port_have_dev[2] &&
                      !u_dut.slot_valid[2] &&
                      !u_model.port_enable[3])) begin
                    $display("FAIL T10o port3: second keyboard not isolated (iso3=%b phd3=%b slot2=%b en3=%b)",
                             u_dut.port_isolated[2], u_dut.port_have_dev[2],
                             u_dut.slot_valid[2], u_model.port_enable[3]);
                    fails = fails + 1;
                end else if (!(u_dut.slot_valid[1] &&
                               u_dut.slot_ep[1] === 4'd1 &&
                               u_model.d_addr[2] === 7'd3 &&
                               u_model.d_cfg_on[2] &&
                               u_dut.port_isolated[0] === 1'b1)) begin
                    $display("FAIL T10o: port3 touched port2 slot/port1 (slot1=%b ep=%0d addr=%0d cfg=%b iso1=%b)",
                             u_dut.slot_valid[1], u_dut.slot_ep[1],
                             u_model.d_addr[2], u_model.d_cfg_on[2],
                             u_dut.port_isolated[0]);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10o: second keyboard on port3 isolated, port2 slot intact");
                    u_model.queue_ctx(2, 64'h0000_0000_001C_0000, 4'd8);
                    expect_report(64'h0000_0000_001C_0000, 8'h00,
                                  8'h1C, 8'h00, 8'h00, 8'h00,
                                  "T10o port2 report while port3 isolated", 200000);
                end
                @(negedge clk);
                u_model.port2_connected = 1'b0;
                n = 0;
                while ((u_dut.slot_valid[1] || u_dut.port_have_dev[1] ||
                        u_model.port_enable[2] || u_model.change_conn[2]) &&
                       n < 800000) begin
                    @(posedge clk); n = n + 1;
                end
                if (u_dut.slot_valid[1] || u_dut.port_have_dev[1] ||
                    u_model.port_enable[2] || u_model.change_conn[2]) begin
                    $display("FAIL T10o: port2 unplug did not clear slot1/phd2");
                    fails = fails + 1;
                end else begin
                    $display("PASS T10o: port2 unplug cleared slot 1");
                end
            end
        end
        @(negedge clk);
        u_model.port3_connected = 1'b0;
        u_model.port_enable[3] = 1'b0;
        u_model.port2_connected = 1'b0;
        u_model.port1_en_hold = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];

        // T10p: port1 quarantined with a ghost PORT_ENABLE=1 while port2
        // keyboard is active in slot 1: the clear-enable path works and does
        // not disturb port2's slot/reports
        $display("=== T10p port1 ghost enable cleared without disturbing port2 slot ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b0;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        u_model.port1_en_hold = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(4000000, "T10p port2 enum");
        if (!(typ === 2'd1 && ok) || !u_dut.slot_valid[1] ||
            u_model.d_addr[2] !== 7'd3 || u_dut.slot_ep[1] !== 4'd1) begin
            $display("FAIL T10p port2: typ=%0d ok=%b slot=%b addr=%0d ep=%0d",
                     typ, ok, u_dut.slot_valid[1], u_model.d_addr[2],
                     u_dut.slot_ep[1]);
            fails = fails + 1;
        end else begin
            // ghost-enabled quarantine on port1 (enable cannot be cleared)
            @(negedge clk);
            u_model.port1_en_hold = 1'b1;
            u_model.port_enable[1] = 1'b1;
            port1_connected = 1'b1;
            n = 0;
            while (!(u_dut.port_have_dev[0] == 1'b1 &&
                     u_dut.port_isolated[0] == 1'b1 &&
                     u_dut.port_en_seen[0] == 1'b1) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.port_have_dev[0] == 1'b1 &&
                  u_dut.port_isolated[0] == 1'b1 &&
                  u_dut.port_en_seen[0] == 1'b1)) begin
                $display("FAIL T10p port1 setup: quarantined+enabled not reached (phd1=%b iso1=%b en_seen1=%b)",
                         u_dut.port_have_dev[0], u_dut.port_isolated[0],
                         u_dut.port_en_seen[0]);
                fails = fails + 1;
            end else if (!u_dut.slot_valid[1] || u_dut.slot_ep[1] !== 4'd1 ||
                         u_model.d_addr[2] !== 7'd3 || !u_model.d_cfg_on[2]) begin
                $display("FAIL T10p: port1 ghost enable disturbed port2 slot");
                fails = fails + 1;
            end else begin
                $display("PASS T10p setup: port1 quarantined+enabled, port2 slot intact");
                @(negedge clk);
                u_model.port1_en_hold = 1'b0;
                n = 0;
                while (!(u_dut.port_en_seen[0] == 1'b0 &&
                         u_model.port_enable[1] == 1'b0) && n < 800000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.port_en_seen[0] == 1'b0 &&
                      u_model.port_enable[1] == 1'b0)) begin
                    $display("FAIL T10p: port1 PORT_ENABLE never cleared (seen=%b en1=%b)",
                             u_dut.port_en_seen[0], u_model.port_enable[1]);
                    fails = fails + 1;
                end else if (!u_dut.slot_valid[1] || typ !== 2'd1) begin
                    $display("FAIL T10p: port2 slot lost after port1 enable clear (slot=%b typ=%0d)",
                             u_dut.slot_valid[1], typ);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10p: port1 PORT_ENABLE cleared, port2 slot/reports intact");
                    u_model.queue_ctx(2, 64'h0000_0000_001D_0000, 4'd8);
                    expect_report(64'h0000_0000_001D_0000, 8'h00,
                                  8'h1D, 8'h00, 8'h00, 8'h00,
                                  "T10p port2 report after port1 clear", 200000);
                end
            end
        end
        @(negedge clk);
        u_model.port1_en_hold = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.port_enable[3] = 1'b0;
        u_model.port_enable[1] = 1'b0;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // T10q: ghost-enabled isolated port1 (control STALLed -> fails BEFORE
        // SET_ADDRESS, device still at address 0) must block another port's
        // bring-up until its PORT_ENABLE is cleared
        $display("=== T10q ghost enabled port1 blocks port2 until enable cleared ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.ctl_stall_ctx = 4'b0010;   // ctx1: control fails before SET_ADDRESS
        u_model.cfg_media_first = 1'b0;
        u_model.cfg_mouse_first = 1'b0;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.port1_en_hold = 1'b1;
        u_model.port_enable[1] = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.cfg_media_first = 1'b0;
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd1;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
                 u_dut.port_en_seen[0] == 1'b1 && u_model.port_enable[1] == 1'b1 &&
                 !u_dut.port_have_dev[0] && !u_dut.slot_valid[0]) && n < 3000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.pst == 6'd21 && u_dut.port_isolated[0] == 1'b1 &&
              u_dut.port_en_seen[0] == 1'b1 && u_model.port_enable[1] == 1'b1)) begin
            $display("FAIL T10q setup: ghost port1 not reached (pst=%0d iso=%b en_seen=%b en1=%b)",
                     u_dut.pst, u_dut.port_isolated[0], u_dut.port_en_seen[0],
                     u_model.port_enable[1]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            // Keep port 1 faulty across retries so it cannot claim the keyboard.
            u_model.port2_connected = 1'b1;
            badflag = 0;
            for (n = 0; n < 150 * MS_CYCLES; n = n + 1) begin
                @(posedge clk);
                if (u_dut.pst == 6'd24 || u_dut.pst == 6'd25 ||
                    u_dut.pst == 6'd27 || u_dut.pst == 6'd28)
                    badflag = 1;
                if (u_dut.slot_valid[1])
                    badflag = 1;
            end
            if (badflag || !u_model.port_enable[1]) begin
                $display("FAIL T10q: port2 bring-up not blocked by ghost port1 (bad=%0d en1=%b slot1=%b)",
                         badflag, u_model.port_enable[1], u_dut.slot_valid[1]);
                fails = fails + 1;
            end else begin
                $display("PASS T10q: port2 bring-up blocked while port1 ghost enabled");
                @(negedge clk);
                u_model.port1_en_hold = 1'b0;
                n = 0;
                while (!(u_dut.slot_valid[1] && typ === 2'd1) && n < 3000000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.slot_valid[1] && typ === 2'd1 &&
                      u_model.d_addr[2] === 7'd3 && u_dut.slot_ep[1] === 4'd1 &&
                      u_model.port_enable[1] === 1'b0)) begin
                    $display("FAIL T10q post-release: slot1=%b typ=%0d addr=%0d en1=%b",
                             u_dut.slot_valid[1], typ, u_model.d_addr[2],
                             u_model.port_enable[1]);
                    fails = fails + 1;
                end else begin
                    $display("PASS T10q: ghost cleared, port2 enumerated on slot 1/addr 3");
                    u_model.queue_ctx(2, 64'h0000_0000_0001_0000, 4'd8);
                    expect_report(64'h0000_0000_0001_0000, 8'h00,
                                  8'h01, 8'h00, 8'h00, 8'h00, "T10q port2 report", 400000);
                end
            end
        end
        @(negedge clk);
        u_model.port1_en_hold = 1'b0;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.port2_connected = 1'b0;
        u_model.port_enable[1] = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        port1_connected = 1'b1;
        u_model.cfg_scenario = 3'd0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;

        // ==================================================== T11 unplug/replug between polls
        $display("=== T11 unplug/replug between GET_PORT_STATUS polls ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(1500000, "T11 init");
        if (typ === 2'd1 && ok) begin
            // wait for one completed status poll, then toggle device in the gap
            n = 0;
            while (!(u_dut.pst == 6'd22) && n < 400000) begin @(posedge clk); n = n + 1; end
            n = 0;
            while (!(u_dut.pst == 6'd21) && n < 400000) begin @(posedge clk); n = n + 1; end
            while (u_dut.hub_ms > 8'd2) begin @(posedge clk); end
            @(negedge clk);
            r0 = rep_cnt;
            port1_connected = 1'b0;
            repeat (60) @(posedge clk);
            @(negedge clk);
            port1_connected = 1'b1;
            n = 0;
            while (typ !== 2'd0 && n < 400000) begin @(posedge clk); n = n + 1; end
            if (typ !== 2'd0) begin
                $display("FAIL T11: old slot not released on replug-between-polls (typ=%0d)", typ);
                fails = fails + 1;
            end else begin
                repeat (5) @(posedge clk);
                if (rep_cnt == r0 || last_rep !== 64'd0 || key1 !== 8'd0) begin
                    $display("FAIL T11: release report missing on replug (cnt=%0d rep=%016x k1=%02x)",
                             rep_cnt - r0, last_rep, key1);
                    fails = fails + 1;
                end else begin
                    $display("PASS T11: old slot released/keys cleared on replug-between-polls");
                end
            end
            wait_typ1(1500000, "T11 re-enum");
            if (typ === 2'd1 && ok) begin
                @(negedge clk);
                if (u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1] ||
                    u_model.child_setups < 16 || u_dut.slot_ep[0] !== 4'd1 ||
                    !u_model.port_low_speed[1] || !u_model.port_enable[1] ||
                    u_model.change_conn[1] || u_model.change_enable[1] ||
                    u_model.change_reset[1])
                    begin $display("FAIL T11 re-enum: addr=%0d cfg=%b setups=%0d ep=%0d ls=%b en=%b chg=%b%b%b",
                                   u_model.d_addr[1], u_model.d_cfg_on[1],
                                   u_model.child_setups, u_dut.slot_ep[0],
                                   u_model.port_low_speed[1], u_model.port_enable[1],
                                   u_model.change_conn[1], u_model.change_enable[1],
                                   u_model.change_reset[1]);
                          fails = fails + 1; end
                else
                    $display("PASS T11: re-enumerated after replug-between-polls (setups=%0d)",
                             u_model.child_setups);
                u_model.queue_child(64'h0000_0000_000A_0000);
                expect_report(64'h0000_0000_000A_0000, 8'h00,
                              8'h0A, 8'h00, 8'h00, 8'h00, "T11 report after replug", 80000);
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // ==================================================== T12 parser alt/endpoint
        $display("=== T12 parser: alt setting, endpoint required, multiple boot interfaces ===");
        root_kbd_mode = 1'b1;
        port1_connected = 1'b0;
        // T12a: alt1 interface with EP2 must not overwrite alt0 EP1
        set_model_cfg(8'd8, 8'd25, 3'd1, 3'd2);
        reset_and_sync;
        wait_typ1(400000, "T12a alt1");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_dut.slot_ep[0] !== 4'd1 || u_dut.root_iface !== 8'd0 ||
                u_dut.slot_period[0] !== 8'd10)
                begin $display("FAIL T12a: alt1 overwrote endpoint/iface (ep=%0d iface=%0d period=%0d)",
                               u_dut.slot_ep[0], u_dut.root_iface, u_dut.slot_period[0]);
                      fails = fails + 1; end
            else
                $display("PASS T12a: alt0 EP1 kept, alt1 EP2 ignored, FS bInterval=10ms");
            u_model.queue_root(64'h0000_0000_000B_0000);
            expect_report(64'h0000_0000_000B_0000, 8'h00,
                          8'h0B, 8'h00, 8'h00, 8'h00, "T12a report", 80000);
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12b: boot interface in first 128B, endpoint beyond 128 -> reject
        set_model_cfg(8'd8, 8'd25, 3'd2, 3'd2);
        reset_and_sync;
        n = 0;
        while (!conerr && n < 400000) begin @(posedge clk); n = n + 1; end
        if (!conerr) begin
            $display("FAIL T12b: endpoint-beyond-128 config not rejected (typ=%0d pst=%0d)",
                     typ, u_dut.pst);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            scan_setup_wlen(0, 8'h06, 8'h80, 16'd128);
            if (typ !== 2'd0 || u_dut.slot_valid[0] || wlen_hits == 0)
                begin $display("FAIL T12b: slot_valid=%b typ=%0d wlen128=%0d",
                               u_dut.slot_valid[0], typ, wlen_hits); fails = fails + 1; end
            else
                $display("PASS T12b: endpoint-beyond-128 config rejected (no slot)");
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12c: boot interface total<=128 but no interrupt IN endpoint -> reject
        set_model_cfg(8'd8, 8'd25, 3'd3, 3'd2);
        reset_and_sync;
        n = 0;
        while (!conerr && n < 400000) begin @(posedge clk); n = n + 1; end
        if (!conerr) begin
            $display("FAIL T12c: no-endpoint config not rejected (typ=%0d pst=%0d slot_ep=%0d)",
                     typ, u_dut.pst, u_dut.slot_ep[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            if (typ !== 2'd0 || u_dut.slot_valid[0])
                begin $display("FAIL T12c: slot loaded without endpoint (ep=%0d)", u_dut.slot_ep[0]); fails = fails + 1; end
            else
                $display("PASS T12c: missing interrupt IN endpoint rejected (no EP0 slot)");
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12d: two boot alt0 interfaces, second without endpoint -> first pair used
        set_model_cfg(8'd8, 8'd25, 3'd4, 3'd2);
        reset_and_sync;
        wait_typ1(400000, "T12d two-iface no-ep");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_dut.root_iface !== 8'd0 || u_dut.slot_ep[0] !== 4'd1)
                begin $display("FAIL T12d: wrong interface/pair iface=%0d ep=%0d (want 0,1)",
                               u_dut.root_iface, u_dut.slot_ep[0]); fails = fails + 1; end
            else begin
                $display("PASS T12d: first boot alt0 iface0+EP1 kept, second boot iface without EP ignored");
                u_model.queue_root(64'h0000_0000_000F_0000);
                expect_report(64'h0000_0000_000F_0000, 8'h00,
                              8'h0F, 8'h00, 8'h00, 8'h00, "T12d report", 80000);
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12e: first boot alt0 has no endpoint, second boot alt0 has EP1 ->
        // candidate discarded; iface1+EP1 selected as a consistent pair
        set_model_cfg(8'd8, 8'd25, 3'd5, 3'd2);
        reset_and_sync;
        wait_typ1(400000, "T12e ep-second");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            if (u_dut.root_iface !== 8'd1 || u_dut.slot_ep[0] !== 4'd1)
                begin $display("FAIL T12e: wrong interface/pair iface=%0d ep=%0d (want 1,1)",
                               u_dut.root_iface, u_dut.slot_ep[0]); fails = fails + 1; end
            else begin
                $display("PASS T12e: boot iface0 without EP discarded, iface1+EP1 chosen");
                u_model.queue_root(64'h0000_0000_0010_0000);
                expect_report(64'h0000_0000_0010_0000, 8'h00,
                              8'h10, 8'h00, 8'h00, 8'h00, "T12e report", 80000);
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12f: composite keyboard total=140, boot iface+EP1 in first 128B
        // (direct FS root path, root_kbd_mode=1)
        set_model_cfg(8'd8, 8'd140, 3'd7, 3'd2);
        reset_and_sync;
        wait_typ1(600000, "T12f composite >128");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            scan_setup_wlen(0, 8'h06, 8'h80, 16'd128);
            if (u_dut.root_type !== 3'd2 || u_dut.slot_ep[0] !== 4'd1 ||
                u_dut.root_iface !== 8'd0 ||
                u_dut.slot_period[0] !== 8'd10 || u_dut.cfg_total_p !== 16'd140 ||
                wlen_hits == 0 || !u_model.d_cfg_on[0]) begin
                $display("FAIL T12f: composite >128 rejected/misparsed (type=%0d ep=%0d iface=%0d per=%0d total=%0d wlen=%0d cfg=%b)",
                         u_dut.root_type, u_dut.slot_ep[0], u_dut.root_iface,
                         u_dut.slot_period[0], u_dut.cfg_total_p,
                         wlen_hits, u_model.d_cfg_on[0]);
                fails = fails + 1;
            end else begin
                $display("PASS T12f: composite 140B keyboard accepted on direct FS root (type=2 ep=1 iface=0 iv=10, wlen128)");
                u_model.queue_root(64'h0000_0000_001E_0000);
                expect_report(64'h0000_0000_001E_0000, 8'h00,
                              8'h1E, 8'h00, 8'h00, 8'h00, "T12f report", 80000);
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        // T12g: same composite keyboard through hub child path (C_CFGFP)
        root_kbd_mode = 1'b0;
        port1_connected = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        set_model_cfg(8'd8, 8'd140, 3'd7, 3'd2);
        reset_and_sync;
        wait_typ1(1500000, "T12g hub composite");
        if (typ === 2'd1 && ok) begin
            @(negedge clk);
            scan_setup_wlen(1, 8'h06, 8'h80, 16'd128);
            if (!u_dut.slot_valid[0] || u_dut.slot_ep[0] !== 4'd1 ||
                u_dut.slot_period[0] !== 8'd10 ||
                u_model.d_addr[1] !== 7'd2 || !u_model.d_cfg_on[1] ||
                wlen_hits == 0) begin
                $display("FAIL T12g: child composite >128 rejected/misparsed (slot=%b ep=%0d per=%0d addr=%0d cfg=%b wlen=%0d)",
                         u_dut.slot_valid[0], u_dut.slot_ep[0],
                         u_dut.slot_period[0], u_model.d_addr[1], u_model.d_cfg_on[1],
                         wlen_hits);
                fails = fails + 1;
            end else begin
                $display("PASS T12g: composite 140B keyboard accepted via hub child (ep=1 iv=10, wlen128)");
                u_model.queue_child(64'h0000_0000_001F_0000);
                expect_report(64'h0000_0000_001F_0000, 8'h00,
                              8'h1F, 8'h00, 8'h00, 8'h00, "T12g report", 200000);
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif
        root_kbd_mode = 1'b0;

        // ==================================================== T13 status IN NAK retry pause
        $display("=== T13 status IN NAK retries with pause / bounded budget ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b0;
        u_model.status_nak_left[0] = 8'd12;
        u_model.status_naks[0] = 0;
        stin_dly_cycles = 0;
        reset_and_sync;
        wait_ok_only(900000, "T13 NAK12");
        if (ok) begin
            @(negedge clk);
            count_root_req(8'h05, 8'h00);
            if (u_model.status_naks[0] < 12 || cnt_tmp != 1 ||
                stin_dly_cycles < (12 * (CTL_RETRY_MS * MS_CYCLES - 16)) ||
                !u_model.d_cfg_on[0])
                begin $display("FAIL T13 NAK12: naks=%0d setaddr_setups=%0d dly_cycles=%0d cfg=%b",
                               u_model.status_naks[0], cnt_tmp,
                               stin_dly_cycles, u_model.d_cfg_on[0]);
                      fails = fails + 1; end
            else
                $display("PASS T13: 12 status NAKs retried with pause (dly=%0d cycles, 1 SETUP)",
                         stin_dly_cycles);
        end else
            $display("FAIL T13: enumeration failed after 12 status NAKs");
        // exhaustion: 255 NAKs -> bounded failure, no hang; clear and recover
        @(negedge clk);
        u_model.status_nak_left[0] = 8'd255;
        u_model.status_naks[0] = 0;
        reset_and_sync;
        n = 0;
        while (!conerr && n < 1200000) begin @(posedge clk); n = n + 1; end
        if (!conerr) begin
            $display("FAIL T13 exhaust: host did not report conerr (n=%0d pst=%0d)", n, u_dut.pst);
            fails = fails + 1;
        end else begin
            $display("PASS T13 exhaust: status NAK budget exhausted -> conerr after %0d clocks", n);
        end
        @(negedge clk);
        u_model.status_nak_left[0] = 8'd0;
        wait_ok_only(900000, "T13 recover");
        if (!ok) $display("FAIL T13 recover: did not recover");
        else      $display("PASS T13 recover: recovered after clearing NAK storm");
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // ==================================================== T14 SOF guard
        $display("=== T14 SOF frame guard / boundary LS IN timeout ===");
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        port1_connected = 1'b1;
        reset_and_sync;
        wait_typ1(1500000, "T14 init");
        if (typ === 2'd1 && ok) begin
            // (a) a poll request that arrives inside the guard window must not
            // start until SOF
            found = 0;
            for (n = 0; n < 1200000 && !found; n = n + 1) begin
                @(posedge clk);
                if (u_dut.arb_st == 2'd0 && u_dut.pol_st == 2'd1 &&
                    u_dut.slot_valid[0] && !u_dut.sof_pend &&
                    ((SOF_CYCLES - u_dut.sof_cnt) <= FRAME_GUARD_CYCLES))
                    found = 1;
            end
            if (!found) begin
                $display("FAIL T14: no poll request observed inside SOF guard window");
                fails = fails + 1;
            end else begin
                for (k = 0; k < 4; k = k + 1) begin
                    @(posedge clk);
                    if (u_dut.sie_start && (u_dut.arb_kind != 2'd3)) begin
                        $display("FAIL T14: non-SOF started inside guard window");
                        fails = fails + 1;
                    end
                end
                $display("PASS T14a: poll request inside guard window deferred");
            end
            // (b) grant a fresh poll 2 clocks above the guard boundary and let
            // its LS IN time out (device skips); SOF must not be delayed
            found = 0;
            for (n = 0; n < 2000000 && !found; n = n + 1) begin
                @(negedge clk);
                if (!found && u_dut.arb_st == 2'd0 && u_dut.pol_st == 2'd1 &&
                    u_dut.slot_valid[0] && !u_dut.sof_pend && !u_dut.sie_start &&
                    ((SOF_CYCLES - u_dut.sof_cnt) > (FRAME_GUARD_CYCLES + 4))) begin
                    // p_req is already pending and arb is idle: position the
                    // frame 2 clocks above the guard boundary before next edge
                    u_model.skip_next_in[1] = 1'b1;
                    u_dut.sof_cnt = SOF_CYCLES - (FRAME_GUARD_CYCLES + 3);
                    found = 1;
                end
            end
            if (!found) begin
                $display("FAIL T14: could not set up near-boundary poll");
                fails = fails + 1;
            end else begin
                @(posedge clk);
                @(negedge clk);
                if (!(u_dut.arb_st == 2'd1 && u_dut.arb_owner == 2'd1 &&
                      u_dut.arb_kind == 2'd2)) begin
                    $display("FAIL T14: poll not granted at guard+2 boundary (st=%0d owner=%0d kind=%0d)",
                             u_dut.arb_st, u_dut.arb_owner, u_dut.arb_kind);
                    fails = fails + 1;
                end else begin
                    $display("T14: LS IN started 2 clocks above guard boundary");
                end
                n = 0;
                while (u_model.skip_next_in[1] && n < 80000) begin @(posedge clk); n = n + 1; end
                if (u_model.skip_next_in[1]) begin
                    $display("FAIL T14: near-boundary poll never granted"); fails = fails + 1;
                end else begin
                    repeat (30000) @(posedge clk);
                    u_model.queue_child(64'h0000_0000_000C_0000);
                    expect_report(64'h0000_0000_000C_0000, 8'h00,
                                  8'h0C, 8'h00, 8'h00, 8'h00, "T14 report after boundary timeout", 80000);
                    if (typ === 2'd1 && ok)
                        $display("PASS T14: boundary LS IN timeout does not delay SOF, poll continues");
                end
            end
        end
`ifdef MUT_STOP
        if (fails != 0) begin $display("TEST FAIL: %0d errors", fails); $finish; end
`endif

        // ==================================================== T15 directed model unit
        $display("=== T15 model: FS->LS route reject, CS_SOUT length ===");
        // FS IN token to LS child must be ignored (no response) and counted
        @(negedge clk);
        u_route_model.port_powered[1] = 1'b1;
        u_route_model.port_enable[1]  = 1'b1;
        u_route_model.port_reset[1]   = 1'b0;
        u_route_model.conn_prev[1]    = 1'b1;
        u_route_model.d_addr[1]       = 7'd2;
        u_route_model.fs_to_ls_err    = 0;
        u_route_model.child_pkts      = 0;
        rm_tx_count = 0;
        rm_send_token(4'h9, {4'd1, 7'd2});     // IN token addr 2 ep 1, FS
        repeat (20) @(posedge clk);
        if (u_route_model.fs_to_ls_err != 1 || rm_tx_count != 0 ||
            u_route_model.child_pkts != 0)
            begin $display("FAIL T15 FS->LS: err=%0d tx=%0d child_pkts=%0d",
                           u_route_model.fs_to_ls_err, rm_tx_count,
                           u_route_model.child_pkts); fails = fails + 1; end
        else
            $display("PASS T15: FS packet to LS child ignored/counted, no response");

        // LS OUT token to child followed by FS DATA1 (no PRE) must be rejected
        @(negedge clk);
        u_route_model.d_addr[1]       = 7'd2;
        u_route_model.port_powered[1] = 1'b1;
        u_route_model.port_enable[1]  = 1'b1;
        u_route_model.port_reset[1]   = 1'b0;
        u_route_model.conn_prev[1]    = 1'b1;
        u_route_model.bad_speed_pkts  = 0;
        u_route_model.fs_to_ls_err    = 0;
        rm_tx_count = 0;
        rm_send_token_ls(4'h1, 11'd2);         // LS OUT token addr2 ep0
        rm_send_data(4'hB, 8'h00, 0);          // FS DATA1 (no PRE) to LS child
        repeat (20) @(posedge clk);
        if (u_route_model.bad_speed_pkts != 1 || rm_tx_count != 0 ||
            u_route_model.fs_to_ls_err != 0)
            begin $display("FAIL T15 LS DATA speed: bad_speed=%0d tx=%0d fs_err=%0d",
                           u_route_model.bad_speed_pkts, rm_tx_count,
                           u_route_model.fs_to_ls_err); fails = fails + 1; end
        else
            $display("PASS T15: LS token + FS DATA to LS child rejected (no ACK)");

        // CS_SOUT with non-zero DATA1 must not be ACKed; ZLP is ACKed
        @(negedge clk);
        u_route_model.d_addr[0]    = 7'd0;
        u_route_model.d_cstage[0]  = 3'd4;     // CS_SOUT
        u_route_model.bad_pkts     = 0;
        u_route_model.child_pkts   = 0;
        rm_tx_count = 0;
        rm_send_token(4'h1, 11'd0);            // OUT token addr0 ep0
        rm_send_data(4'hB, 8'hAA, 1);          // DATA1 1 byte
        repeat (10) @(posedge clk);
        if (u_route_model.d_cstage[0] !== 3'd4 || rm_tx_count != 0 ||
            u_route_model.bad_pkts == 0)
            begin $display("FAIL T15 CS_SOUT len!=0: stage=%0d tx=%0d bad=%0d",
                           u_route_model.d_cstage[0], rm_tx_count,
                           u_route_model.bad_pkts); fails = fails + 1; end
        rm_send_token(4'h1, 11'd0);            // OUT token addr0 ep0
        rm_send_data(4'hB, 8'h00, 0);          // DATA1 ZLP
        repeat (100) @(posedge clk);
        if (u_route_model.d_cstage[0] !== 3'd0 || rm_tx_count == 0)
            begin $display("FAIL T15 CS_SOUT ZLP: stage=%0d tx=%0d",
                           u_route_model.d_cstage[0], rm_tx_count);
                  fails = fails + 1; end
        else
            $display("PASS T15: status OUT rejects non-zero data and ACKs ZLP");

        // ==================================================== T16 multi-HID
        $display("=== T16 multi-HID: keyboard + mouse + gamepad behind one hub ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd3);
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_kind[3] = 2'd3;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.dev_ls[3] = 1'b1;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(4000000, "T16 kbd");
        if (!(kbd_on && !mouse_on && !game_on &&
              u_model.d_addr[1] === 7'd2 && u_dut.slot_valid[0] &&
              u_dut.slot_period[0] === 8'd10)) begin
            $display("FAIL T16 kbd setup: kbd_on=%b mouse=%b game=%b addr=%0d slot0=%b per=%0d",
                     kbd_on, mouse_on, game_on, u_model.d_addr[1],
                     u_dut.slot_valid[0], u_dut.slot_period[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_binterval = 8'd8;
            u_model.port2_connected = 1'b1;
            n = 0;
            while (!(u_dut.slot_valid[1] && mouse_on) && n < 4000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.slot_valid[1] && mouse_on && kbd_on && !game_on &&
                  u_model.d_addr[2] === 7'd3 && u_model.d_cfg_on[2] &&
                  u_dut.slot_ep[1] === 4'd1 &&
                  u_dut.slot_period[1] === 8'd8 &&
                  u_model.d_proto_seen[2] && !u_model.d_led_seen[2])) begin
                $display("FAIL T16 mouse setup: slot1=%b mouse=%b addr=%0d cfg=%b ep=%0d per=%0d proto=%b led=%b",
                         u_dut.slot_valid[1], mouse_on, u_model.d_addr[2],
                         u_model.d_cfg_on[2], u_dut.slot_ep[1],
                         u_dut.slot_period[1], u_model.d_proto_seen[2],
                         u_model.d_led_seen[2]);
                fails = fails + 1;
            end else begin
                @(negedge clk);
                u_model.cfg_binterval = 8'd6;
                u_model.port3_connected = 1'b1;
                n = 0;
                while (!(u_dut.slot_valid[2] && game_on) && n < 4000000) begin
                    @(posedge clk); n = n + 1;
                end
                // Inspect the requests, not only flags set by accepted ones.
                badflag = (u_model.ctx_setups[3] > 64);
                for (i2 = 0; i2 < 64 && i2 < u_model.ctx_setups[3]; i2 = i2 + 1)
                    if (u_model.ctx_setup_log[192+i2][15:0] == 16'h0B21 ||
                        u_model.ctx_setup_log[192+i2][15:0] == 16'h0921)
                        badflag = 1;
                if (!(u_dut.slot_valid[2] && game_on && kbd_on && mouse_on &&
                      u_model.d_addr[3] === 7'd4 && u_model.d_cfg_on[3] &&
                      u_dut.slot_ep[2] === 4'd1 &&
                      u_dut.slot_period[2] === 8'd6 &&
                      !badflag && !u_model.d_proto_seen[3] && !u_model.d_led_seen[3])) begin
                    if (badflag)
                        $display("FAIL T16: forbidden gamepad class request or incomplete SETUP log");
                    $display("FAIL T16 gamepad setup: slot2=%b game=%b addr=%0d cfg=%b per=%0d proto=%b led=%b",
                             u_dut.slot_valid[2], game_on, u_model.d_addr[3],
                             u_model.d_cfg_on[3], u_dut.slot_period[2],
                             u_model.d_proto_seen[3], u_model.d_led_seen[3]);
                    fails = fails + 1;
                end else begin
                    $display("PASS T16 setup: kbd+addr2/p10, mouse+addr3/p8, gamepad+addr4/p6");
                    scan_hid_rep_req(1, 8'd0);
                    if (rep_any_hits != 0) begin
                        $display("FAIL T16: boot keyboard got HID report descriptor request (%0d)", rep_any_hits);
                        fails = fails + 1;
                    end
                    scan_hid_rep_req(2, 8'd0);
                    if (rep_any_hits != 0) begin
                        $display("FAIL T16: boot mouse got HID report descriptor request (%0d)", rep_any_hits);
                        fails = fails + 1;
                    end
                    scan_hid_rep_req(3, 8'd0);
                    if (rep_req_hits == 0 || rep_req_bad ||
                        rep_any_hits != rep_req_hits ||
                        rep_cfg_idx < 0 || rep_req_idx <= rep_cfg_idx) begin
                        $display("FAIL T16: gamepad report descriptor request bad (hits=%0d any=%0d bad=%0d cfg=%0d req=%0d)",
                                 rep_req_hits, rep_any_hits, rep_req_bad,
                                 rep_cfg_idx, rep_req_idx);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T16: gamepad GET_DESCRIPTOR(0x22) after SET_CONFIGURATION (wIndex=0 wLength=6)");
                    end
                    // keyboard report while mouse and gamepad are active
                    r0 = krep_cnt;
                    u_model.queue_child(64'h0000_0000_0004_0000);
                    n = 0;
                    while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                    if (krep_cnt == r0 || key1 !== 8'h04) begin
                        $display("FAIL T16 kbd report: krep=%0d k1=%02x",
                                 krep_cnt - r0, key1);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T16 kbd report with mouse+gamepad active (k1=%02x)", key1);
                    end
                    // mouse report: btn=0x02, dx=+5, dy=-3
                    r0 = mrep_cnt;
                    u_model.queue_ctx(2, 64'h0000_0000_00FD_0502, 4'd3);
                    n = 0;
                    while (mrep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                    if (mrep_cnt == r0 || mouse_btn !== 8'h02 ||
                        mouse_dx !== 8'sd5 || mouse_dy !== -8'sd3 ||
                        key1 !== 8'h04) begin
                        $display("FAIL T16 mouse report: mrep=%0d btn=%02x dx=%0d dy=%0d k1=%02x",
                                 mrep_cnt - r0, mouse_btn, mouse_dx, mouse_dy, key1);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T16 mouse report (btn=%02x dx=%0d dy=%0d), kbd key held",
                                 mouse_btn, mouse_dx, mouse_dy);
                    end
                    // gamepad report: b0=0F b1=80 b3=00(->left) b4=C0(->down)
                    // b5=60(a,b) b6=30(sel,sta)
                    u_model.queue_ctx(3, 64'h0030_60C0_0000_800F, 4'd8);
                    n = 0;
                    while (!(game_l && game_d) && n < 400000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (!(game_l && game_d && !game_r && !game_u &&
                          game_a && game_b && !game_x && !game_y &&
                          game_sel && game_sta)) begin
                        $display("FAIL T16 gamepad report: l=%b r=%b u=%b d=%b a=%b b=%b x=%b y=%b sel=%b sta=%b",
                                 game_l, game_r, game_u, game_d, game_a, game_b,
                                 game_x, game_y, game_sel, game_sta);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T16 gamepad report (left+down+A+B+sel+sta)");
                    end
                    // keyboard release must not disturb mouse/gamepad state
                    r0 = krep_cnt;
                    u_model.queue_child(64'd0);
                    n = 0;
                    while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                    if (krep_cnt == r0 || key1 !== 8'h00 || !game_l || !game_d ||
                        mouse_btn !== 8'h02) begin
                        $display("FAIL T16 kbd release: k1=%02x game_l=%b mouse_btn=%02x",
                                 key1, game_l, mouse_btn);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T16 kbd release kept gamepad/mouse state");
                    end
                end
            end
        end

        // ==================================================== T17 hot unplug one HID
        $display("=== T17 unplug/replug mouse only, kbd+gamepad keep running ===");
        if (kbd_on && mouse_on && game_on) begin
            @(negedge clk);
            u_model.port2_connected = 1'b0;
            n = 0;
            while ((u_dut.slot_valid[1] || mouse_on) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (u_dut.slot_valid[1] || mouse_on || !kbd_on || !game_on) begin
                $display("FAIL T17 unplug mouse: slot1=%b mouse=%b kbd=%b game=%b",
                         u_dut.slot_valid[1], mouse_on, kbd_on, game_on);
                fails = fails + 1;
            end else begin
                // keyboard still reports
                r0 = krep_cnt;
                u_model.queue_child(64'h0000_0000_0005_0000);
                n = 0;
                while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                if (krep_cnt == r0 || key1 !== 8'h05 || !game_l || !game_d) begin
                    $display("FAIL T17 after mouse unplug: k1=%02x game_l=%b d=%b",
                             key1, game_l, game_d);
                    fails = fails + 1;
                end else begin
                    $display("PASS T17: unplug mouse kept kbd+gamepad (k1=%02x)", key1);
                end
                // replug mouse -> re-enumerates on slot 1 / addr 3
                @(negedge clk);
                u_model.port2_connected = 1'b1;
                n = 0;
                while (!(u_dut.slot_valid[1] && mouse_on) && n < 4000000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.slot_valid[1] && mouse_on &&
                      u_model.d_addr[2] === 7'd3)) begin
                    $display("FAIL T17 replug mouse: slot1=%b mouse=%b addr=%0d",
                             u_dut.slot_valid[1], mouse_on, u_model.d_addr[2]);
                    fails = fails + 1;
                end else begin
                    r0 = mrep_cnt;
                    u_model.queue_ctx(2, 64'h0000_0000_00FC_0301, 4'd3);
                    n = 0;
                    while (mrep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                    if (mrep_cnt == r0 || mouse_btn !== 8'h01 ||
                        mouse_dx !== 8'sd3 || mouse_dy !== -8'sd4) begin
                        $display("FAIL T17 mouse replug report: btn=%02x dx=%0d dy=%0d",
                                 mouse_btn, mouse_dx, mouse_dy);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T17: mouse replug re-enumerated and reports (btn=%02x dx=%0d dy=%0d)",
                                 mouse_btn, mouse_dx, mouse_dy);
                    end
                end
            end
        end else begin
            $display("FAIL T17 skipped: not all three HID present");
            fails = fails + 1;
        end
        $display("=== T17b recover mouse after IN timeouts without disconnect ===");
        @(negedge clk);
        u_model.mute_ctx[2] = 1'b1;
        n = 0;
        while (mouse_on && n < 800000) begin
            @(negedge clk); n = n + 1;
        end
        u_model.mute_ctx[2] = 1'b0;
        if (n == 0 || mouse_on || !kbd_on || !game_on) begin
            $display("FAIL T17b: did not retire only the mouse slot");
            fails = fails + 1;
        end else begin
            n = 0;
            while (!mouse_on && n < 1000000) begin
                @(negedge clk); n = n + 1;
            end
            if (!mouse_on || !kbd_on || !game_on || u_model.d_addr[2] !== 7'd3) begin
                $display("FAIL T17b: mouse did not recover without unplug");
                fails = fails + 1;
            end else begin
                // Port 2 has just recovered; port 3 must be next in the scan.
                if (u_dut.cur_port !== 2'd2) begin
                    $display("FAIL T17b: port scan did not advance after recovery");
                    fails = fails + 1;
                end
                r0 = mrep_cnt;
                u_model.queue_ctx(2, 64'h0000_0000_0004_FD02, 4'd3);
                n = 0;
                while (mrep_cnt == r0 && n < 400000) begin
                    @(negedge clk); n = n + 1;
                end
                if (mrep_cnt == r0 || mouse_btn !== 8'h02 ||
                    mouse_dx !== -8'sd3 || mouse_dy !== 8'sd4 ||
                    !kbd_on || !game_on) begin
                    $display("FAIL T17b: no valid mouse report after recovery");
                    fails = fails + 1;
                end else $display("PASS T17b: mouse reports after recovery without unplug");
            end
        end
        @(negedge clk);
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.dev_kind[2] = 2'd1;
        u_model.dev_kind[3] = 2'd1;

        // ==================================================== T18 direct FS mouse/gamepad at root
        $display("=== T18 direct FS mouse and gamepad at the root port ===");
        root_kbd_mode = 1'b1;
        u_model.root_kind = 2'd2;
        port1_connected = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_binterval = 8'd8;
        reset_and_sync;
        n = 0;
        while (!(ok && typ === 2'd2 && mouse_on) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(ok && typ === 2'd2 && mouse_on && !kbd_on && !game_on &&
              u_model.d_proto_seen[0] && !u_model.d_led_seen[0] &&
              u_dut.slot_ep[0] === 4'd1)) begin
            $display("FAIL T18 root mouse: ok=%b typ=%0d mouse=%b proto=%b led=%b ep=%0d",
                     ok, typ, mouse_on, u_model.d_proto_seen[0],
                     u_model.d_led_seen[0], u_dut.slot_ep[0]);
            fails = fails + 1;
        end else begin
            r0 = mrep_cnt;
            u_model.queue_ctx(0, 64'h0000_0000_0002_0704, 4'd3);
            n = 0;
            while (mrep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
            if (mrep_cnt == r0 || mouse_btn !== 8'h04 ||
                mouse_dx !== 8'sd7 || mouse_dy !== 8'sd2) begin
                $display("FAIL T18 root mouse report: btn=%02x dx=%0d dy=%0d",
                         mouse_btn, mouse_dx, mouse_dy);
                fails = fails + 1;
            end else begin
                $display("PASS T18: direct FS mouse enumerated and reports (btn=%02x dx=%0d dy=%0d)",
                         mouse_btn, mouse_dx, mouse_dy);
            end
        end
        // direct FS gamepad at root: no SET_PROTOCOL/SET_REPORT
        u_model.root_kind = 2'd3;
        reset_and_sync;
        n = 0;
        while (!(ok && typ === 2'd3 && game_on) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(ok && typ === 2'd3 && game_on && !kbd_on && !mouse_on &&
              !u_model.d_proto_seen[0] && !u_model.d_led_seen[0] &&
              u_dut.slot_ep[0] === 4'd1)) begin
            $display("FAIL T18 root gamepad: ok=%b typ=%0d game=%b proto=%b led=%b ep=%0d",
                     ok, typ, game_on, u_model.d_proto_seen[0],
                     u_model.d_led_seen[0], u_dut.slot_ep[0]);
            fails = fails + 1;
        end else begin
            u_model.queue_ctx(0, 64'h0030_60C0_0000_800F, 4'd8);
            n = 0;
            while (!(game_l && game_d) && n < 400000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(game_l && game_d && game_a && game_b && game_sel && game_sta)) begin
                $display("FAIL T18 root gamepad report: l=%b d=%b a=%b b=%b sel=%b sta=%b",
                         game_l, game_d, game_a, game_b, game_sel, game_sta);
                fails = fails + 1;
            end else begin
                $display("PASS T18: direct FS gamepad enumerated and reports");
            end
        end
        root_kbd_mode = 1'b0;
        u_model.root_kind = 2'd1;
        port1_connected = 1'b1;

        // ==================================================== T19 fairness bInterval=1
        $display("=== T19 fairness: bInterval=1 NAKing keyboard does not starve mouse ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_media_first = 1'b0;
        u_model.cfg_binterval = 8'd1;
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b0;
        u_model.dev_ls[2] = 1'b0;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(4000000, "T19 kbd p1");
        if (!(u_dut.slot_valid[0] && u_dut.slot_period[0] === 8'd1)) begin
            $display("FAIL T19 kbd setup: slot0=%b per=%0d",
                     u_dut.slot_valid[0], u_dut.slot_period[0]);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.cfg_binterval = 8'd8;
            u_model.port2_connected = 1'b1;
            n = 0;
            while (!(u_dut.slot_valid[1] && mouse_on) && n < 4000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.slot_valid[1] && mouse_on &&
                  u_dut.slot_period[1] === 8'd8 &&
                  u_model.d_addr[2] === 7'd3)) begin
                $display("FAIL T19 mouse setup: slot1=%b mouse=%b per=%0d addr=%0d pst=%0d cp=%0d phd=%b iso=%b polls=%0d",
                         u_dut.slot_valid[1], mouse_on, u_dut.slot_period[1],
                         u_model.d_addr[2], u_dut.pst, u_dut.cur_port,
                         u_dut.port_have_dev, u_dut.port_isolated,
                         u_model.port_status_polls[2]);
                fails = fails + 1;
            end else begin
                r0 = mrep_cnt;
                u_model.queue_ctx(2, 64'h0000_0000_0001_0201, 4'd3);
                n = 0;
                while (mrep_cnt == r0 && n < 600000) begin @(posedge clk); n = n + 1; end
                if (mrep_cnt == r0 || mouse_btn !== 8'h01 ||
                    mouse_dx !== 8'sd2 || mouse_dy !== 8'sd1) begin
                    $display("FAIL T19 mouse starved: mrep=%0d btn=%02x dx=%0d dy=%0d",
                             mrep_cnt - r0, mouse_btn, mouse_dx, mouse_dy);
                    fails = fails + 1;
                end else begin
                    r0 = krep_cnt;
                    u_model.queue_child(64'h0000_0000_0003_0000);
                    n = 0;
                    while (krep_cnt == r0 && n < 600000) begin @(posedge clk); n = n + 1; end
                    if (krep_cnt == r0 || key1 !== 8'h03) begin
                        $display("FAIL T19 kbd after mouse: krep=%0d k1=%02x",
                                 krep_cnt - r0, key1);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T19: bInterval=1 kbd did not starve mouse (both report)");
                        // Scheduler-only stress: both endpoints now due every tick.
                        // Require grants to different slots between two ticks.
                        @(negedge clk);
                        u_dut.slot_period[1] = 8'd1;
                        found = 0;
                        badflag = 0;
                        for (n = 0; n < 2 * SOF_CYCLES; n = n + 1) begin
                            @(posedge clk);
                            if (u_dut.ms_tick) badflag = 0;
                            if (u_dut.p_gnt)
                                badflag = badflag | (1 << u_dut.p_sel);
                            if (badflag == 3) found = 1;
                        end
                        if (!found) begin
                            $display("FAIL T19b: no tick served both FS slots");
                            fails = fails + 1;
                        end else $display("PASS T19b: both FS slots served within one tick");
                        // Align a tick with a real keyboard completion. Sample
                        // after NBA updates, before another tick can hide a loss.
                        @(negedge clk);
                        n = 0;
                        while (!(u_dut.p_done && u_dut.p_sel == 0) &&
                               n < 2 * SOF_CYCLES) begin
                            @(negedge clk); n = n + 1;
                        end
                        if (n == 2 * SOF_CYCLES) begin
                            $display("FAIL T19c: missing keyboard completion");
                            fails = fails + 1;
                        end else begin
                            force u_dut.ms_tick = 1'b1;
                            @(posedge clk); #1;
                            release u_dut.ms_tick;
                            u_dut.ms_tick = 1'b0;
                            if (u_dut.poll_pending[1:0] !== 2'b11) begin
                                $display("FAIL T19c: lost tick at completion");
                                fails = fails + 1;
                            end else $display("PASS T19c: both requests retained at completion");
                        end
                        // SIE completion precedes the registered p_done by one clock.
                        @(negedge clk);
                        n = 0;
                        while (!(u_dut.sie_done && u_dut.arb_owner == 1 &&
                                 u_dut.p_sel == 0) && n < 2 * SOF_CYCLES) begin
                            @(negedge clk); n = n + 1;
                        end
                        if (n == 2 * SOF_CYCLES) begin
                            $display("FAIL T19d: missing keyboard SIE completion");
                            fails = fails + 1;
                        end else begin
                            force u_dut.ms_tick = 1'b1;
                            @(posedge clk); #1;
                            release u_dut.ms_tick;
                            u_dut.ms_tick = 1'b0;
                            if (u_dut.p_done !== 1'b1) begin
                                $display("FAIL T19d: incorrect completion alignment");
                                fails = fails + 1;
                            end
                            @(posedge clk); #1;
                            if (u_dut.poll_pending[1:0] !== 2'b11) begin
                                $display("FAIL T19d: delayed completion erased next poll");
                                fails = fails + 1;
                            end else $display("PASS T19d: tick retained across delayed completion");
                        end
                    end
                end
            end
        end
        @(negedge clk);
        u_model.port2_connected = 1'b0;
        u_model.port_enable[2] = 1'b0;
        u_model.cfg_binterval = 8'd10;

        // ==================================================== T20 short gamepad report
        $display("=== T20 gamepad short 2-byte report FF 80 -> right only ===");
        root_kbd_mode = 1'b1;
        u_model.root_kind = 2'd3;
        port1_connected = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_binterval = 8'd8;
        reset_and_sync;
        n = 0;
        while (!(ok && typ === 2'd3 && game_on) && n < 1500000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(ok && typ === 2'd3 && game_on)) begin
            $display("FAIL T20 setup: ok=%b typ=%0d game=%b", ok, typ, game_on);
            fails = fails + 1;
        end else begin
            u_model.queue_ctx(0, 64'h0000_0000_0000_80FF, 4'd2);
            n = 0;
            while (!game_r && n < 400000) begin @(posedge clk); n = n + 1; end
            if (!(game_r && !game_l && !game_u && !game_d)) begin
                $display("FAIL T20 short gamepad: l=%b r=%b u=%b d=%b (want right only)",
                         game_l, game_r, game_u, game_d);
                fails = fails + 1;
            end else begin
                $display("PASS T20: 2-byte gamepad report FF 80 gave right only (no fake axes)");
            end
        end
        @(negedge clk);
        root_kbd_mode = 1'b0;
        u_model.root_kind = 2'd1;

        // ==================================================== T21 media iface before boot kbd
        $display("=== T21 config: generic HID iface before boot keyboard iface ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_media_first = 1'b1;
        u_model.dev_kind[1] = 2'd1;
        u_model.cfg_binterval = 8'd10;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(3000000, "T21 media+boot kbd");
        if (!(typ === 2'd1 && ok && u_dut.slot_valid[0] &&
              u_dut.slot_ep[0] === 4'd1 &&
              u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1])) begin
            $display("FAIL T21: boot kbd hidden by preceding generic iface (typ=%0d ok=%b slot0=%b ep=%0d addr=%0d cfg=%b)",
                     typ, ok, u_dut.slot_valid[0], u_dut.slot_ep[0],
                     u_model.d_addr[1], u_model.d_cfg_on[1]);
            fails = fails + 1;
        end else begin
            u_model.queue_child(64'h0000_0000_0007_0000);
            expect_report(64'h0000_0000_0007_0000, 8'h00,
                          8'h07, 8'h00, 8'h00, 8'h00, "T21 kbd report", 400000);
            $display("PASS T21: boot keyboard interface chosen over preceding generic HID iface");
        end
        @(negedge clk);
        u_model.cfg_media_first = 1'b0;
        u_model.port2_connected = 1'b0;

        // ==================================================== T22 boot-mouse iface before boot kbd
        $display("=== T22 config: boot mouse iface before boot keyboard iface ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_mouse_first = 1'b1;
        u_model.cfg_media_first = 1'b0;
        u_model.dev_kind[1] = 2'd1;
        u_model.cfg_binterval = 8'd10;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        wait_typ1(3000000, "T22 mouse+boot kbd");
        if (!(typ === 2'd1 && ok && u_dut.slot_valid[0] &&
              u_dut.slot_ep[0] === 4'd1 &&
              u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1])) begin
            $display("FAIL T22: boot kbd hidden by preceding boot mouse iface (typ=%0d ok=%b slot0=%b ep=%0d addr=%0d cfg=%b)",
                     typ, ok, u_dut.slot_valid[0], u_dut.slot_ep[0],
                     u_model.d_addr[1], u_model.d_cfg_on[1]);
            fails = fails + 1;
        end else begin
            u_model.queue_child(64'h0000_0000_0008_0000);
            expect_report(64'h0000_0000_0008_0000, 8'h00,
                          8'h08, 8'h00, 8'h00, 8'h00, "T22 kbd report", 400000);
            $display("PASS T22: boot keyboard interface chosen over preceding boot mouse iface");
        end
        @(negedge clk);
        u_model.cfg_mouse_first = 1'b0;
        u_model.port2_connected = 1'b0;

        // ==================================================== T23 generic HID validation
        $display("=== T23a Consumer Control before real gamepad: rejected, then gamepad accepted ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_media_first = 1'b0;
        u_model.cfg_mouse_first = 1'b0;
        u_model.dev_kind[1] = 2'd3;
        u_model.dev_kind[2] = 2'd3;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.rep_mode[1] = 3'd1;   // Consumer Control
        u_model.rep_mode[2] = 3'd0;   // real Game Pad
        u_model.cfg_binterval = 8'd10;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.port1_en_hold = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
                 !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
                 !u_dut.slot_valid[1]) && n < 4000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
              !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
              typ === 2'd0 && !game_on && !kbd_on && !mouse_on)) begin
            $display("FAIL T23a Consumer: iso1=%b slot0=%b phd1=%b en1=%b typ=%0d kbd=%b mouse=%b game=%b",
                     u_dut.port_isolated[0], u_dut.slot_valid[0],
                     u_dut.port_have_dev[0], u_model.port_enable[1],
                     typ, kbd_on, mouse_on, game_on);
            fails = fails + 1;
        end else begin
            scan_hid_rep_req(1, 8'd0);
            if (!(rep_req_hits >= 1 && rep_req_bad == 0 &&
                  rep_any_hits == rep_req_hits &&
                  rep_cfg_idx >= 0 && rep_req_idx > rep_cfg_idx)) begin
                $display("FAIL T23a Consumer report request: hits=%0d any=%0d bad=%0d cfg=%0d req=%0d",
                         rep_req_hits, rep_any_hits, rep_req_bad,
                         rep_cfg_idx, rep_req_idx);
                fails = fails + 1;
            end else begin
                $display("PASS T23a: Consumer Control report descriptor rejected, no slot occupied");
                @(negedge clk);
                u_model.port2_connected = 1'b1;
                n = 0;
                while (!(u_dut.slot_valid[1] && game_on && typ === 2'd3) &&
                       n < 5000000) begin
                    @(posedge clk); n = n + 1;
                end
                if (!(u_dut.slot_valid[1] && game_on && typ === 2'd3 &&
                      !kbd_on && !mouse_on && !u_dut.slot_valid[0] &&
                      u_dut.slot_ep[1] === 4'd1 &&
                      u_model.d_addr[2] === 7'd3 && u_model.d_cfg_on[2])) begin
                    $display("FAIL T23a gamepad after Consumer: slot1=%b game=%b typ=%0d slot0=%b ep=%0d addr=%0d cfg=%b",
                             u_dut.slot_valid[1], game_on, typ,
                             u_dut.slot_valid[0], u_dut.slot_ep[1],
                             u_model.d_addr[2], u_model.d_cfg_on[2]);
                    fails = fails + 1;
                end else begin
                    scan_hid_rep_req(2, 8'd0);
                    if (!(rep_req_hits >= 1 && rep_req_bad == 0 &&
                          rep_any_hits == rep_req_hits &&
                          rep_cfg_idx >= 0 && rep_req_idx > rep_cfg_idx)) begin
                        $display("FAIL T23a gamepad report request: hits=%0d any=%0d bad=%0d cfg=%0d req=%0d",
                                 rep_req_hits, rep_any_hits, rep_req_bad,
                                 rep_cfg_idx, rep_req_idx);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T23a: later real gamepad on port2 accepted in slot 1 after report descriptor");
                        u_model.queue_ctx(2, 64'h0030_60C0_0000_800F, 4'd8);
                        n = 0;
                        while (!(game_l && game_d) && n < 400000) begin
                            @(posedge clk); n = n + 1;
                        end
                        if (!(game_l && game_d && game_a && game_b &&
                              game_sel && game_sta)) begin
                            $display("FAIL T23a gamepad report: l=%b d=%b a=%b b=%b sel=%b sta=%b",
                                     game_l, game_d, game_a, game_b,
                                     game_sel, game_sta);
                            fails = fails + 1;
                        end else begin
                            $display("PASS T23a: accepted gamepad reports normally");
                        end
                    end
                end
            end
        end

        $display("=== T23b generic HID short report descriptor rejected (no slot) ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd3;
        u_model.dev_kind[2] = 2'd1;
        u_model.dev_ls[1] = 1'b1;
        u_model.rep_mode[1] = 3'd3;   // short 2 bytes
        u_model.rep_mode[2] = 3'd0;
        u_model.cfg_binterval = 8'd10;
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.port1_en_hold = 1'b0;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        reset_and_sync;
        n = 0;
        while (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
                 !u_dut.port_have_dev[0] && !u_model.port_enable[1]) &&
               n < 4000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
              !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
              typ === 2'd0 && !game_on)) begin
            $display("FAIL T23b short: iso1=%b slot0=%b phd1=%b en1=%b typ=%0d game=%b",
                     u_dut.port_isolated[0], u_dut.slot_valid[0],
                     u_dut.port_have_dev[0], u_model.port_enable[1],
                     typ, game_on);
            fails = fails + 1;
        end else begin
            scan_hid_rep_req(1, 8'd0);
            if (!(rep_req_hits >= 1 && rep_req_bad == 0 &&
                  rep_any_hits == rep_req_hits &&
                  rep_cfg_idx >= 0 && rep_req_idx > rep_cfg_idx)) begin
                $display("FAIL T23b short report request: hits=%0d any=%0d bad=%0d",
                         rep_req_hits, rep_any_hits, rep_req_bad);
                fails = fails + 1;
            end else begin
                $display("PASS T23b: 2-byte report descriptor rejected, no slot occupied");
            end
        end

        $display("=== T23c generic HID report descriptor STALL rejected (no slot) ===");
        @(negedge clk);
        u_model.rep_mode[1] = 3'd4;   // STALL GET_DESCRIPTOR(0x22)
        reset_and_sync;
        n = 0;
        while (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
                 !u_dut.port_have_dev[0] && !u_model.port_enable[1]) &&
               n < 4000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.port_isolated[0] && !u_dut.slot_valid[0] &&
              !u_dut.port_have_dev[0] && !u_model.port_enable[1] &&
              typ === 2'd0 && !game_on)) begin
            $display("FAIL T23c STALL: iso1=%b slot0=%b phd1=%b en1=%b typ=%0d game=%b",
                     u_dut.port_isolated[0], u_dut.slot_valid[0],
                     u_dut.port_have_dev[0], u_model.port_enable[1],
                     typ, game_on);
            fails = fails + 1;
        end else begin
            scan_hid_rep_req(1, 8'd0);
            if (!(rep_req_hits >= 1 && rep_req_bad == 0 &&
                  rep_any_hits == rep_req_hits &&
                  rep_cfg_idx >= 0 && rep_req_idx > rep_cfg_idx)) begin
                $display("FAIL T23c STALL report request: hits=%0d any=%0d bad=%0d",
                         rep_req_hits, rep_any_hits, rep_req_bad);
                fails = fails + 1;
            end else begin
                $display("PASS T23c: report descriptor STALL rejected, no slot occupied");
            end
        end

        $display("=== T23d generic HID joystick usage 04 accepted ===");
        @(negedge clk);
        u_model.rep_mode[1] = 3'd2;   // canonical prefix 05 01 09 04 A1 01
        reset_and_sync;
        n = 0;
        while (!(u_dut.slot_valid[0] && game_on && typ === 2'd3) &&
               n < 4000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.slot_valid[0] && game_on && typ === 2'd3 &&
              !kbd_on && !mouse_on && u_dut.slot_ep[0] === 4'd1 &&
              u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1])) begin
            $display("FAIL T23d joystick 04: slot0=%b game=%b typ=%0d ep=%0d addr=%0d cfg=%b",
                     u_dut.slot_valid[0], game_on, typ, u_dut.slot_ep[0],
                     u_model.d_addr[1], u_model.d_cfg_on[1]);
            fails = fails + 1;
        end else begin
            scan_hid_rep_req(1, 8'd0);
            if (!(rep_req_hits >= 1 && rep_req_bad == 0 &&
                  rep_any_hits == rep_req_hits &&
                  rep_cfg_idx >= 0 && rep_req_idx > rep_cfg_idx)) begin
                $display("FAIL T23d joystick report request: hits=%0d any=%0d bad=%0d",
                         rep_req_hits, rep_any_hits, rep_req_bad);
                fails = fails + 1;
            end else begin
                $display("PASS T23d: usage 04 canonical prefix accepted as generic gamepad");
            end
        end
        @(negedge clk);
        u_model.rep_mode[0] = 3'd0;
        u_model.rep_mode[1] = 3'd0;
        u_model.rep_mode[2] = 3'd0;
        u_model.rep_mode[3] = 3'd0;
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        port1_connected = 1'b1;
        u_model.cfg_binterval = 8'd10;

        // ==================================================== T23e composite generic HID
        $display("=== T23e composite generic HID: Consumer iface0 -> GamePad iface1 ===");
        @(negedge clk);
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_media_first = 1'b0;
        u_model.cfg_mouse_first = 1'b0;
        u_model.cfg_two_generic = 1'b1;
        u_model.dev_kind[1] = 2'd3;
        u_model.dev_kind[2] = 2'd1;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.rep_mode[0] = 3'd0; u_model.rep_mode[1] = 3'd0;
        u_model.rep_mode[2] = 3'd0; u_model.rep_mode[3] = 3'd0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        n = 0;
        while (!(u_dut.slot_valid[0] && game_on && typ === 2'd3) &&
               n < 6000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.slot_valid[0] && game_on && typ === 2'd3 &&
              u_dut.slot_ep[0] === 4'd2 && u_dut.child_iface === 8'd1 &&
              u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1] &&
              u_model.ep1_polls[1] == 0)) begin
            $display("FAIL T23e composite setup: slot0=%b game=%b typ=%0d ep=%0d iface=%0d addr=%0d cfg=%b ep1polls=%0d",
                     u_dut.slot_valid[0], game_on, typ, u_dut.slot_ep[0],
                     u_dut.child_iface, u_model.d_addr[1],
                     u_model.d_cfg_on[1], u_model.ep1_polls[1]);
            fails = fails + 1;
        end else begin
            scan_hid_rep_req(1, 8'd0);
            if (!(rep_req_hits == 1 && rep_req_bad == 0 &&
                  rep_any_hits == 2 && rep_cfg_idx >= 0 &&
                  rep_req_idx > rep_cfg_idx)) begin
                $display("FAIL T23e iface0 report req: hits=%0d any=%0d bad=%0d cfg=%0d req=%0d",
                         rep_req_hits, rep_any_hits, rep_req_bad,
                         rep_cfg_idx, rep_req_idx);
                fails = fails + 1;
            end else begin
                p0 = rep_req_idx;
                scan_hid_rep_req(1, 8'd1);
                if (!(rep_req_hits == 1 && rep_req_bad == 0 &&
                      rep_any_hits == 2 && rep_req_idx > rep_cfg_idx &&
                      rep_req_idx > p0)) begin
                    $display("FAIL T23e iface1 report req: hits=%0d any=%0d bad=%0d cfg=%0d req=%0d first=%0d",
                             rep_req_hits, rep_any_hits, rep_req_bad,
                             rep_cfg_idx, rep_req_idx, p0);
                    fails = fails + 1;
                end else begin
                    $display("PASS T23e: Consumer iface0 rejected, GamePad iface1 retried with wIndex=1");
                    p0 = u_model.ep2_polls[1];
                    u_model.queue_ctx(1, 64'h0030_60C0_0000_800F, 4'd8);
                    n = 0;
                    while (!(game_l && game_d) && n < 400000) begin
                        @(posedge clk); n = n + 1;
                    end
                    if (!(game_l && game_d && game_a && game_b &&
                          game_sel && game_sta &&
                          u_model.ep2_polls[1] > p0 &&
                          u_model.ep1_polls[1] == 0)) begin
                        $display("FAIL T23e real IN EP2: l=%b d=%b a=%b b=%b sel=%b sta=%b ep2=%0d/%0d ep1=%0d",
                                 game_l, game_d, game_a, game_b,
                                 game_sel, game_sta, u_model.ep2_polls[1],
                                 p0, u_model.ep1_polls[1]);
                        fails = fails + 1;
                    end else begin
                        $display("PASS T23e: real gamepad IN report arrived on EP2 (iface1)");
                    end
                end
            end
        end
        @(negedge clk);
        u_model.cfg_two_generic = 1'b0;
        u_model.rep_mode[0] = 3'd0; u_model.rep_mode[1] = 3'd0;
        u_model.rep_mode[2] = 3'd0; u_model.rep_mode[3] = 3'd0;
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        port1_connected = 1'b1;
        u_model.cfg_binterval = 8'd10;

        // ==================================================== T24 stuck PORT_RESET escalation
        $display("=== T24a stuck port1 PORT_RESET + healthy port2 mouse ===");
        root_kbd_mode = 1'b0;
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.cfg_media_first = 1'b0;
        u_model.cfg_mouse_first = 1'b0;
        u_model.dev_kind[1] = 2'd1;   // stuck port1 (keyboard after replug)
        u_model.dev_kind[2] = 2'd2;   // healthy port2 mouse
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.rep_mode[0] = 3'd0; u_model.rep_mode[1] = 3'd0;
        u_model.rep_mode[2] = 3'd0; u_model.rep_mode[3] = 3'd0;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (!u_dut.stuck_mask[0] && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        setrst_base = setrst_ack_p1;
        badflag = 0;
        n = 0;
        while (!(u_dut.slot_valid[1] && mouse_on && typ === 2'd2 &&
                 u_dut.stuck_ok[0] &&
                 host_se0_episodes == se0_base + 1) &&
               n < 6000000) begin
            @(posedge clk); n = n + 1;
            if (!u_dut.stuck_ok[0] && u_dut.cur_port == 2'd1 &&
                (u_dut.pst == 6'd24 || u_dut.pst == 6'd27 ||
                 u_dut.pst == 6'd28 || u_dut.pst == 6'd35 ||
                 u_dut.pst == 6'd36))
                badflag = 1;
        end
        if (!(u_dut.slot_valid[1] && mouse_on && typ === 2'd2 &&
              u_dut.stuck_mask[0] && u_dut.stuck_ok[0] &&
              u_dut.port_isolated[0] && !u_dut.port_have_dev[0] &&
              !u_dut.slot_valid[0] &&
              u_model.d_addr[2] === 7'd3 && u_model.d_cfg_on[2] &&
              host_se0_episodes == se0_base + 1 &&
              setrst_ack_p1 == setrst_base && !badflag)) begin
            $display("FAIL T24a: slot1=%b mouse=%b typ=%0d stuck=%b ok=%b iso1=%b phd1=%b slot0=%b se0=%0d/%0d setrst=%0d/%0d bad=%0d",
                     u_dut.slot_valid[1], mouse_on, typ,
                     u_dut.stuck_mask[0], u_dut.stuck_ok[0],
                     u_dut.port_isolated[0], u_dut.port_have_dev[0],
                     u_dut.slot_valid[0], host_se0_episodes, se0_base + 1,
                     setrst_ack_p1, setrst_base, badflag);
            fails = fails + 1;
        end else begin
            $display("PASS T24a: one upstream SE0, stuck port1 verified isolated, healthy port2 mouse at addr3");
            r0 = mrep_cnt;
            u_model.queue_ctx(2, 64'h0000_0000_0002_0704, 4'd3);
            n = 0;
            while (mrep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
            if (mrep_cnt == r0 || mouse_btn !== 8'h04 ||
                mouse_dx !== 8'sd7 || mouse_dy !== 8'sd2) begin
                $display("FAIL T24a mouse report: btn=%02x dx=%0d dy=%0d",
                         mouse_btn, mouse_dx, mouse_dy);
                fails = fails + 1;
            end else begin
                $display("PASS T24a: healthy neighbour reports during stuck quarantine");
            end
            // no repeated reset/SE0 while stuck quarantined
            badflag = 0;
            for (n = 0; n < 50 * MS_CYCLES; n = n + 1) begin
                @(posedge clk);
                if (host_se0_episodes != se0_base + 1 ||
                    setrst_ack_p1 != setrst_base ||
                    !u_dut.stuck_mask[0] || !u_dut.port_isolated[0])
                    badflag = 1;
            end
            if (badflag) begin
                $display("FAIL T24a: repeated SE0/reset or stuck quarantine lost (se0=%0d setrst=%0d)",
                         host_se0_episodes, setrst_ack_p1);
                fails = fails + 1;
            end
            // unplug stuck port1: full POWER=1 CONNECTION=0 clears quarantine
            @(negedge clk);
            port1_connected = 1'b0;
            n = 0;
            while (!(u_dut.stuck_mask[0] == 1'b0 &&
                     !u_dut.port_isolated[0] && !u_dut.port_have_dev[0] &&
                     !u_model.change_conn[1]) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.stuck_mask[0] == 1'b0 &&
                  !u_dut.port_isolated[0] && !u_dut.port_have_dev[0] &&
                  !u_model.change_conn[1] && u_dut.slot_valid[1] &&
                  mouse_on)) begin
                $display("FAIL T24a unplug: stuck=%b iso=%b phd=%b chg=%b mouse=%b",
                         u_dut.stuck_mask[0], u_dut.port_isolated[0],
                         u_dut.port_have_dev[0], u_model.change_conn[1], mouse_on);
                fails = fails + 1;
            end else begin
                $display("PASS T24a: confirmed unplug cleared stuck quarantine, mouse kept");
            end
            // replug port1 keyboard: must recover on slot0/addr2
            @(negedge clk);
            u_model.force_reset_stuck = 1'b0;
            port1_connected = 1'b1;
            n = 0;
            while (!(u_dut.slot_valid[0] && kbd_on) && n < 5000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.slot_valid[0] && kbd_on && mouse_on &&
                  typ === 2'd1 && u_dut.slot_ep[0] === 4'd1 &&
                  u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1] &&
                  u_dut.slot_valid[1] && u_model.d_addr[2] === 7'd3 &&
                  host_se0_episodes == se0_base + 1)) begin
                $display("FAIL T24a replug: slot0=%b kbd=%b mouse=%b typ=%0d addr1=%0d addr2=%0d se0=%0d",
                         u_dut.slot_valid[0], kbd_on, mouse_on, typ,
                         u_model.d_addr[1], u_model.d_addr[2], host_se0_episodes);
                fails = fails + 1;
            end else begin
                r0 = krep_cnt;
                u_model.queue_ctx(1, 64'h0000_0000_000A_0000, 4'd8);
                n = 0;
                while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                if (krep_cnt == r0 || key1 !== 8'h0A) begin
                    $display("FAIL T24a kbd after replug: krep=%0d k1=%02x",
                             krep_cnt - r0, key1);
                    fails = fails + 1;
                end else begin
                    $display("PASS T24a: unplug/replug stuck port1 recovered (kb 0A)");
                end
            end
        end

        $display("=== T24b stuck port2 PORT_RESET + healthy port1 mouse ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd2;   // healthy port1 mouse
        u_model.dev_kind[2] = 2'd1;   // stuck port2 keyboard after replug
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.rep_mode[0] = 3'd0; u_model.rep_mode[1] = 3'd0;
        u_model.rep_mode[2] = 3'd0; u_model.rep_mode[3] = 3'd0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b1;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        escd_busy_seen = 0; escd_done_seen = 0;
        escd_grant_err = 0; escd_abort_err = 0;
        found = 0;
        n = 0;
        while (!(u_dut.pst == 6'd23 && u_dut.cur_port == 2'd1 &&
                 u_dut.port_isolated[1] &&
                 (u_dut.port_q_timer[1] >= QUARANTINE_RETRY_MS) &&
                 !u_dut.stuck_mask[1] &&
                 u_dut.pk_st == 2'd1 && u_dut.p_idx == 8'd0) &&
               n < 2500000) begin
            @(negedge clk); n = n + 1;
        end
        if (u_dut.pst == 6'd23 && u_dut.cur_port == 2'd1 &&
            u_dut.port_isolated[1] &&
            (u_dut.port_q_timer[1] >= QUARANTINE_RETRY_MS) &&
            !u_dut.stuck_mask[1] &&
            u_dut.pk_st == 2'd1 && u_dut.p_idx == 8'd0) begin
            // Position a real SOF transaction to be in flight when the fresh
            // full status parse escalates.  Only the SOF timer is positioned;
            // no SIE transaction or internal state is forced/injected.
            u_dut.sof_cnt = SOF_CYCLES - 1;
            found = 1;
        end
        n = 0;
        while (!u_dut.stuck_mask[1] && n < 2000) begin
            @(posedge clk); n = n + 1;
        end
        setrst_base = setrst_ack_p2;
        badflag = 0;
        n = 0;
        while (!(u_dut.slot_valid[0] && mouse_on && typ === 2'd2 &&
                 u_dut.stuck_ok[1] &&
                 host_se0_episodes == se0_base + 1) &&
               n < 6000000) begin
            @(posedge clk); n = n + 1;
            if (!u_dut.stuck_ok[1] && u_dut.cur_port == 2'd0 &&
                (u_dut.pst == 6'd24 || u_dut.pst == 6'd27 ||
                 u_dut.pst == 6'd28 || u_dut.pst == 6'd35 ||
                 u_dut.pst == 6'd36))
                badflag = 1;
        end
        if (!(u_dut.slot_valid[0] && mouse_on && typ === 2'd2 &&
              u_dut.stuck_mask[1] && u_dut.stuck_ok[1] &&
              u_dut.port_isolated[1] && !u_dut.port_have_dev[1] &&
              !u_dut.slot_valid[1] &&
              u_model.d_addr[1] === 7'd2 && u_model.d_cfg_on[1] &&
              host_se0_episodes == se0_base + 1 &&
              setrst_ack_p2 == setrst_base && !badflag &&
              found && escd_busy_seen && escd_done_seen &&
              !escd_grant_err && !escd_abort_err)) begin
            $display("FAIL T24b: slot0=%b mouse=%b typ=%0d stuck=%b ok=%b iso2=%b phd2=%b slot1=%b se0=%0d/%0d setrst=%0d/%0d bad=%0d esc=%0d/%0d gr=%0d ab=%0d",
                     u_dut.slot_valid[0], mouse_on, typ,
                     u_dut.stuck_mask[1], u_dut.stuck_ok[1],
                     u_dut.port_isolated[1], u_dut.port_have_dev[1],
                     u_dut.slot_valid[1], host_se0_episodes, se0_base + 1,
                     setrst_ack_p2, setrst_base, badflag, found,
                     escd_busy_seen, escd_done_seen, escd_grant_err,
                     escd_abort_err);
            fails = fails + 1;
        end else begin
            $display("PASS T24b: one upstream SE0, stuck port2 verified isolated, healthy port1 mouse at addr2");
            $display("PASS T24b: P_ESCD drained real in-flight SOF (busy=1 done=1 no new grant/abort)");
            r0 = mrep_cnt;
            u_model.queue_ctx(1, 64'h0000_0000_0003_0501, 4'd3);
            n = 0;
            while (mrep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
            if (mrep_cnt == r0 || mouse_btn !== 8'h01 ||
                mouse_dx !== 8'sd5 || mouse_dy !== 8'sd3) begin
                $display("FAIL T24b mouse report: btn=%02x dx=%0d dy=%0d",
                         mouse_btn, mouse_dx, mouse_dy);
                fails = fails + 1;
            end else begin
                $display("PASS T24b: healthy neighbour reports during stuck quarantine");
            end
            @(negedge clk);
            u_model.port2_connected = 1'b0;
            n = 0;
            while (!(u_dut.stuck_mask[1] == 1'b0 &&
                     !u_dut.port_isolated[1] && !u_dut.port_have_dev[1] &&
                     !u_model.change_conn[2]) && n < 800000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.stuck_mask[1] == 1'b0 &&
                  !u_dut.port_isolated[1] && !u_dut.port_have_dev[1] &&
                  !u_model.change_conn[2] && u_dut.slot_valid[0] &&
                  mouse_on)) begin
                $display("FAIL T24b unplug: stuck=%b iso=%b phd=%b chg=%b mouse=%b",
                         u_dut.stuck_mask[1], u_dut.port_isolated[1],
                         u_dut.port_have_dev[1], u_model.change_conn[2], mouse_on);
                fails = fails + 1;
            end else begin
                $display("PASS T24b: confirmed unplug cleared stuck port2 quarantine");
            end
            @(negedge clk);
            u_model.force_reset_stuck_p2 = 1'b0;
            u_model.port2_connected = 1'b1;
            n = 0;
            while (!(u_dut.slot_valid[1] && kbd_on) && n < 5000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.slot_valid[1] && kbd_on && mouse_on &&
                  typ === 2'd1 && u_dut.slot_ep[1] === 4'd1 &&
                  u_model.d_addr[2] === 7'd3 && u_model.d_cfg_on[2] &&
                  u_dut.slot_valid[0] && u_model.d_addr[1] === 7'd2 &&
                  host_se0_episodes == se0_base + 1)) begin
                $display("FAIL T24b replug: slot1=%b kbd=%b mouse=%b typ=%0d addr2=%0d addr1=%0d se0=%0d",
                         u_dut.slot_valid[1], kbd_on, mouse_on, typ,
                         u_model.d_addr[2], u_model.d_addr[1], host_se0_episodes);
                fails = fails + 1;
            end else begin
                r0 = krep_cnt;
                u_model.queue_ctx(2, 64'h0000_0000_000B_0000, 4'd8);
                n = 0;
                while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
                if (krep_cnt == r0 || key1 !== 8'h0B) begin
                    $display("FAIL T24b kbd after replug: krep=%0d k1=%02x",
                             krep_cnt - r0, key1);
                    fails = fails + 1;
                end else begin
                    $display("PASS T24b: unplug/replug stuck port2 recovered (kb 0B)");
                end
            end
        end

        $display("=== T24c held RESET after SE0: fail closed until unplug ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'b0001;  // port1 RESET held after SE0
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (host_se0_episodes == se0_base && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        setrst_base = setrst_ack_p1;
        badflag = 0;
        for (n = 0; n < 150 * MS_CYCLES; n = n + 1) begin
            @(posedge clk);
            if (u_dut.stuck_ok[0] || u_dut.slot_valid[1] ||
                (u_dut.cur_port == 2'd1 && (u_dut.pst == 6'd24 ||
                 u_dut.pst == 6'd35 || u_dut.pst == 6'd36)))
                badflag = 1;
        end
        if (!(u_dut.stuck_mask[0] && !u_dut.stuck_ok[0] &&
              u_dut.port_isolated[0] && !u_dut.port_have_dev[0] &&
              !u_dut.slot_valid[0] && !u_dut.slot_valid[1] && !mouse_on &&
              u_model.child_setups == 0 &&
              host_se0_episodes == se0_base + 1 &&
              setrst_ack_p1 == setrst_base && !badflag)) begin
            $display("FAIL T24c held: stuck=%b ok=%b iso=%b phd=%b slot=%b/%b child=%0d se0=%0d/%0d setrst=%0d/%0d bad=%0d",
                     u_dut.stuck_mask[0], u_dut.stuck_ok[0],
                     u_dut.port_isolated[0], u_dut.port_have_dev[0],
                     u_dut.slot_valid[0], u_dut.slot_valid[1],
                     u_model.child_setups, host_se0_episodes, se0_base + 1,
                     setrst_ack_p1, setrst_base, badflag);
            fails = fails + 1;
        end else begin
            $display("PASS T24c: held RESET after SE0 kept gate closed, no second SE0, no addr0");
        end
        // unplug while RESET is held: full POWER=1 CONNECTION=0 still clears
        @(negedge clk);
        port1_connected = 1'b0;
        n = 0;
        while (!(u_dut.stuck_mask[0] == 1'b0 &&
                 !u_dut.port_isolated[0] && !u_model.change_conn[1]) &&
               n < 800000) begin
            @(posedge clk); n = n + 1;
        end
        if (u_dut.stuck_mask[0] || u_dut.port_isolated[0] ||
            u_model.change_conn[1]) begin
            $display("FAIL T24c unplug held: stuck=%b iso=%b chg=%b",
                     u_dut.stuck_mask[0], u_dut.port_isolated[0],
                     u_model.change_conn[1]);
            fails = fails + 1;
        end else begin
            $display("PASS T24c: unplug with POWER cleared quarantine despite held RESET bit");
        end
        @(negedge clk);
        u_model.status_reset_hold = 4'd0;
        u_model.force_reset_stuck = 1'b0;
        n = 0;
        while (!(u_dut.slot_valid[1] && mouse_on) && n < 5000000) begin
            @(posedge clk); n = n + 1;
        end
        port1_connected = 1'b1;
        n = 0;
        while (!(u_dut.slot_valid[0] && kbd_on) && n < 5000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.slot_valid[1] && mouse_on && u_dut.slot_valid[0] &&
              kbd_on && host_se0_episodes == se0_base + 1)) begin
            $display("FAIL T24c recovery: slot1=%b mouse=%b slot0=%b kbd=%b se0=%0d",
                     u_dut.slot_valid[1], mouse_on, u_dut.slot_valid[0],
                     kbd_on, host_se0_episodes);
            fails = fails + 1;
        end else begin
            $display("PASS T24c: healthy port enumerated after gate opened and replug recovered");
        end

        $display("=== T25a short GET_PORT_STATUS after SE0 is not parsed/verified ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_len = 8'd2;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (host_se0_episodes == se0_base && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        @(negedge clk);
        u_model.status_short_left = 8'd3;  // three short status responses
        badflag = 0;
        found = 0;
        n = 0;
        while (u_model.status_short_left != 8'd0 && n < 1000000) begin
            @(posedge clk); n = n + 1;
            if (u_dut.pst == 6'd22 && u_dut.c_ok && u_dut.ctl_rx_off != 8'd4)
                found = 1;
            if (u_dut.stuck_ok[0] || u_dut.slot_valid[1] ||
                u_dut.cur_port == 2'd1 && u_dut.pst == 6'd24)
                badflag = 1;
        end
        // short must not set stuck_ok / open gate; full status retry must work
        n = 0;
        while (!(u_dut.slot_valid[1] && mouse_on) && n < 6000000) begin
            @(posedge clk); n = n + 1;
            if (u_dut.stuck_ok[0] && !u_dut.stuck_mask[0]) badflag = 1;
        end
        if (!(found && !badflag && u_dut.stuck_ok[0] &&
              u_dut.slot_valid[1] && mouse_on &&
              host_se0_episodes == se0_base + 1)) begin
            $display("FAIL T25a short: found=%0d bad=%0d ok=%b slot1=%b mouse=%b se0=%0d",
                     found, badflag, u_dut.stuck_ok[0],
                     u_dut.slot_valid[1], mouse_on, host_se0_episodes);
            fails = fails + 1;
        end else begin
            $display("PASS T25a: 3 short status responses retried without parse/verify, then full status opened gate");
        end

        $display("=== T25b2 short GET_PORT_STATUS in P_CHKCONNW/P_RSTSTATW retried ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd1;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_len = 8'd2;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b0;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        found = 0;
        n = 0;
        while (!(u_dut.slot_valid[0] && kbd_on) && n < 5000000) begin
            @(negedge clk);
            n = n + 1;
            if (!(found & 1) && u_dut.pst == 6'd24) begin
                u_model.status_short_left = 8'd1;
                found = found | 1;
            end
            if (!(found & 2) && u_dut.pst == 6'd29) begin
                u_model.status_short_left = 8'd1;
                found = found | 2;
            end
        end
        if (!(u_dut.slot_valid[0] && kbd_on && typ === 2'd1 &&
              u_dut.slot_ep[0] === 4'd1 && u_model.d_addr[1] === 7'd2 &&
              u_model.d_cfg_on[1] && found == 3 &&
              u_model.status_short_left == 8'd0)) begin
            $display("FAIL T25b2 short P_CHK/P_RST: slot0=%b kbd=%b typ=%0d addr=%0d cfg=%b found=%0d left=%0d",
                     u_dut.slot_valid[0], kbd_on, typ, u_model.d_addr[1],
                     u_model.d_cfg_on[1], found, u_model.status_short_left);
            fails = fails + 1;
        end else begin
            r0 = krep_cnt;
            u_model.queue_child(64'h0000_0000_000C_0000);
            n = 0;
            while (krep_cnt == r0 && n < 400000) begin @(posedge clk); n = n + 1; end
            if (krep_cnt == r0 || key1 !== 8'h0C) begin
                $display("FAIL T25b2 kbd: krep=%0d k1=%02x",
                         krep_cnt - r0, key1);
                fails = fails + 1;
            end else begin
                $display("PASS T25b2: short status in P_CHKCONNW and P_RSTSTATW retried without parse; enum ok");
            end
        end

        $display("=== T25b GET_PORT_STATUS STALL after SE0: backoff then recovery, no second SE0 ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (host_se0_episodes == se0_base && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        @(negedge clk);
        u_model.getstat_stall = 1'b1;
        n = 0;
        while (u_dut.pst != 6'd57 && n < 3000000) begin
            @(posedge clk); n = n + 1;
        end
        found = (u_dut.pst == 6'd57 && u_dut.ok);
        badflag = 0;
        for (n = 0; n < 40 * MS_CYCLES; n = n + 1) begin
            @(posedge clk);
            if (host_se0_episodes != se0_base + 1 ||
                u_dut.pst == 6'd3 || !u_dut.ok ||
                u_dut.slot_valid[1] || u_dut.stuck_ok[0])
                badflag = 1;
        end
        if (!(found && !badflag)) begin
            $display("FAIL T25b STALL hold: found=%0d bad=%0d pst=%0d ok=%b se0=%0d/%0d",
                     found, badflag, u_dut.pst, u_dut.ok,
                     host_se0_episodes, se0_base + 1);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.getstat_stall = 1'b0;
            n = 0;
            while (!(u_dut.stuck_ok[0] && u_dut.slot_valid[1] &&
                     mouse_on && host_se0_episodes == se0_base + 1) &&
                   n < 6000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.stuck_ok[0] && u_dut.slot_valid[1] &&
                  mouse_on && host_se0_episodes == se0_base + 1 &&
                  u_dut.pst == 6'd21)) begin
                $display("FAIL T25b recovery: ok=%b slot1=%b mouse=%b se0=%0d/%0d pst=%0d",
                         u_dut.stuck_ok[0], u_dut.slot_valid[1], mouse_on,
                         host_se0_episodes, se0_base + 1, u_dut.pst);
                fails = fails + 1;
            end else begin
                $display("PASS T25b: GET_PORT_STATUS STALL backed off in hub mode, then recovered after STALL cleared without second SE0");
            end
        end
        @(negedge clk);
        u_model.getstat_stall = 1'b0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;

        $display("=== T26a stuck RESET+sticky ENABLE escalates before cleanup ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'b0001;  // port1 sticky ENABLE=1
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (!(u_dut.stuck_mask[0] &&
                 host_se0_episodes == se0_base + 1) && n < 3000000) begin
            @(posedge clk); n = n + 1;
        end
        if (!(u_dut.stuck_mask[0] && host_se0_episodes == se0_base + 1)) begin
            $display("FAIL T26a escalation: stuck=%b se0=%0d/%0d pst=%0d",
                     u_dut.stuck_mask[0], host_se0_episodes, se0_base + 1,
                     u_dut.pst);
            fails = fails + 1;
        end else begin
            setrst_base = setrst_ack_p1;
            @(negedge clk);
            u_model.status_enable_hold = 4'd0;
            n = 0;
            while (!(u_dut.stuck_ok[0] && u_dut.slot_valid[1] &&
                     mouse_on) && n < 6000000) begin
                @(posedge clk); n = n + 1;
            end
            if (!(u_dut.stuck_ok[0] && u_dut.slot_valid[1] && mouse_on &&
                  host_se0_episodes == se0_base + 1 &&
                  setrst_ack_p1 == setrst_base &&
                  u_dut.port_isolated[0])) begin
                $display("FAIL T26a verify: ok=%b slot1=%b mouse=%b se0=%0d/%0d setrst=%0d/%0d iso=%b",
                         u_dut.stuck_ok[0], u_dut.slot_valid[1], mouse_on,
                         host_se0_episodes, se0_base + 1,
                         setrst_ack_p1, setrst_base, u_dut.port_isolated[0]);
                fails = fails + 1;
            end else begin
                $display("PASS T26a: sticky RESET+ENABLE escalated immediately after threshold, one SE0");
            end
        end
        @(negedge clk);
        u_model.status_enable_hold = 4'd0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.getstat_stall = 1'b0;

        $display("=== T27 root DEV8 STALL after auto-SE0: backoff same addr0 GET_DESCRIPTOR ===");
        @(negedge clk);
        set_model_cfg(8'd8, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.root_dev8_fail_left = 8'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (host_se0_episodes == se0_base && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        @(negedge clk);
        u_model.root_dev8_fail_left = 8'd5;  // exceed ENUM_ERR_LIMIT (4)
        n = 0;
        while (u_dut.pst != 6'd58 && n < 3000000) begin
            @(posedge clk); n = n + 1;
        end
        found = (u_dut.pst == 6'd58);
        if (!(found &&
              u_dut.stuck_mask[0] && !u_dut.stuck_ok[0] &&
              u_dut.port_isolated[0] &&
              host_se0_episodes == se0_base + 1 &&
              u_model.root_dev8_fail_left == 8'd1 &&
              !u_dut.slot_valid[0] && !u_dut.slot_valid[1])) begin
            $display("FAIL T27 backoff: found=%0d stuck=%b ok=%b iso=%b se0=%0d/%0d left=%0d slot=%b%b pst=%0d",
                     found, u_dut.stuck_mask[0], u_dut.stuck_ok[0],
                     u_dut.port_isolated[0], host_se0_episodes,
                     se0_base + 1, u_model.root_dev8_fail_left,
                     u_dut.slot_valid[0], u_dut.slot_valid[1], u_dut.pst);
            fails = fails + 1;
        end else begin
            @(negedge clk);
            u_model.root_dev8_fail_left = 8'd0;  // release temporary fault
            badflag = 0;
            n = 0;
            while (!(u_dut.slot_valid[1] && mouse_on && u_dut.stuck_ok[0]) &&
                   n < 6000000) begin
                @(posedge clk); n = n + 1;
                if (!u_dut.stuck_ok[0] && u_dut.cur_port == 2'd1 &&
                    (u_dut.pst == 6'd24 || u_dut.pst == 6'd27 ||
                     u_dut.pst == 6'd28 || u_dut.pst == 6'd35 ||
                     u_dut.pst == 6'd36))
                    badflag = 1;
            end
            if (!(u_dut.slot_valid[1] && mouse_on && u_dut.stuck_ok[0] &&
                  host_se0_episodes == se0_base + 1 &&
                  u_dut.stuck_mask[0] && u_dut.port_isolated[0] &&
                  u_model.d_addr[2] === 7'd3 && u_model.d_cfg_on[2] &&
                  !badflag)) begin
                $display("FAIL T27 recovery: slot1=%b mouse=%b ok=%b se0=%0d/%0d stuck=%b iso=%b bad=%0d",
                         u_dut.slot_valid[1], mouse_on, u_dut.stuck_ok[0],
                         host_se0_episodes, se0_base + 1,
                         u_dut.stuck_mask[0], u_dut.port_isolated[0], badflag);
                fails = fails + 1;
            end else begin
                $display("PASS T27: first root DEV8 STALL exceeded limit, backoff retried addr0 same request, neighbor after verify, one SE0");
            end
        end
        @(negedge clk);
        u_model.root_dev8_fail_left = 8'd0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.getstat_stall = 1'b0;

        $display("=== T27b root DEV8 successful short 7B on MPS64 hub after auto-SE0 ===");
        @(negedge clk);
        set_model_cfg(8'd64, 8'd25, 3'd0, 3'd2);
        u_model.dev_kind[1] = 2'd1;
        u_model.dev_kind[2] = 2'd2;
        u_model.dev_ls[1] = 1'b1;
        u_model.dev_ls[2] = 1'b1;
        u_model.force_reset_stuck = 1'b1;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.root_dev8_fail_left = 8'd0;
        u_model.root_dev8_short_left = 8'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.port1_en_hold = 1'b0;
        u_model.port2_en_hold = 1'b0;
        u_model.getstat_stall = 1'b0;
        u_model.hub_stall = 1'b0;
        u_model.child_mute = 1'b0;
        u_model.mute_ctx = 4'b0000;
        u_model.ctl_stall_ctx = 4'b0000;
        u_model.cfg_binterval = 8'd10;
        u_model.reset_delay_cycles = MODEL_RESET_DELAY[15:0];
        port1_connected = 1'b1;
        u_model.port2_connected = 1'b1;
        u_model.port3_connected = 1'b0;
        reset_and_sync;
        se0_base = host_se0_episodes;
        n = 0;
        while (host_se0_episodes == se0_base && n < 2000000) begin
            @(posedge clk); n = n + 1;
        end
        @(negedge clk);
        u_model.root_dev8_short_left = 8'd1;
        badflag = 0;
        n = 0;
        while (!(u_dut.slot_valid[1] && mouse_on && u_dut.stuck_ok[0]) &&
               n < 6000000) begin
            @(posedge clk); n = n + 1;
            if (!u_dut.stuck_ok[0] && u_dut.cur_port == 2'd1 &&
                (u_dut.pst == 6'd24 || u_dut.pst == 6'd27 ||
                 u_dut.pst == 6'd28 || u_dut.pst == 6'd35 ||
                 u_dut.pst == 6'd36))
                badflag = 1;
        end
        found = 0; p0 = 0; d0 = -1;
        for (i2 = 0; i2 < 64 && i2 < u_model.root_setups; i2 = i2 + 1) begin
            if (d0 < 0 &&
                u_model.root_setup_log[i2][15:0] == 16'h0680 &&
                u_model.root_setup_log[i2][31:16] == 16'h0100 &&
                u_model.root_setup_log[i2][63:48] == 16'h0008)
                p0 = p0 + 1;
            if (d0 < 0 &&
                u_model.root_setup_log[i2][15:0] == 16'h0500)
                d0 = i2;
        end
        if (!(u_dut.slot_valid[1] && mouse_on && u_dut.stuck_ok[0] &&
              u_dut.stuck_mask[0] && u_dut.port_isolated[0] &&
              host_se0_episodes == se0_base + 1 &&
              u_dut.root_mps === 8'd64 && u_model.d_addr[0] === 7'd1 &&
              u_model.root_dev8_short_left == 8'd0 &&
              p0 >= 2 && d0 >= 0 && !badflag)) begin
            $display("FAIL T27b short7: slot1=%b mouse=%b ok=%b se0=%0d/%0d mps=%0d dev8_before_sa=%0d sa_idx=%0d short_left=%0d bad=%0d",
                     u_dut.slot_valid[1], mouse_on, u_dut.stuck_ok[0],
                     host_se0_episodes, se0_base + 1, u_dut.root_mps,
                     p0, d0, u_model.root_dev8_short_left, badflag);
            fails = fails + 1;
        end else begin
            $display("PASS T27b: short 7B DEV8 rejected before SET_ADDRESS (2 DEV8 requests), MPS64 parsed, one SE0");
        end
        @(negedge clk);
        u_model.root_dev8_short_left = 8'd0;
        u_model.root_dev8_fail_left = 8'd0;
        u_model.force_reset_stuck = 1'b0;
        u_model.force_reset_stuck_p2 = 1'b0;
        u_model.status_reset_hold = 4'd0;
        u_model.status_enable_hold = 4'd0;
        u_model.status_resp_len = 8'd4;
        u_model.status_short_left = 8'd0;
        u_model.getstat_stall = 1'b0;

        // ==================================================== global checks
        if (u_model.clear_feat4_cmds != 0) begin
            $display("FAIL T10: %0d CLEAR_FEATURE(PORT_RESET=4) requests sent (undefined in USB 2.0 11.24.2)",
                     u_model.clear_feat4_cmds);
            fails = fails + 1;
        end else begin
            $display("PASS T10: no CLEAR_FEATURE selector 4 in cleanup");
        end
        if (guard_viol != 0) begin
            $display("FAIL T14: %0d non-SOF SIE starts inside SOF guard window", guard_viol);
            fails = fails + 1;
        end
        if (guard_blocks == 0) begin
            $display("FAIL T14: guard never deferred a pending transaction");
            fails = fails + 1;
        end
        $display("T14: guard_blocks=%0d max_sof_gap=%0d clocks (SOF=%0d, guard=%0d)",
                 guard_blocks, max_sof_gap, SOF_CYCLES, FRAME_GUARD_CYCLES);
        if (max_sof_gap > SOF_CYCLES + 4000) begin
            $display("FAIL T14: max inter-SOF gap %0d exceeds limit %0d",
                     max_sof_gap, SOF_CYCLES + 4000);
            fails = fails + 1;
        end else if (max_sof_gap > 0)
            $display("PASS T14: max inter-SOF gap %0d <= %0d",
                     max_sof_gap, SOF_CYCLES + 4000);

        if (u_model.bad_pkts != 0) begin
            $display("FAIL: model bad_pkts=%0d at end", u_model.bad_pkts);
            fails = fails + 1;
        end
        $display("host TX bursts: host_tx_en=%b pst=%0d stage=%0d dbg=%0d",
                 host_tx_en, u_dut.pst, dbg_stage, dbg);
        if (fails == 0) $display("TEST PASS");
        else            $display("TEST FAIL: %0d errors", fails);
        $finish;
    end

    initial begin
        #2000000000;
        $display("TEST FAIL: timeout at %0t (typ=%0d ok=%b conerr=%b pst=%0d stage=%0d)",
                 $time, typ, ok, conerr, u_dut.pst, dbg_stage);
        $finish;
    end



endmodule

`default_nettype wire


