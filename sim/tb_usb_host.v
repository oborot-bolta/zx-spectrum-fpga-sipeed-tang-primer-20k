`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_usb_host.v -- enumeration + keyboard report test for usb_host.
//
//   ulpi_phy (LS=1, the worst case: PHY must insert the FS preamble)
//      |
//   usb_host -> hid_mask
//
// Checks: 4 control transfers complete, the host reaches RUN, then a pushed
// boot report shows up as a ZX key bit ('A' -> r1c0, Enter -> r6c0).
//============================================================================

module tb_usb_host;

    localparam integer LS_SEL = 1;

    reg clk = 1'b0;
    always #8.333 clk = ~clk;              // 60 MHz

    reg rst_n = 1'b0;

    wire [7:0] bus;
    wire       phy_dir, phy_nxt, phy_stp;

    wire [39:0] hid_mask;
    wire        hid_mask_v;
    reg  [1:0]  ack_s;
    wire        hid_mask_ack = ack_s[1];

    wire [3:0]  dbg;
    wire        ok;

    // no 20 ms PHY reset counter in the bench: same reset for both sides
    wire phy_rst_n = rst_n;

    // ------------------------------------------------------------ DUTs
    usb_host #(.INIT_SETTLE_CYCLES(24'd30000)) u_host (   // 0.5 ms in bench
        .ulpi_clk     (clk),
        .phy_rst_n    (phy_rst_n),
        .ulpi_data    (bus),
        .ulpi_dir     (phy_dir),
        .ulpi_nxt     (phy_nxt),
        .ulpi_stp     (phy_stp),
        .hid_mask     (hid_mask),
        .hid_mask_v   (hid_mask_v),
        .hid_mask_ack (hid_mask_ack),
        .dbg          (dbg),
        .ok           (ok)
    );

    reg        rep_push = 1'b0;
    reg [63:0] rep_in   = 64'd0;
    wire [3:0] ev;

    ulpi_phy #(.LS(LS_SEL[0])) u_phy (
        .clk      (clk),
        .rst_n    (phy_rst_n),
        .data     (bus),
        .dir      (phy_dir),
        .nxt      (phy_nxt),
        .stp      (phy_stp),
        .rep_push (rep_push),
        .rep_in   (rep_in),
        .events   (ev)
    );

    always @(posedge clk) ack_s <= {ack_s[0], hid_mask_v};

    // ------------------------------------------------------------ monitor
    reg [3:0] dbg_q = 4'd0;
    integer   setups = 0;
    reg       ev2_q  = 1'b0;
    reg       ok_q   = 1'b0;
    integer   t_ok   = 0;

    always @(posedge clk) begin
        if (dbg != dbg_q) begin
            $display("[%0t] dbg %0d", $time, dbg);
            dbg_q <= dbg;
        end
        if (ev[2] != ev2_q) begin
            setups = setups + 1;
            $display("[%0t] setup seen (%0d)", $time, setups);
            ev2_q <= ev[2];
        end
        if (ok && !ok_q) begin
            ok_q <= 1'b1;
            t_ok  = $time;
            $display("[%0t] RUN: enumeration done", $time);
        end
    end

    always @(posedge clk) begin
        if (u_host.sie_done)
            $display("[%0t] sie done res=%0d len=%0d pid=%02x", $time,
                     u_host.sie_result, u_host.sie_rx_len, u_host.sie_rx_pid);
        if (u_host.rep_d1)
            $display("[%0t] report %016x -> mask %010x", $time, u_host.rep_q, u_host.kb_mask);
        if (u_host.rxcmd_valid)
            $display("[%0t] rxcmd %02x", $time, u_host.rxcmd);
        if (ev[0] && !ev0_q) $display("[%0t] PHY: CRC error", $time);
        ev0_q <= ev[0];
    end

    reg ev0_q = 1'b0;
    reg ra_q   = 1'b0;
    always @(posedge clk) begin
        if (u_phy.rep_avail !== ra_q) begin
            $display("[%0t] model rep_avail=%b rep=%016x tog=%b await=%b",
                     $time, u_phy.rep_avail, u_phy.rep, u_phy.ep_tog, u_phy.await_ack);
            ra_q <= u_phy.rep_avail;
        end
    end

    // ------------------------------------------------------------ stimulus
    integer fails = 0;
    integer i;

    task push_report;
        input [63:0] r;
        begin
            @(negedge clk);
            rep_in   = r;
            rep_push = 1'b1;
            @(negedge clk);
            rep_push = 1'b0;
        end
    endtask

    task check_key;
        input [39:0] want;
        input [127:0] name;
        integer n;
        begin
            n = 0;
            while (n < 900000 && hid_mask != want) begin
                @(posedge clk);
                n = n + 1;
            end
            if (hid_mask == want) begin
                $display("PASS %0s mask=%010x", name, hid_mask);
            end else begin
                $display("FAIL %0s mask=%010x want=%010x", name, hid_mask, want);
                fails = fails + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_usb_host.vcd");
        $dumpvars(0, tb_usb_host);

        rst_n = 1'b0;
        rep_push = 1'b0;
        repeat (10) @(posedge clk);
        rst_n = 1'b1;

        // wait for enumeration to reach RUN (bus reset alone takes 20 ms)
        i = 0;
        while (!ok && i < 12000000) begin
            @(posedge clk);
            i = i + 1;
        end

        if (!ok) begin
            $display("FAIL timeout: dbg=%0d", dbg);
            $finish;
        end

        $display("control transfers seen: %0d", setups);
        if (setups < 4) begin
            $display("FAIL expected 4 SETUP packets, got %0d", setups);
            fails = fails + 1;
        end

        // The register window must be real: the PHY has to give back what we
        // wrote, and no read may have fallen back on the timeout path.
        $display("readback FC=%02x LS=%02x err=%0d",
                 u_host.reg_fc_rb, u_host.reg_otg_rb, u_host.reg_err_cnt);
        if (u_host.reg_fc_rb !== 8'h45 ||
            u_host.reg_otg_rb !== 8'h06) begin
            $display("FAIL readback FC=%02x (want 45) OTG=%02x (want 06)",
                     u_host.reg_fc_rb, u_host.reg_otg_rb);
            fails = fails + 1;
        end

        // idle: nothing pressed
        push_report(64'd0);
        #200000;
        check_key(40'd0, "idle");

        // 'A' = HID 0x04 -> row 1 col 0 -> bit 5
        push_report({8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'h04, 8'd0, 8'd0});
        #200000;
        check_key(40'd1 << 5, "key A");

        // Ctrl + Enter -> SYMBOL SHIFT (bit 36) + ENTER (bit 30)
        push_report({8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'h28, 8'd0, 8'd01});
        #200000;
        check_key((40'd1 << 36) | (40'd1 << 30), "ctrl+enter");

        push_report(64'd0);
        #200000;
        check_key(40'd0, "release");

        if (fails == 0) $display("TEST PASS");
        else            $display("TEST FAIL (%0d)", fails);

        $finish;
    end

endmodule

`default_nettype wire

