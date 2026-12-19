`timescale 1ns/1ps
// Port decode in rtl/zx_top.v, driven from the CPU pins of the bus.
//
// tb_gs_load / tb_gs_hw_owner force the loader's own inputs, so they never
// exercise the address decode ($B7/$BF), the read mux `cpu_din`, or the
// `!trdos_eff` gate -- the exact wiring .gsload depends on.  Here the Z80
// free-runs while its pins (addr, cpu_dout, nMREQ, m1_n, nIORQ, nRD, nWR) are
// forced like a real IN/OUT drives them, so rtl/zx_top.v itself builds
// `io_rd`/`io_wr` and this bench sees whatever the design decodes:
//
//   * power-up status $A0 read from $B7 through `cpu_din`; $BB = $7E; $B3
//     takes the gs_host_data branch of the mux;
//   * with the loader armed and holding one uncommitted byte, forcing
//     `trdos_eff` must make the loader invisible: no status, no arm from $BF,
//     no byte from $B7 (count stays 1, so a leaked $51 or a leaked byte shows);
//   * neither the write nor the read decode may depend on the address high
//     byte (.gsload drives B from the byte counter: $00B7..$FFB7 are the same
//     port);
//   * a Z80 memory write to $30B7 (the .gsload buffer; nMREQ low, nIORQ high)
//     must not reach the loader;
//   * 32768 bytes of a non-repeating pattern (i[7:0] ^ i[15:8], period 64 KiB
//     so a swapped 256-byte block is visible) with $AC commit, then all 2048
//     DDR lines are compared byte by byte;
//   * after $AC `armed` is clear (a warm reset drops count to 0 and only
//     `armed` then protects byte 0), and while full a stray $B7 write is
//     masked;
//   * a warm reset keeps bios_ok and the DDR image, clears count ($A8) and a
//     stray write is still ignored -- the image is re-checked in full;
//   * $51 re-arms and one byte lands at offset 0.
//
// Mutations of rtl/zx_top.v caught here: dropping !trdos_eff from cmd_sel, from
// data_sel, both at once, from gs_pre_sel; dropping $B3 from gs_host_sel;
// gs_pre_data set to $FF; removing ~nIORQ from `io_wr`; a gs_pre_sel that
// depends on addr[15]; a swapped 256-byte block (`svc_line` bits 4/5).
// Regenerate with `python out_review/suite/mk_mut_ports2.py`, run with
// `out_review/suite/run_ports_mutants.ps1`.
//
// Boundaries (deliberate):
//   * the pins stay forced between transactions: the bench stands in for a CPU
//     that only executes this driver loop.  Nothing in the mux can react while
//     `io_rd` is low (every branch in rtl/zx_top.v:395-409 is gated by io_rd or
//     nMREQ; ay_rd at rtl/zx_top.v:1911 starts with io_rd), and nMREQ is held
//     high, so the DivMMC map/boot-hook path (`div_map_v`) stays inactive;
//   * `gs_host_data` is forced to prove which mux branch feeds $B3.  The
//     gs_cpu host-port register itself is covered by sim/tb_gs_cpu.v, which
//     drives `.host_dout` directly;
//   * `trdos_eff` is forced: this bench checks the loader's response to the
//     gate, while entering/leaving the TR-DOS window is covered by
//     tb_gs_bios_f12 and tb_trd_system;
//   * the DDR image is read from the model array (`u_ddr3.mem`); the read path
//     through gs_service is covered by tb_gs_service / tb_gs_hw_owner.
`default_nettype none

module tb_gs_ports_top;
    reg clk = 0, rst_n = 0;
    always #50 clk = ~clk;
    initial #4000 rst_n = 1;

    zx_top #(.ROMFILE("zx48.hex"), .COMPACT48(0), .MULTI(1), .TRDOS(1),
        .TRD_EN(1), .TRD_PRELOAD(0), .DIVMMC_EN(1), .DBG_STAT(0), .AUTO_NMI(0)) dut(
        .clk_27(clk), .rst_n(rst_n), .kbd_col_n(5'b11111), .ulpi_clk(1'b0),
        .ulpi_dir(1'b0), .ulpi_nxt(1'b0), .audio_l(16'd0), .audio_r(16'd0),
        .sd_miso(1'b1), .btn_nmi(1'b1));
    defparam dut.u_ddr3.GS_EN = 1;
    defparam dut.u_ddr3.STALL = 1;

    localparam FIRST = 416*512;          // GS page 0
    integer i, k, j;
    reg [7:0] st_r;
    reg [7:0] bus_hi = 8'h3c;            // address high byte (B in `OUT (C),A`)
    reg rd_host_sel, rd_pre_sel;         // decoded selects, sampled in the cycle
    reg rd_host_rd;                      // gs_cpu.host_rd as wired in zx_top
    reg clk_back;                        // video_clk restarted after a reset

    // Period 65536, so no 256-byte block of the stream equals another one.
    function [7:0] pat(input [15:0] n);
        pat = n[7:0] ^ n[15:8];
    endfunction

    // One OUT cycle driven at the CPU pins: nIORQ and nWR low, nMREQ and m1_n
    // high.  rtl/zx_top.v forms `io_wr` from exactly those four signals, so a
    // changed strobe condition must fail here instead of being bypassed.
    task bus_wr(input [7:0] port, input [7:0] value);
        begin
            force dut.cpu_dout = value;
            force dut.addr     = {bus_hi, port};
            force dut.nMREQ    = 1'b1;
            force dut.m1_n     = 1'b1;
            force dut.nRD      = 1'b1;
            force dut.nIORQ    = 1'b0;
            force dut.nWR      = 1'b0;
            @(negedge dut.video_clk);
            force dut.nWR      = 1'b1;
            repeat (3) @(negedge dut.video_clk);   // dat_d/cmd_d fall
        end
    endtask

    // The same pins for an IN cycle, sampled exactly like a real `in a,(n)`
    // instruction samples the data bus.
    task bus_rd(input [7:0] port, output [7:0] value);
        begin
            force dut.addr  = {bus_hi, port};
            force dut.nMREQ = 1'b1;
            force dut.m1_n  = 1'b1;
            force dut.nWR   = 1'b1;
            force dut.nIORQ = 1'b0;
            force dut.nRD   = 1'b0;
            // Two clocks, then the value a stable source drives.  This is one
            // clock later than the Z80 samples `in a,(n)`, so a register that
            // changes exactly on the edge is read one cycle earlier than the
            // CPU would see it -- fine for status polling and settled reads,
            // and the handshake edge cases are covered by tb_gs_cpu/tb_gs_ports.
            // The decoded selects are sampled here, inside the cycle, so no
            // later check depends on the address staying clamped.
            @(negedge dut.video_clk);
            @(negedge dut.video_clk);
            #2;
            value       = dut.cpu_din;
            rd_host_sel = dut.gs_host_sel;
            rd_pre_sel  = dut.gs_pre_sel;
            rd_host_rd  = dut.g_gs.sound.host_rd;
            force dut.nRD   = 1'b1;
            @(negedge dut.video_clk);
        end
    endtask

    // A Z80 memory write (`ld ($30B7),a`): nMREQ low, nIORQ high.  The low
    // address byte is $B7, so it must not look like an OUT to the loader.
    task mem_wr(input [15:0] a, input [7:0] value);
        begin
            force dut.cpu_dout = value;
            force dut.addr     = a;
            force dut.nMREQ    = 1'b0;
            force dut.m1_n     = 1'b1;
            force dut.nRD      = 1'b1;
            force dut.nIORQ    = 1'b1;
            force dut.nWR      = 1'b0;
            @(negedge dut.video_clk);
            force dut.nWR   = 1'b1;
            force dut.nMREQ = 1'b1;
            repeat (3) @(negedge dut.video_clk);
        end
    endtask

    // A Z80 interrupt-acknowledge cycle: nIORQ and nWR low but m1_n low too.
    // It is not an OUT, so the loader must ignore it.
    task intack(input [7:0] port, input [7:0] value);
        begin
            force dut.cpu_dout = value;
            force dut.addr     = {bus_hi, port};
            force dut.nMREQ    = 1'b1;
            force dut.m1_n     = 1'b0;
            force dut.nRD      = 1'b0;
            force dut.nIORQ    = 1'b0;
            force dut.nWR      = 1'b0;
            @(negedge dut.video_clk);
            force dut.nWR   = 1'b1;
            force dut.nRD   = 1'b1;
            force dut.m1_n  = 1'b1;
            repeat (3) @(negedge dut.video_clk);
        end
    endtask

    // Status bit 0 is `busy` (a byte is waiting for the bridge).
    task status(output [7:0] value);
        begin
            bus_rd(8'hb7, value);
            if (^value === 1'bx) $fatal(1,"$B7 status read is X");
        end
    endtask

    // Poll `busy` down.  An X on the status must not end the wait silently: it
    // would let the stream run ahead of the bridge.  The guard is measured in
    // simulated time, not in polls, so it does not depend on how many clocks a
    // single read takes: 500 ms against a measured cold-boot stall of ~6 ms
    // (the first bytes queue behind the DivMMC boot).  A real wedge reports
    // here and the global timeout stays as the last resort.
    task wait_idle;
        reg [63:0] t0;
        begin
            t0 = $time;
            status(st_r);
            while (st_r[0] !== 1'b0) begin
                if ($time - t0 > 64'd500000000000)      // 500 ms, $time in ps
                    $fatal(1,"busy never cleared for 500 ms: %h",st_r);
                status(st_r);
            end
        end
    endtask

    task byte_in(input [7:0] value);
        begin
            wait_idle;
            bus_wr(8'hb7, value);
        end
    endtask

    initial begin
        wait (dut.cpu_rst_n === 1'b1);
        repeat (4) @(negedge dut.video_clk);

        // 1. Power-up: no BIOS, GS CPU in reset, status $A0 read from $B7.
        status(st_r);
        if (st_r !== 8'ha0) $fatal(1,"power-up $B7 = %h",st_r);
        // $BB is the gs_cpu status word; both flags clear -> $7E.  A $B3 read
        // must reach the GS data path of the cpu_din mux: force the gs_cpu host
        // output and expect it back, otherwise a `$B3 -> constant` branch would
        // pass (the real `data_rd` is X here because gs_cpu is held in reset,
        // and in the bitstream it powers up as 0).
        bus_rd(8'hbb, st_r);
        if (st_r !== 8'h7e) $fatal(1,"power-up $BB = %h",st_r);
        force dut.gs_host_data = 8'h5a;
        bus_rd(8'hb3, st_r);
        if (st_r !== 8'h5a)
            $fatal(1,"$B3 read %h, cpu_din does not select gs_host_data",st_r);
        release dut.gs_host_data;
        if (rd_host_sel !== 1'b1) $fatal(1,"$B3 is not decoded as a GS port");
        // The forced value only proves the mux branch; the strobe into gs_cpu
        // must be wired too, otherwise the host port never latches on the board.
        if (rd_host_rd !== 1'b1)
            $fatal(1,"$B3 read does not assert gs_cpu.host_rd");
        if (dut.g_gs.sound.data_pending !== 1'b0)
            $fatal(1,"$B3 read changed data_pending");
        // A host command while the GS CPU is in reset must be ignored.
        bus_wr(8'hbb, 8'h53);
        bus_rd(8'hbb, st_r);
        if (st_r !== 8'h7e) $fatal(1,"$BB write in reset accepted: %h",st_r);

        // 2. The loader must be invisible while a TR-DOS overlay is active:
        //    $B7/$BF belong to the FDC then, both for reads and for writes.
        //    Arm it and leave one uncommitted byte, so a leaked $51 (count
        //    would drop to 0) or a leaked byte (count would reach 2) is
        //    visible; a loader that was merely unarmed would hide both.
        bus_wr(8'hbf, 8'h51);
        if (dut.g_gs.ld_status !== 8'ha0) $fatal(1,"arm: status %h",dut.g_gs.ld_status);
        byte_in(pat(0));
        wait_idle;
        if (dut.g_gs.loader.count !== 16'd1) $fatal(1,"arm+byte: count %0d",dut.g_gs.loader.count);
        force dut.trdos_eff = 1'b1;
        repeat (2) @(negedge dut.video_clk);
        bus_rd(8'hb7, st_r);               // addr stays on $B7 here
        if (rd_pre_sel !== 1'b0) $fatal(1,"gs_pre_sel not gated");
        if (st_r === 8'ha0) $fatal(1,"$B7 read the loader status under trdos_eff");
        if (^st_r === 1'bx) $fatal(1,"$B7 read is X under trdos_eff");
        bus_wr(8'hbf, 8'h51);              // must not re-arm
        bus_wr(8'hb7, 8'h5a);              // must not become byte 1
        repeat (2) @(negedge dut.video_clk);
        if (dut.g_gs.loader.count !== 16'd1)
            $fatal(1,"trdos gate: count %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha0)
            $fatal(1,"trdos gate: status %h",dut.g_gs.ld_status);
        force dut.trdos_eff = 1'b0;
        repeat (2) @(negedge dut.video_clk);
        // 3. Neither strobe may be formed without m1_n: an interrupt-acknowledge
        //    cycle also pulls nIORQ and nWR/nRD low, and must not move the
        //    loader.  `count=1` still, so a leaked $51 shows as 0.
        intack(8'hbf, 8'h51);
        intack(8'hb7, 8'h5a);
        repeat (2) @(negedge dut.video_clk);
        if (dut.g_gs.loader.count !== 16'd1)
            $fatal(1,"intack reached the loader: count %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha0)
            $fatal(1,"intack changed the status: %h",dut.g_gs.ld_status);
        bus_wr(8'hbf, 8'h51);
        if (dut.g_gs.loader.count !== 16'd0) $fatal(1,"restart: count %0d",dut.g_gs.loader.count);

        // 4. A memory write to the .gsload buffer address must not reach the
        //    loader (io_wr needs nIORQ low, not just nWR and addr[7:0]).
        mem_wr(16'h30b7, 8'h5a);
        if (dut.g_gs.loader.count !== 16'd0)
            $fatal(1,"memory write counted: %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha0)
            $fatal(1,"memory write changed the status: %h",dut.g_gs.ld_status);

        // 5. Neither decode may depend on the address high byte: .gsload drives
        //    B from the byte counter, so $9CB7/$9CBF are the same ports as
        //    $3CB7/$3CBF.  The loader is left holding one byte first, so the
        //    $51 sent at $9C has to clear `count` to be visible.
        bus_wr(8'hbf, 8'h51);
        byte_in(8'h11);
        wait_idle;
        if (dut.g_gs.loader.count !== 16'd1)
            $fatal(1,"$3C byte: count %0d",dut.g_gs.loader.count);
        bus_hi = 8'h9c;
        status(st_r);
        if (st_r !== 8'ha0) $fatal(1,"$9CB7 status = %h",st_r);
        bus_wr(8'hbf, 8'h51);
        if (dut.g_gs.loader.count !== 16'd0)
            $fatal(1,"$9CBF arm did not clear count: %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha0) $fatal(1,"$9CBF arm: %h",dut.g_gs.ld_status);
        byte_in(8'h77);
        wait_idle;
        if (dut.g_gs.loader.count !== 16'd1)
            $fatal(1,"$9CB7 byte: count %0d",dut.g_gs.loader.count);
        bus_hi = 8'h3c;
        bus_wr(8'hbf, 8'h51);
        if (dut.g_gs.loader.count !== 16'd0) $fatal(1,"restart 2: count %0d",dut.g_gs.loader.count);

        // 6. Real protocol through the decoded ports: $51, 32768 bytes, $AC.
        for (i = 0; i < 32768; i = i + 1) byte_in(pat(i[15:0]));
        wait_idle;
        status(st_r);
        if (st_r !== 8'ha2) $fatal(1,"before commit $B7 = %h",st_r);
        // `full` alone must protect the last byte before the commit: a 32769th
        // byte is dropped, not counted.
        bus_wr(8'hb7, 8'hff);
        repeat (4) @(negedge dut.video_clk);
        if (dut.g_gs.loader.count !== 16'd32768)
            $fatal(1,"overflow byte counted: %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha2)
            $fatal(1,"overflow byte changed the status: %h",dut.g_gs.ld_status);
        bus_wr(8'hbf, 8'hac);
        status(st_r);
        if (st_r !== 8'haa) $fatal(1,"after commit $B7 = %h",st_r);
        if (dut.g_gs.bios_ok !== 1'b1) $fatal(1,"commit did not set bios_ok");

        // The stream really is the pattern: check all 2048 lines, all 16 bytes.
        for (k = 0; k < 2048; k = k + 1)
            for (j = 0; j < 16; j = j + 1)
                if (dut.u_ddr3.mem[FIRST+k][j*8 +: 8] !== pat(k*16+j))
                    $fatal(1,"image line %0d byte %0d = %h",k,j,
                           dut.u_ddr3.mem[FIRST+k]);

        // 7. A stray $B7 write after the commit must not touch the running
        //    BIOS: `full` masks it here, and `armed` itself must be clear so a
        //    later warm reset (count back at 0) is protected too.
        if (dut.g_gs.loader.armed !== 1'b0) $fatal(1,"armed set after commit");
        bus_wr(8'hb7, 8'h99);
        repeat (4) @(negedge dut.video_clk);
        if (dut.g_gs.ld_status !== 8'haa)
            $fatal(1,"stray write changed the status: %h",dut.g_gs.ld_status);
        if (dut.u_ddr3.mem[FIRST][7:0] !== pat(0))
            $fatal(1,"stray write reached byte 0: %h",dut.u_ddr3.mem[FIRST]);

        // 8. Warm reset: the DDR copy and bios_ok survive, count and armed do
        //    not ($A8 = bios_ok, nothing else set).  With count back at 0,
        //    `armed` is the only thing between a stray write and BIOS byte 0.
        //    No DDR traffic follows, so a model that is still re-calibrating
        //    cannot mask the result.  Video clock is gated by rst_n, so the
        //    pulse is timed on clk_27, and its restart is watched in parallel:
        //    a gated-off video_clk must fail instead of hanging.
        rst_n = 0;
        repeat (10) @(negedge clk);
        rst_n = 1;
        clk_back = 0;
        fork
            begin
                repeat (50) @(negedge dut.video_clk);
                clk_back = 1;
            end
            begin
                repeat (2000) @(negedge clk);
                if (!clk_back) $fatal(1,"video_clk did not restart after the reset");
            end
        join
        status(st_r);
        if (st_r !== 8'ha8) $fatal(1,"after warm reset $B7 = %h",st_r);
        if (dut.g_gs.loader.count !== 16'd0)
            $fatal(1,"warm reset: count %0d",dut.g_gs.loader.count);
        // The image must be intact, not just byte 0 (which is 0 anyway).
        for (k = 0; k < 2048; k = k + 1)
            for (j = 0; j < 16; j = j + 1)
                if (dut.u_ddr3.mem[FIRST+k][j*8 +: 8] !== pat(k*16+j))
                    $fatal(1,"after reset line %0d byte %0d = %h",k,j,
                           dut.u_ddr3.mem[FIRST+k]);
        bus_wr(8'hb7, 8'h99);
        repeat (4) @(negedge dut.video_clk);
        status(st_r);
        if (st_r !== 8'ha8) $fatal(1,"stray write after warm reset: %h",st_r);
        if (dut.u_ddr3.mem[FIRST][7:0] !== pat(0))
            $fatal(1,"warm reset stray write reached byte 0: %h",
                   dut.u_ddr3.mem[FIRST]);

        // 9. After the reset $51 still re-arms and the next byte lands at
        //    offset 0 again.
        bus_wr(8'hbf, 8'h51);
        if (dut.g_gs.ld_status !== 8'ha0)
            $fatal(1,"$51 through $BF: status %h",dut.g_gs.ld_status);
        byte_in(8'h5a);
        wait_idle;
        status(st_r);
        if (st_r !== 8'ha0) $fatal(1,"one byte: $B7 = %h",st_r);
        if (dut.u_ddr3.mem[FIRST][7:0] !== 8'h5a)
            $fatal(1,"page0 byte 0 = %h",dut.u_ddr3.mem[FIRST]);

        $display("PASS tb_gs_ports_top decode=ok gate=ok memwr=ok hibyte=ok image=ok reset=a8");
        $finish;
    end

    initial begin
        #900000000;
        $fatal(1,"timeout at %0t count=%0d status=%h",$time,
               dut.g_gs.loader.count,dut.g_gs.ld_status);
    end
endmodule
`default_nettype wire
