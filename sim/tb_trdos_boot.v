`timescale 1ns/1ps

// Full-top TR-DOS command entry diagnostic, with the same clock, reset and
// behavioural DDR as tb_nmi_trdos. No keyboard/NMI events or DUT force.
module tb_trdos_boot;
    reg clk_27 = 1'b0;
    always #50 clk_27 = ~clk_27;
    reg rst_n = 1'b0;
    initial #4000 rst_n = 1'b1;

    zx_top #(.ROMFILE("zx48.hex"), .COMPACT48(1'b0), .MULTI(1'b1),
             .TRDOS(1'b1), .TRD_EN(1'b0), .DIVMMC_EN(1'b0), .DBG_STAT(1'b0),
             .AUTO_NMI(1'b0)) dut (
        .clk_27(clk_27), .rst_n(rst_n), .kbd_col_n(5'b11111),
        .ulpi_clk(1'b0), .ulpi_dir(1'b0), .ulpi_nxt(1'b1),
        .audio_l(16'd0), .audio_r(16'd0), .sd_miso(1'b1), .btn_nmi(1'b1)
    );

    integer i;
    task patch_rom(input [15:0] a, input [7:0] d);
        dut.g_models.memory.g_basic48.basic48.mem[a] = d;
    endtask

    initial begin
        #1;  // After $readmemh. Patch only the caller, not the TR-DOS ROM.
        if ($test$plusargs("BASIC_INIT")) begin
            // Bypass only the cold RAM sizing loop: synthesize its HL=$FFFF
            // result, then execute real BASIC system-variable/stack init.
            patch_rom(16'h11DA, 8'h21);  // LD HL,$FFFF
            patch_rom(16'h11DB, 8'hFF);
            patch_rom(16'h11DC, 8'hFF);
            patch_rom(16'h11DD, 8'hC3);  // JP $11F0
            patch_rom(16'h11DE, 8'hF0);
            patch_rom(16'h11DF, 8'h11);
            // Replace the one-time startup CLS (expensive in a full-top
            // simulation), not the editor loop. TR-DOS does its own CLS.
            patch_rom(16'h1292, 8'hCD);  // CALL $3D00
            patch_rom(16'h1293, 8'h00);
            patch_rom(16'h1294, 8'h3D);
        end else begin
            // Minimal reset caller, no BASIC stack/ERR_SP or other sysvars.
            patch_rom(0, 8'hF3);  // DI
            patch_rom(1, 8'h31);  // LD SP,$FF00
            patch_rom(2, 8'h00);
            patch_rom(3, 8'hFF);
            patch_rom(4, 8'hCD);  // CALL $3D00
            patch_rom(5, 8'h00);
            patch_rom(6, 8'h3D);
            patch_rom(7, 8'h18);  // JR $
            patch_rom(8, 8'hFE);
        end

        // Deterministic cold BSRAM, not a reconstruction of BASIC system vars.
        for (i = 0; i < 8192; i = i + 1) begin
            dut.g_models.memory.screens[0].mem[i] = 8'h00;
            dut.g_models.memory.screens[1].mem[i] = 8'h00;
        end
    end

    localparam LIMIT = 20000, POST = 10;
    reg [15:0] addr [0:LIMIT+POST];
    reg [7:0] data [0:LIMIT+POST];
    reg eff [0:LIMIT+POST];
    reg [65535:0] outside_seen = 0;
    integer n = 0, inside_n = 0, outside_n = 0, unique_n = 0;
    integer first_out = -1, drop_n = -1, stop_n = LIMIT;
    integer drops = 0, last_drop = -1, reentry = -1;
    integer first_banner_char = -1;
    reg follow, all_m1;
    reg [15:0] drop_addr;
    reg [15:0] pre_addr;
    reg [7:0] pre_data;
    integer pre_n = 0;
    time drop_time;
    reg started = 0, accepted_entry = 0, prev_eff = 0, done = 0;
    initial begin
        follow = $test$plusargs("FOLLOW");   // diagnostic beyond the first excursion
        all_m1 = $test$plusargs("M1_ALL");
    end

    // Sample the qualified byte in its own domain. The fall can precede
    // opcode_accept by several video clocks, so record the falling bus
    // address independently as well as the first accepted M1 outside ROM.
    always @(posedge dut.video_clk) begin
        if (rst_n && !done) begin
            if (dut.trdos_eff === 1'b1)
                started = 1;
            if (started && prev_eff && dut.trdos_eff === 1'b0) begin
                drops = drops + 1;
                last_drop = n;
                if (drop_n < 0) begin
                    drop_n = n;
                    drop_addr = dut.addr;
                    drop_time = $time;
                    if (!follow) stop_n = n + 1 + POST;
                end
            end
            prev_eff = dut.trdos_eff;
            if (!started && dut.opcode_accept) begin
                pre_addr = dut.addr;
                pre_data = dut.di;
                pre_n = pre_n + 1;
            end
            // Read of the first character in the BETA banner, not an M1.
            if (started && dut.trdos_eff && dut.addr == 16'h03A3 &&
                dut.u_cpu.rise && dut.u_cpu.wait_q && dut.tstate2 &&
                !dut.nMREQ && dut.m1_n && !dut.nRD && dut.di == 8'h42)
                if (first_banner_char < 0) first_banner_char = n;
            if (started && dut.opcode_accept) begin
                if (n == 0)
                    accepted_entry = (dut.addr === 16'h3D00 &&
                                      dut.di === 8'h00 && dut.trdos_eff === 1'b1);
                addr[n] = dut.addr;
                data[n] = dut.di;
                eff[n] = dut.trdos_eff;
                if (all_m1) $display("trace [%0d] %04h %02h %b", n, dut.addr, dut.di, dut.trdos_eff);
                if (drop_n >= 0 && n > drop_n && dut.trdos_eff && reentry < 0)
                    reentry = n;
                if (dut.addr[15:14] == 2'b00 && dut.trdos_eff === 1'b1)
                    inside_n = inside_n + 1;
                if (dut.addr >= 16'h4000) begin
                    if (first_out < 0) first_out = n;
                    outside_n = outside_n + 1;
                    if (!outside_seen[dut.addr]) begin
                        outside_seen[dut.addr] = 1;
                        unique_n = unique_n + 1;
                    end
                end
                n = n + 1;
                if (n >= stop_n) done <= 1;
            end
        end
    end

    task dump(input integer lo, input integer hi);
        integer j;
        begin
            for (j = lo; j < hi && j < n; j = j + 1)
                $display("  [%0d] M1=%04h data=%02h trdos=%b", j, addr[j], data[j], eff[j]);
        end
    endtask

    integer a, p, k, period;
    reg matches;
    task report;
        integer center, shown;
        begin
            $display("before entry: M1s=%0d last=$%04h byte=%02h", pre_n, pre_addr, pre_data);
            $display("TRDOS-BOOT: total=%0d in_window=%0d outside_ROM=%0d outside_unique=%0d low_ROM_while_off=%0d",
                     n, inside_n, outside_n, unique_n, n - inside_n - outside_n);
            dump(0, 10);
            if (first_out >= 0)
                $display("first outside M1 [%0d] $%04h byte=%02h",
                         first_out, addr[first_out], data[first_out]);
            if (drop_n >= 0)
                $display("trdos_eff fell: bus=$%04h next_M1_index=%0d time_ns=%0d",
                         drop_addr, drop_n, drop_time);
            else
                $display("trdos_eff: no fall observed");
            $display("window: drops=%0d last_drop_index=%0d end_eff=%b", drops, last_drop, dut.trdos_eff);
            if (last_drop > drop_n && last_drop < n) dump(last_drop, last_drop + 1);
            if (reentry >= 0)
                $display("first reentry [%0d] $%04h byte=%02h", reentry, addr[reentry], data[reentry]);
            $display("banner $03A3: first B read at M1 count=%0d (-1=not seen)",
                     first_banner_char);
            if (first_out >= 0 || drop_n >= 0) begin
                center = first_out >= 0 ? first_out : drop_n;
                dump(center > 25 ? center - 25 : 0, center + 1 + POST);
                $write("outside addresses:");
                shown = 0;
                for (a = 16384; a < 65536; a = a + 1)
                    if (outside_seen[a] && shown < 32) begin
                        $write(" %04h", a[15:0]);
                        shown = shown + 1;
                    end
                if (unique_n > shown) $write(" ... (%0d more; see +M1_ALL)", unique_n - shown);
                $display("");
            end
            if (follow || (first_out < 0 && drop_n < 0)) begin
                $display("tail:");
                dump(n > 25 ? n - 25 : 0, n);
                // Identify a repeat, not its semantics: ROM analysis tells
                // whether this is waiting for input, a delay, a copy, etc.
                period = 0;
                for (p = 1; p <= 256 && 4*p <= n && period == 0; p = p + 1) begin
                    matches = 1;
                    for (k = n - 3*p; k < n && matches; k = k + 1)
                        if ({addr[k], data[k]} !== {addr[k-p], data[k-p]})
                            matches = 0;
                    if (matches) period = p;
                end
                if (period != 0) begin
                    $display("Tail repeats: period=%0d M1s (>=4 repetitions)", period);
                    dump(n - period, n - period + (period > 16 ? 16 : period));
                end else
                    $display("ROM tail: no exact repeat of up to 256 M1s");
            end
        end
    endtask

    initial begin
        wait (done);
        report;
        if (!accepted_entry)
            $fatal(1, "TRDOS-BOOT FAIL: no valid $3D00 entry");
        // The ROM intentionally runs its copied probe with the window off.
        // Require the identified drop and the return via the $3Dxx entry page.
        if (drop_n != first_out || drop_n < 0 || drop_addr !== 16'h5C92 ||
            addr[drop_n] !== 16'h5C92 || data[drop_n] !== 8'hAF || eff[drop_n] !== 1'b0 ||
            reentry < 0 || addr[reentry] !== 16'h3D2F || eff[reentry] !== 1'b1)
            $fatal(1, "TRDOS-BOOT FAIL: expected $5C92 probe and reentry at $3D2F");
        $display("TRDOS-BOOT PASS: observed $5C92 RAM probe and $3D2F reentry");
        $finish;
    end

    initial begin
        if ($test$plusargs("BASIC_INIT") && $test$plusargs("FOLLOW"))
            #900000000;
        else
            #300000000;
        report;
        $fatal(1, "TRDOS-BOOT FAIL: watchdog before entry or trace completion");
    end
endmodule
