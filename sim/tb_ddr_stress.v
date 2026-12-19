// tb_ddr_stress.v -- arbitration stress for the three DDR3 clients
// ----------------------------------------------------------------------------
// One DDR3 port, three independent traffic sources:
//   * the Z80 DivMMC overlay (read misses and writes, through div_ram.v)
//   * the service port  (TR-DOS / General Sound line transfers, rq_src == 1)
//   * the trace port    (rtl/dbg/trace_buf.v line writes, rq_src == 2)
//
// CHECKED HERE (everything below fails the run, not just prints):
//   1. CPU data integrity: a byte written to DivMMC bank N of the overlay
//      window is read back from DDR3 unchanged, for 14 banks spread over
//      0..63.  The second read of the same line hits the cache and must
//      return the same byte (write-through patch + fetched line agree).
//   2. svc_done / tr_done are owner-separated: exactly one pulse per accepted
//      request, never both in the same cycle.  A trace ack raising svc_done
//      (the old div_ram bug) would break the pulse count.
//   3. Every service and trace request that got a done pulse also got a
//      ready handshake, and both clients make progress while the CPU keeps
//      hammering the port.
//   4. CPU /WAIT stays bounded during the whole run.
//   5. DDR3 command shape: a CPU write writes exactly one byte lane, a
//      service or trace write writes the whole 16-byte line, a read never
//      asserts app_wen.
//
// NOT CHECKED HERE: the wipe-time command sequence and the $FF behaviour
// before calibration (tb_div_ram.v), the trace ring contents (tb_trace.v).
// ============================================================================
`timescale 1ns / 1ps

module tb_ddr_stress;
    reg clk = 0;
    always #20 clk = ~clk;              // 25 MHz video_clk

    reg rst_n = 0;
    wire calib, cold_ready;

    // CPU-facing signals
    reg sel = 0, mapram = 0;
    reg [15:0] addr = 16'h2000;
    reg [5:0]  bank = 0;
    reg nMREQ = 1, nRD = 1, nWR = 1;
    reg [7:0]  din = 0;
    wire [7:0] q;
    wire wait_n;

    // Service port signals
    reg svc_valid = 0, svc_write = 0;
    wire svc_ready, svc_done;
    reg [10:0] svc_bank = 256;
    reg [8:0]  svc_line = 0;
    reg [127:0] svc_wdata;
    wire [127:0] svc_rdata;

    // Trace port signals
    reg tr_valid = 0, tr_write = 0;
    wire tr_ready, tr_done;
    reg [14:0] tr_line = 0;
    reg [127:0] tr_wdata;
    wire [127:0] tr_rdata;

    // DDR3 memory model interface
    wire dc;
    wire [27:0] app_addr;
    wire [2:0]  app_cmd;
    wire app_cmd_en, app_cmd_rdy, app_wen, app_wend, app_wrdy, app_rvalid;
    wire [127:0] app_wdata, app_rdata;
    wire [15:0] app_wmask;
    wire app_rend;

    // DUT: MULTI build (banks 0..191 CPU, 192..255 trace, 256..415 service),
    // GS off, trace on, short cold wipe so the run stays short.
    div_ram #(.MULTI(1), .SVC_EN(1), .GS_EN(0), .TRACE_EN(1), .COLD_LAST(511)) u_dut (
        .clk(clk), .rst_n(rst_n), .sel(sel), .mapram(mapram),
        .addr(addr), .bank(bank), .nMREQ(nMREQ), .nRD(nRD), .nWR(nWR),
        .din(din), .q(q), .wait_n(wait_n), .calib(calib), .cold_ready(cold_ready),
        .sys_sel(1'b0), .sys_bank(7'd0),
        .svc_valid(svc_valid), .svc_ready(svc_ready), .svc_write(svc_write),
        .svc_bank(svc_bank), .svc_line(svc_line), .svc_wdata(svc_wdata),
        .svc_done(svc_done), .svc_rdata(svc_rdata),
        .tr_valid(tr_valid), .tr_ready(tr_ready), .tr_write(tr_write),
        .tr_line(tr_line), .tr_wdata(tr_wdata),
        .tr_done(tr_done), .tr_rdata(tr_rdata),
        .dc(dc), .dc_rst_n(rst_n), .app_addr(app_addr), .app_cmd(app_cmd),
        .app_cmd_en(app_cmd_en), .app_cmd_rdy(app_cmd_rdy),
        .app_wdata(app_wdata), .app_wmask(app_wmask),
        .app_wen(app_wen), .app_wend(app_wend), .app_wrdy(app_wrdy),
        .app_rdata(app_rdata), .app_rvalid(app_rvalid)
    );

    // DDR3 memory model
    ddr3_mem #(.LAT(8), .GS_EN(0), .STALL(0)) u_mem (
        .clk_27(1'b0), .memory_clk(1'b0), .pll_lock(1'b1), .rst_n(rst_n),
        .clk_out(dc), .calib(calib), .app_addr(app_addr), .app_cmd(app_cmd),
        .app_cmd_en(app_cmd_en), .app_cmd_rdy(app_cmd_rdy),
        .app_wdata(app_wdata), .app_wmask(app_wmask),
        .app_wen(app_wen), .app_wend(app_wend), .app_wrdy(app_wrdy),
        .app_rdata(app_rdata), .app_rvalid(app_rvalid), .app_rend(app_rend),
        .ddr_addr(), .ddr_bank(), .ddr_cs(), .ddr_ras(), .ddr_cas(),
        .ddr_we(), .ddr_ck(), .ddr_ck_n(), .ddr_cke(), .ddr_odt(), .ddr_reset_n(),
        .ddr_dm(), .ddr_dq(), .ddr_dqs(), .ddr_dqs_n()
    );

    // Counters
    reg [31:0] cpu_rd_reqs = 0, cpu_wr_reqs = 0;
    reg [31:0] svc_reqs = 0, svc_dones = 0;
    reg [31:0] tr_reqs = 0, tr_dones = 0;
    reg [31:0] max_cpu_wait = 0, current_cpu_wait = 0, error_cnt = 0;
    reg [31:0] loop_cnt = 0;
    reg [7:0]  rdata = 0;               // byte returned by cpu_rd

    // LFSR for pseudo-random traffic (separate seeds so the three stimulus
    // threads cannot perturb each other's sequence)
    reg [31:0] lfsr_reg = 32'hDEADBEEF;
    reg [31:0] lfsr_s   = 32'h1234_5678;
    reg [31:0] lfsr_t   = 32'h9E37_79B9;
    integer svc_n, tr_n;

    // Longest single /WAIT stretch, in video clocks.  A read miss is the only
    // case that may stretch a T state; the bound covers the DDR3 latency plus
    // the mailbox CDC with a wide margin.
    reg in_wait = 0;
    always @(posedge clk) begin
        if (wait_n === 1'b0) begin
            in_wait = 1;
            current_cpu_wait = current_cpu_wait + 1;
            if (current_cpu_wait > max_cpu_wait) max_cpu_wait = current_cpu_wait;
        end else begin
            in_wait = 0;
            current_cpu_wait = 0;
        end
    end

    // Number of zero bits in a masked write: one lane for a CPU byte write,
    // all 16 lanes for a service/trace line write.
    function integer count_zeros;
        input [15:0] mask;
        integer i;
        begin
            count_zeros = 0;
            for (i = 0; i < 16; i = i + 1)
                if (mask[i] == 0) count_zeros = count_zeros + 1;
        end
    endfunction

    // Owner separation of the completion pulses.  svc_done and tr_done are
    // one-cycle pulses in the clk domain, so sample them on the clock edge.
    reg [31:0] svc_done_pulses = 0, tr_done_pulses = 0;
    reg        svc_tr_both_high = 0;
    // Completions that landed while the CPU thread was hammering the port:
    // zero here means the client was only ever served on an idle port.
    reg        cpu_hammering = 0;
    integer    svc_during_cpu = 0, tr_during_cpu = 0;
    integer    svc_reads_during_cpu = 0, tr_reads_during_cpu = 0;
    always @(posedge clk) begin
        if (svc_done) svc_done_pulses <= svc_done_pulses + 1;
        if (tr_done)  tr_done_pulses  <= tr_done_pulses  + 1;
        if (svc_done && tr_done) svc_tr_both_high <= 1'b1;
        if (cpu_hammering) begin
            if (svc_done) svc_during_cpu = svc_during_cpu + 1;
            if (tr_done)  tr_during_cpu  = tr_during_cpu  + 1;
            if (svc_done && !svc_write) svc_reads_during_cpu = svc_reads_during_cpu + 1;
            if (tr_done && !tr_write) tr_reads_during_cpu = tr_reads_during_cpu + 1;
        end
    end

    // DDR3 command shape.  Runs in the clk_out domain: app_cmd_en is only
    // high in a cycle where the command is accepted.  The owner is decoded from
    // the address div_ram presents: bit 20 is set for the service port, the
    // trace lands in banks 192..255, everything else is a CPU byte access.
    // (The cold wipe drives mask 0 at low addresses, so it is skipped.)
    reg [31:0] bad_mask = 0;
    wire [7:0] app_bank_dc = app_addr[19:12];
    wire       app_line_wr = app_addr[20] | (app_bank_dc >= 8'd192);
    // Independent oracle, based on accepted external port payloads.  Comparing
    // physical commands catches even a symmetric write/read address mapping bug.
    reg [27:0] trace_expected_addr;
    reg trace_expected_write;
    integer trace_commands = 0;
    reg [3:0] boundary_writes = 0, boundary_reads = 0;
    reg [27:0] service_expected_addr;
    reg service_expected_write;
    integer service_commands = 0;
    // CPU oracle queue is populated from task arguments before driving strobes,
    // independent of the DUT mailbox/address decode. Writes do not allocate a
    // cache line; only a completed read installs the one-entry reference tag.
    reg [27:0] cpu_expected_addr [0:2047];
    reg cpu_expected_write [0:2047];
    integer cpu_expected_w = 0, cpu_expected_r = 0;
    reg cpu_cache_valid = 0;
    reg [14:0] cpu_cache_tag;
    always @(posedge clk) if (svc_valid && svc_ready) begin
        service_expected_addr = svc_bank * 28'd4096 + svc_line * 28'd8;
        service_expected_write = svc_write;
    end
    always @(posedge dc) if (cold_ready && app_cmd_en) begin
        if (u_dut.rq_src == 0) begin
            if (cpu_expected_r >= cpu_expected_w)
                $fatal(1, "unexpected CPU physical command addr=%h", app_addr);
            if (app_addr !== cpu_expected_addr[cpu_expected_r] ||
                app_cmd !== (cpu_expected_write[cpu_expected_r] ? 3'd0 : 3'd1))
                $fatal(1, "CPU physical command got=%h cmd=%d expected=%h write=%b",
                       app_addr, app_cmd, cpu_expected_addr[cpu_expected_r], cpu_expected_write[cpu_expected_r]);
            cpu_expected_r = cpu_expected_r + 1;
        end else if (u_dut.rq_src == 1) begin
            if (app_addr !== service_expected_addr ||
                app_cmd !== (service_expected_write ? 3'd0 : 3'd1))
                $fatal(1, "service physical command got=%h cmd=%d expected=%h write=%b",
                       app_addr, app_cmd, service_expected_addr, service_expected_write);
            service_commands = service_commands + 1;
        end
    end
    always @(posedge clk) if (tr_valid && tr_ready) begin
        trace_expected_addr = 28'd786432 + (tr_line * 28'd8);
        trace_expected_write = tr_write;
    end
    always @(posedge dc) if (cold_ready && app_cmd_en && u_dut.rq_src == 2) begin
        if (app_addr !== trace_expected_addr || app_cmd !== (trace_expected_write ? 3'd0 : 3'd1))
            $fatal(1, "trace physical command got addr=%h cmd=%d expected addr=%h write=%b",
                   app_addr, app_cmd, trace_expected_addr, trace_expected_write);
        trace_commands = trace_commands + 1;
        case (app_addr)
            28'd786432: if (app_cmd == 0) boundary_writes[0] = 1; else boundary_reads[0] = 1;
            28'd790520: if (app_cmd == 0) boundary_writes[1] = 1; else boundary_reads[1] = 1;
            28'd790528: if (app_cmd == 0) boundary_writes[2] = 1; else boundary_reads[2] = 1;
            28'd1048568: if (app_cmd == 0) boundary_writes[3] = 1; else boundary_reads[3] = 1;
        endcase
    end
    always @(posedge dc) begin
        if (cold_ready && app_cmd_en && app_cmd == 3'd0) begin
            if (app_line_wr) begin
                if (count_zeros(app_wmask) != 16) bad_mask = bad_mask + 1;
            end else if (count_zeros(app_wmask) != 1) bad_mask = bad_mask + 1;
        end else if (app_cmd_en && app_cmd == 3'd1) begin
            if (app_wen) bad_mask = bad_mask + 1;      // a read must not write
        end
    end

    // ---- CPU-side helpers -------------------------------------------------
    // `bank` reaches div_ram through a 2FF synchroniser (bank_s2), so it must
    // be stable for three clocks before the access starts; the same margin as
    // tb_div_ram.v uses.  The strobe is held for two clocks, like a real Z80
    // MREQ/WR pulse.
    task cpu_wr(input [5:0] b, input [12:0] a, input [7:0] d);
        begin
            @(negedge clk);
            bank = b;
            repeat (3) @(negedge clk);
            addr = {3'b001, a}; din = d;
            cpu_expected_addr[cpu_expected_w] = b * 28'd4096 + (a / 16) * 28'd8;
            cpu_expected_write[cpu_expected_w] = 1;
            cpu_expected_w = cpu_expected_w + 1;
            nMREQ = 1'b0; nWR = 1'b0; nRD = 1'b1;
            @(negedge clk);
            #1;
            while (~wait_n) @(negedge clk);   // queue full: wait for the drain
            @(posedge clk);
            @(negedge clk);
            nMREQ = 1'b1; nWR = 1'b1; nRD = 1'b1;
            @(negedge clk);
            cpu_wr_reqs = cpu_wr_reqs + 1;
        end
    endtask

    // Read one byte.  A miss stretches /WAIT until the line is installed; the
    // byte appears on q after the fill edge and the q_r update that follows.
    task cpu_rd(input [5:0] b, input [12:0] a);
        begin
            @(negedge clk);
            bank = b;
            repeat (3) @(negedge clk);
            addr = {3'b001, a};
            if (!cpu_cache_valid || cpu_cache_tag !== {b, a[12:4]}) begin
                cpu_expected_addr[cpu_expected_w] = b * 28'd4096 + (a / 16) * 28'd8;
                cpu_expected_write[cpu_expected_w] = 0;
                cpu_expected_w = cpu_expected_w + 1;
            end
            nMREQ = 1'b0; nRD = 1'b0; nWR = 1'b1;
            @(negedge clk);
            #1;
            while (~wait_n) @(negedge clk);
            // release + 2FF sync + q_r update, as on the real CPU
            @(negedge clk); @(negedge clk); @(negedge clk);
            rdata = q;
            cpu_cache_valid = 1;
            cpu_cache_tag = {b, a[12:4]};
            nMREQ = 1'b1; nRD = 1'b1; nWR = 1'b1;
            @(negedge clk);
            cpu_rd_reqs = cpu_rd_reqs + 1;
        end
    endtask

    task check8(input [7:0] exp, input [5:0] b, input is_hit);
        begin
            if (rdata !== exp) begin
                $display("FAIL: bank %0d read %h, expected %h (hit=%b)", b, rdata, exp, is_hit);
                error_cnt = error_cnt + 1;
            end
        end
    endtask

    task trace_xfer(input wr, input [14:0] ln, input [127:0] data);
        begin
            @(negedge clk);
            tr_valid = 1; tr_write = wr; tr_line = ln; tr_wdata = data;
            @(posedge clk);
            while (!tr_ready) @(posedge clk);
            tr_reqs = tr_reqs + 1;
            @(negedge clk); tr_valid = 0;
            while (!tr_done) @(negedge clk);
            tr_dones = tr_dones + 1;
            if (!wr && tr_rdata !== data)
                $fatal(1, "trace read line=%d got=%h expected=%h", ln, tr_rdata, data);
        end
    endtask

    task service_xfer(input wr, input [10:0] bn, input [8:0] ln, input [127:0] data);
        begin
            @(negedge clk);
            svc_valid = 1; svc_write = wr; svc_bank = bn; svc_line = ln; svc_wdata = data;
            @(posedge clk);
            while (!svc_ready) @(posedge clk);
            svc_reqs = svc_reqs + 1;
            @(negedge clk); svc_valid = 0;
            while (!svc_done) @(negedge clk);
            svc_dones = svc_dones + 1;
            if (!wr && svc_rdata !== data)
                $fatal(1, "service read bank=%d line=%d got=%h expected=%h", bn, ln, svc_rdata, data);
        end
    endtask

    // Main test sequence
    integer k;
    reg [5:0] bb;
    reg [5:0] banks [0:13];
    reg [7:0] pat [0:13];
    reg [14:0] boundary [0:3];
    reg [127:0] boundary_data [0:3];

    initial begin
        // sel = 1: the DivMMC overlay is mapped, so $2000-$3FFF really hits
        // the DDR3 window (ram_sel = div_sel & addr[15:13] == 3'b001).  With
        // sel = 0 every CPU access is a no-op and no request, no /WAIT and no
        // queue pressure are generated at all.
        sel = 1; mapram = 0; addr = 16'h2000; bank = 0; nMREQ = 1; nRD = 1; nWR = 1;
        din = 0; svc_valid = 0; svc_write = 0; tr_valid = 0; tr_write = 0;
        svc_wdata = 128'd0; tr_wdata = 128'd0;
        error_cnt = 0; max_cpu_wait = 0;

        if ($test$plusargs("vcd")) begin
            $dumpfile("tb_ddr_stress.vcd"); $dumpvars(0, tb_ddr_stress);
        end

        repeat (10) @(negedge clk);
        rst_n = 1'b1;
        wait (calib === 1'b1);
        wait (cold_ready === 1'b1);
        repeat (20) @(negedge clk);

        // Phase 1: write/read-back over the DivMMC banks (6-bit $E3 bank)
        $display("PHASE 1: CPU bank boundaries");
        banks[0] = 6'd0;   banks[1] = 6'd1;   banks[2] = 6'd3;
        banks[3] = 6'd7;   banks[4] = 6'd8;   banks[5] = 6'd15;
        banks[6] = 6'd16;  banks[7] = 6'd31;  banks[8] = 6'd32;
        banks[9] = 6'd47;  banks[10] = 6'd48; banks[11] = 6'd55;
        banks[12] = 6'd62; banks[13] = 6'd63;
        for (k = 0; k < 14; k = k + 1) begin
            pat[k] = {2'b10, banks[k]};
            cpu_wr(banks[k], 13'h0100 + {7'd0, banks[k]}, pat[k]);
        end
        // Read back in reverse order: every access is a different bank and
        // therefore a cold miss, so the byte comes from DDR3, not the cache.
        for (k = 13; k >= 0; k = k - 1) begin
            cpu_rd(banks[k], 13'h0100 + {7'd0, banks[k]});
            check8(pat[k], banks[k], 1'b0);
            cpu_rd(banks[k], 13'h0100 + {7'd0, banks[k]});      // cache hit
            check8(pat[k], banks[k], 1'b1);
        end

        // Write EVERY bank before any read at the SAME byte offset: dropping
        // any bank bit must overwrite a different bank's distinct pattern.
        $display("PHASE 1a: CPU bank alias at common offset");
        for (k = 0; k < 14; k = k + 1)
            cpu_wr(banks[k], 13'h07ad, {2'b01, banks[k]});
        for (k = 0; k < 14; k = k + 1) begin
            cpu_rd(banks[k], 13'h07ad);
            check8({2'b01, banks[k]}, banks[k], 1'b0);
        end

        $display("PHASE 1b: trace physical boundaries and readback");
        boundary[0] = 0; boundary[1] = 511; boundary[2] = 512; boundary[3] = 32767;
        for (k = 0; k < 4; k = k + 1) begin
            boundary_data[k] = {32'h01234567 + k, 32'h89abcdef ^ k, 32'hfedcba98 - k, 32'h76543210 + k};
            trace_xfer(1, boundary[k], boundary_data[k]);
        end
        for (k = 3; k >= 0; k = k - 1)
            trace_xfer(0, boundary[k], boundary_data[k]);
        // Retire the last boundary completion before enabling CPU coverage.
        repeat (2) @(negedge clk);

        // Phase 2: concurrent hammering -- CPU, service and trace all request
        // the one DDR3 port at the same time.  This is the arbitration case:
        // every service/trace request must still be served (no starvation
        // while the CPU keeps the port busy, invariant 3/4) and /WAIT must
        // stay bounded.
        $display("PHASE 2: concurrent CPU + service + trace");
        fork
            begin : cpu_hammer
                cpu_hammering = 1;
                for (loop_cnt = 0; loop_cnt < 200; loop_cnt = loop_cnt + 1) begin
                    lfsr_reg = {lfsr_reg[30:0], lfsr_reg[31] ^ lfsr_reg[21] ^ lfsr_reg[1] ^ lfsr_reg[0]};
                    cpu_wr(lfsr_reg[15:10], lfsr_reg[22:10], lfsr_reg[7:0]);
                    cpu_rd(lfsr_reg[15:10], lfsr_reg[22:10]);
                    check8(lfsr_reg[7:0], lfsr_reg[15:10], 1'b0);
                end
                cpu_hammering = 0;
            end
            begin : svc_hammer
                for (svc_n = 0; svc_n < 50; svc_n = svc_n + 1) begin
                    lfsr_s = {lfsr_s[30:0], lfsr_s[31] ^ lfsr_s[21] ^ lfsr_s[1] ^ lfsr_s[0]};
                    service_xfer(1, 11'd256 + ({3'd0, lfsr_s[15:8]} % 11'd160), lfsr_s[8:0],
                                 {lfsr_s, ~lfsr_s, lfsr_s, ~lfsr_s});
                    service_xfer(0, svc_bank, svc_line, svc_wdata);
                end
            end
            begin : tr_hammer
                for (tr_n = 0; tr_n < 30; tr_n = tr_n + 1) begin
                    lfsr_t = {lfsr_t[30:0], lfsr_t[31] ^ lfsr_t[21] ^ lfsr_t[1] ^ lfsr_t[0]};
                    trace_xfer(1, lfsr_t[14:0], {lfsr_t, ~lfsr_t, lfsr_t, ~lfsr_t});
                    trace_xfer(0, tr_line, tr_wdata);
                end
            end
        join

        // Let the last write completions drain before the final checks
        repeat (500) @(posedge clk);

        // Phase 5: final verification
        $display("PHASE 5: Final verification");
        if (boundary_writes !== 4'hf || boundary_reads !== 4'hf || trace_commands != tr_reqs)
            $fatal(1, "trace physical coverage writes=%b reads=%b commands=%d reqs=%d",
                   boundary_writes, boundary_reads, trace_commands, tr_reqs);
        if (svc_reads_during_cpu == 0 || tr_reads_during_cpu == 0)
            $fatal(1, "no readback under CPU load: service=%d trace=%d",
                   svc_reads_during_cpu, tr_reads_during_cpu);
        if (service_commands != svc_reqs || cpu_expected_r != cpu_expected_w || cpu_expected_r == 0)
            $fatal(1, "physical coverage CPU=%d/%d service=%d/%d",
                   cpu_expected_r, cpu_expected_w, service_commands, svc_reqs);
        if (svc_reqs != 100 || tr_reqs != 68 || cpu_rd_reqs != 242 || cpu_wr_reqs != 228)
            $fatal(1, "traffic coverage incomplete");
        if (max_cpu_wait > 1200) begin
            $display("FAIL: /WAIT stretched for %0d clk", max_cpu_wait);
            error_cnt = error_cnt + 1;
        end
        if (svc_dones != svc_reqs) begin
            $display("FAIL: svc done=%0d reqs=%0d", svc_dones, svc_reqs);
            error_cnt = error_cnt + 1;
        end
        if (tr_dones != tr_reqs) begin
            $display("FAIL: trace done=%0d reqs=%0d", tr_dones, tr_reqs);
            error_cnt = error_cnt + 1;
        end
        if (tr_dones == 0) begin
            $display("FAIL: trace starvation");
            error_cnt = error_cnt + 1;
        end
        if (svc_done_pulses != svc_reqs) begin
            $display("FAIL: svc_done pulsed %0d times for %0d service reqs (trace leaked svc_done)",
                     svc_done_pulses, svc_reqs);
            error_cnt = error_cnt + 1;
        end
        if (tr_done_pulses != tr_reqs) begin
            $display("FAIL: tr_done pulsed %0d times for %0d trace reqs",
                     tr_done_pulses, tr_reqs);
            error_cnt = error_cnt + 1;
        end
        if (svc_tr_both_high) begin
            $display("FAIL: svc_done and tr_done high in the same cycle");
            error_cnt = error_cnt + 1;
        end
        if (bad_mask != 0) begin
            $display("FAIL: %0d DDR3 commands with a wrong write mask / read+write", bad_mask);
            error_cnt = error_cnt + 1;
        end
        if (tr_during_cpu == 0) begin
            $display("FAIL: no trace request was served while the CPU was active");
            error_cnt = error_cnt + 1;
        end
        if (svc_during_cpu == 0) begin
            $display("FAIL: no service request was served while the CPU was active");
            error_cnt = error_cnt + 1;
        end

        if (error_cnt == 0) begin
            $display("COVER physical CPU=%0d/%0d service=%0d/%0d", cpu_expected_r,
                     cpu_expected_w, service_commands, svc_reqs);
            $display("COVER trace boundary W/R=%b/%b physical commands=%0d readbacks under CPU svc=%0d trace=%0d",
                     boundary_writes, boundary_reads, trace_commands, svc_reads_during_cpu, tr_reads_during_cpu);
            $display("PASS tb_ddr_stress cpu_rd=%0d cpu_wr=%0d svc=%0d/%0d trc=%0d/%0d maxwait=%0d",
                       cpu_rd_reqs, cpu_wr_reqs, svc_during_cpu, svc_dones,
                       tr_during_cpu, tr_dones, max_cpu_wait);
        end else $fatal(1, "FAILED");

        $finish;
    end

    // Timeout watchdog
    initial begin
        repeat (50000000) @(posedge clk);
        $fatal(1, "TIMEOUT");
    end
endmodule
