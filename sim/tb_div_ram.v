// ============================================================================
// tb_div_ram.v -- unit test for div_ram.v + the behavioural DDR3 model
// ----------------------------------------------------------------------------
// The CPU-facing protocol is imitated directly: hold the address, assert
// /MREQ with /RD or /WR, stretch while wait_n is low, sample q afterwards.
// The real Z80 has a 2FF synchroniser on wait_n and registers di, so the bench
// waits two extra clocks after the release before sampling -- the same margin
// the hardware gives.
//
// Checks:
//   1. calibration -> the window reads $FF before it, real data after
//   2. a read miss stalls (wait_n low) and returns the DDR3 byte
//   3. a second access inside the same 16-byte line never stalls (cache hit)
//   4. bank isolation: the same offset in another $E3 bank reads differently
//   5. byte lanes: a single-byte write changes exactly one byte of the line
//   6. write-then-read inside one line is coherent (cache patch + write-through)
//   7. region split: DivMMC banks 0..63 vs ZX banks 64..191 in one 29-bit
//      request word, and (Pentagon 1024) sys_bank 127 = DDR3 bank 191
//   8. same offset in ZX banks 191/190 and DivMMC bank 63: three distinct
//      patterns, so a lost top bank bit (191->63) or a wrong 8K stride
//      cannot pass; mapram with $DFFD paging in must not steal a ZX bank
//   9. DDR stops answering: the watchdog frees the CPU, then $FF
// ============================================================================
`timescale 1ns / 1ps

module tb_div_ram #(parameter MULTI = 1);
    reg        clk = 1'b0;
    reg        rst_n = 1'b0;
    reg        sel = 1'b0;
    reg        mapram = 1'b0, sys_sel = 1'b0;
    reg [6:0]  sys_bank = 7'd0;
    reg [2:0]  window = 3'b001;
    reg [15:0] addr = 16'd0;
    reg [5:0]  bank = 6'd0;
    reg        nMREQ = 1'b1, nRD = 1'b1, nWR = 1'b1;
    reg [7:0]  din = 8'd0;
    wire [7:0] q;
    wire       wait_n;
    wire       cold_ready;

    // ---- DDR3 side ---------------------------------------------------------
    wire        dc;
    wire        calib;
    wire [27:0] app_addr;
    wire [2:0]  app_cmd;
    wire        app_cmd_en, app_cmd_rdy;
    wire [127:0] app_wdata;
    wire [15:0]  app_wmask;
    wire        app_wen, app_wend, app_wrdy;
    wire [127:0] app_rdata;
    wire        app_rvalid, app_rend;

    wire [13:0] ddr_addr;
    wire [2:0]  ddr_bank;
    wire        ddr_cs, ddr_ras, ddr_cas, ddr_we, ddr_ck, ddr_ck_n, ddr_cke, ddr_odt, ddr_reset_n;
    wire [1:0]  ddr_dm;
    wire [15:0] ddr_dq;
    wire [1:0]  ddr_dqs, ddr_dqs_n;

    always #20 clk = ~clk;              // 25 MHz, like video_clk

    div_ram #(.MULTI(MULTI)) u_dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .sel         (sel),
        .mapram      (mapram),
        .sys_sel     (sys_sel),
        .sys_bank    (sys_bank),
        .addr        (addr),
        .bank        (bank),
        .nMREQ       (nMREQ),
        .nRD         (nRD),
        .nWR         (nWR),
        .din         (din),
        .q           (q),
        .wait_n      (wait_n),
        .calib       (calib),
        .cold_ready  (cold_ready),
        .dc          (dc),
        .dc_rst_n    (rst_n),
        .app_addr    (app_addr),
        .app_cmd     (app_cmd),
        .app_cmd_en  (app_cmd_en),
        .app_cmd_rdy (app_cmd_rdy),
        .app_wdata   (app_wdata),
        .app_wmask   (app_wmask),
        .app_wen     (app_wen),
        .app_wend    (app_wend),
        .app_wrdy    (app_wrdy),
        .app_rdata   (app_rdata),
        .app_rvalid  (app_rvalid)
    );

    ddr3_mem #(.LAT(8)) u_mem (
        .clk_27      (1'b0),
        .memory_clk  (1'b0),
        .pll_lock    (1'b1),
        .rst_n       (rst_n),
        .clk_out     (dc),
        .calib       (calib),
        .app_addr    (app_addr),
        .app_cmd     (app_cmd),
        .app_cmd_en  (app_cmd_en),
        .app_cmd_rdy (app_cmd_rdy),
        .app_wdata   (app_wdata),
        .app_wmask   (app_wmask),
        .app_wen     (app_wen),
        .app_wend    (app_wend),
        .app_wrdy    (app_wrdy),
        .app_rdata   (app_rdata),
        .app_rvalid  (app_rvalid),
        .app_rend    (app_rend),
        .ddr_addr    (ddr_addr),
        .ddr_bank    (ddr_bank),
        .ddr_cs      (ddr_cs),
        .ddr_ras     (ddr_ras),
        .ddr_cas     (ddr_cas),
        .ddr_we      (ddr_we),
        .ddr_ck      (ddr_ck),
        .ddr_ck_n    (ddr_ck_n),
        .ddr_cke     (ddr_cke),
        .ddr_odt     (ddr_odt),
        .ddr_reset_n (ddr_reset_n),
        .ddr_dm      (ddr_dm),
        .ddr_dq      (ddr_dq),
        .ddr_dqs     (ddr_dqs),
        .ddr_dqs_n   (ddr_dqs_n)
    );

    integer wipe_lines = 0;
    always @(posedge dc) if (app_cmd_en) begin
        if (^app_addr === 1'bx || app_addr >= 28'hC0000 || app_addr[2:0] != 0)
            $fatal(1, "Invalid MIG address %h", app_addr);
        if (!cold_ready) begin
            if (app_addr != wipe_lines * 8 || app_cmd !== 0 ||
                app_wmask !== 16'd0 || app_wdata !== 128'd0)
                $fatal(1, "Invalid wipe at line %0d", wipe_lines);
            wipe_lines = wipe_lines + 1;
        end
    end

    integer errors = 0;
    integer waits  = 0;                 // clk cycles spent in wait per access

    task check(input [7:0] got, input [7:0] exp, input [255:0] what);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got %02x exp %02x @ %0t", what, got, exp, $time);
                errors = errors + 1;
            end else
                $display("ok   %0s: %02x", what, got);
        end
    endtask

    // ---- write one byte ----------------------------------------------------
    task mem_write(input [5:0] b, input [12:0] off, input [7:0] d);
        begin
            @(negedge clk);
            bank = b;
            repeat (3) @(negedge clk);      // bank crosses with a 2FF
            addr = {window, off};
            din  = d;
            nMREQ = 1'b0; nWR = 1'b0;
            @(negedge clk);
            #1;
            waits = 0;
            while (!wait_n) begin
                waits = waits + 1;
                @(negedge clk); #1;
            end
            @(posedge clk);                 // the strobe is 2+ clocks on the Z80
            @(negedge clk);
            nMREQ = 1'b1; nWR = 1'b1;
            @(negedge clk);
        end
    endtask

    // ---- read one byte -----------------------------------------------------
    reg [7:0] rd_val;
    task mem_read(input [5:0] b, input [12:0] off, output [7:0] d);
        begin
            @(negedge clk);
            bank = b;
            repeat (3) @(negedge clk);
            addr = {window, off};
            nMREQ = 1'b0; nRD = 1'b0;
            @(negedge clk);
            #1;
            waits = 0;
            while (!wait_n) begin
                waits = waits + 1;
                @(negedge clk); #1;
            end
            // wait_n release + 2FF sync + q_r update, as on the real CPU
            @(negedge clk); @(negedge clk); @(negedge clk);
            d = q;
            nMREQ = 1'b1; nRD = 1'b1;
            @(negedge clk);
        end
    endtask

    integer i;
    reg [7:0] v;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("tb_div_ram.vcd");
            $dumpvars(0, tb_div_ram);
        end

        // 1. before calibration: $FF, no stall
        addr = 16'h2100; sel = 1'b1;
        nMREQ = 1'b0; nRD = 1'b0;
        repeat (4) @(negedge clk);
        check(q, 8'hFF, "pre-calib read");
        nMREQ = 1'b1; nRD = 1'b1;
        @(negedge clk);

        rst_n = 1'b1;
        wait (calib === 1'b1);
        // Cold-start wipe must finish before the window is live: ddr_ok is
        // gated by cold_done, so every access before this reads $FF.
        wait (cold_ready === 1'b1);
        // Cold-start wipe covers 64 x 8K DivMMC (512K) always and the
        // 128 x 8K ZX banks (1 MB) only in a MULTI build = 98304 lines of
        // 16 B.  Non-MULTI wipes 32768 lines (DivMMC only).
        if (wipe_lines != (MULTI ? 98304 : 32768))
            $fatal(1, "Wiped %0d lines", wipe_lines);
        $display("cold wipe done at %0t", $time);
        repeat (4) @(negedge clk);

        // 2. write pattern, read back (miss)
        for (i = 0; i < 16; i = i + 1)
            mem_write(6'd0, 13'h0100 + i[12:0], 8'h10 + i[7:0]);
        for (i = 0; i < 16; i = i + 1) begin
            mem_read(6'd0, 13'h0100 + i[12:0], v);
            check(v, 8'h10 + i[7:0], "line 0100");
        end

        // 3. cache hit: reread the same line, no stall
        mem_read(6'd0, 13'h0100, v);
        mem_read(6'd0, 13'h0107, v);
        check(v, 8'h17, "cache hit 0107");
        if (waits != 0) begin
            $display("FAIL cache hit stalled %0d clks", waits);
            errors = errors + 1;
        end

        // 4. bank isolation
        mem_write(6'd1, 13'h0100, 8'hA5);
        mem_read(6'd0, 13'h0100, v);   check(v, 8'h10, "bank0 still 10");
        mem_read(6'd1, 13'h0100, v);   check(v, 8'hA5, "bank1 A5");
        mem_read(6'd63, 13'h0100, v);  check(v, 8'h00, "bank63 zero");

        // 5. byte lanes: one byte of the line changes
        mem_write(6'd2, 13'h0200, 8'h11);
        mem_write(6'd2, 13'h0201, 8'h22);
        mem_write(6'd2, 13'h0202, 8'h33);
        mem_write(6'd2, 13'h0203, 8'h44);
        for (i = 0; i < 8; i = i + 1) begin
            mem_read(6'd2, 13'h0200 + i[12:0], v);
            check(v, (i == 0) ? 8'h11 : (i == 1) ? 8'h22 : (i == 2) ? 8'h33 :
                       (i == 3) ? 8'h44 : 8'h00, "lane 0200+i");
        end

        // 6. write-then-read inside a cached line
        mem_read(6'd0, 13'h0108, v);   check(v, 8'h18, "cached 0108");
        mem_write(6'd0, 13'h0108, 8'h5A);
        mem_read(6'd0, 13'h0108, v);   check(v, 8'h5A, "patched 0108");

        // and the write reached DDR3: drop the cache by touching another line
        mem_read(6'd0, 13'h0110, v);
        mem_read(6'd0, 13'h0108, v);   check(v, 8'h5A, "DDR3 kept 0108");

        // 7. Check physical boundaries and identical low tags across regions.
        mem_write(6'd63, 13'h1fff, 8'h63);
        mem_write(6'd0, 13'h0000, 8'hD0);
        mem_read(6'd0, 13'h0000, v); check(v, 8'hD0, "DivMMC first byte");
        check(u_mem.mem[32767][127:120], 8'h63, "DivMMC last MIG lane");
        if (MULTI == 1) begin
            sys_sel = 1; sys_bank = 0; sel = 0; window = 3'b110;
            mem_write(6'd0, 13'h0000, 8'hA0);
            sys_sel = 0; sel = 1; window = 3'b001;
            mem_read(6'd0, 13'h0000, v); check(v, 8'hD0, "Div cache not patched");
            sys_sel = 1; mapram = 1; sys_bank = 15;
            mem_write(6'd3, 13'h1fff, 8'hAF); // bank 3 lock must not apply
            window = 3'b000;
            mem_write(6'd3, 13'h0000, 8'hB0); // lower MAPRAM window too
            sel = 0; window = 3'b111; sys_bank = 0;
            mem_read(6'd3, 13'h0000, v); check(v, 8'hA0, "ZX first byte");
            if (waits == 0) $fatal(1, "False cache hit across regions");
            check(u_mem.mem[32768][7:0], 8'hA0, "ZX first MIG lane");
            check(u_mem.mem[40959][127:120], 8'hAF, "ZX last MIG lane");
            sys_bank = 15;
            mem_read(6'd3, 13'h0000, v); check(v, 8'hB0, "ZX bank 15 offset 0");
            mem_read(6'd3, 13'h1fff, v); check(v, 8'hAF, "ZX last byte");
            sys_sel = 0; sel = 1; window = 3'b001;
            mem_write(6'd3, 13'h0000, 8'hEE);
            mem_read(6'd3, 13'h0000, v); check(v, 8'h00, "Div MAPRAM lock");
            mapram = 0;

            // Pentagon 1024 ($DFFD): physical page 63 = {dpage=7, page=7}.
            // sys_bank carries {ppage[5:0], addr[13]}, so the upper half of
            // page 63 is sys_bank 127 -> DDR3 bank 64+127 = 191, the last 8K
            // bank of the 1 MB ZX RAM.  A wrong bank stride would fold this
            // into bank 127 (or into the DivMMC banks), so the checks below
            // also pin the 8K stride at the very top of the region.
            sys_sel = 1; sys_bank = 7'd127; sel = 0; window = 3'b111;
            mem_write(6'd0, 13'h0200, 8'hE7);
            sys_sel = 0; sel = 1; window = 3'b001;   // evict the cache line
            mem_read(6'd0, 13'h1000, v);
            sys_sel = 1; sel = 0; window = 3'b111;
            mem_read(6'd0, 13'h0200, v); check(v, 8'hE7, "page 63 upper half");
            if (waits == 0) $fatal(1, "page 63 read hit a stale line");
            // read-back above completes the queued write, so the array is valid
            check(u_mem.mem[191*512 + 32][7:0], 8'hE7, "page63 hi MIG lane");
            check(u_mem.mem[190*512 + 32][7:0], 8'h00, "page63 lo untouched");
            // lower half of the same page is a different 8K bank (190)
            sys_bank = 7'd126;
            mem_read(6'd0, 13'h0200, v); check(v, 8'h00, "page 63 lower half");

            // Same offset in banks 191 / 190 / 63: distinct patterns, so a
            // lost top bank bit (191->63, 190->62) or a wrong 8K stride must
            // return the wrong byte instead of passing as "zero".  Reads run
            // back to back, so the cache has to miss on each new tag.
            sys_sel = 1; sel = 0; window = 3'b111;
            sys_bank = 7'd127; mem_write(6'd0, 13'h0400, 8'h91);
            sys_bank = 7'd126; mem_write(6'd0, 13'h0400, 8'h90);
            sys_sel = 0; sel = 1; window = 3'b001;
            mem_write(6'd63, 13'h0400, 8'h3F);
            sys_sel = 1; sel = 0; window = 3'b111;
            sys_bank = 7'd127;
            mem_read(6'd0, 13'h0400, v); check(v, 8'h91, "pattern bank 191");
            sys_bank = 7'd126;
            mem_read(6'd0, 13'h0400, v); check(v, 8'h90, "pattern bank 190");
            sys_sel = 0; sel = 1; window = 3'b001;
            mem_read(6'd63, 13'h0400, v); check(v, 8'h3F, "pattern bank 63");
            sys_sel = 1; sel = 0; window = 3'b111;
            sys_bank = 7'd127;
            mem_read(6'd0, 13'h0400, v); check(v, 8'h91, "pattern bank 191 again");
            check(u_mem.mem[191*512 + 64][7:0], 8'h91, "pattern 191 lane");
            check(u_mem.mem[190*512 + 64][7:0], 8'h90, "pattern 190 lane");
            check(u_mem.mem[ 63*512 + 64][7:0], 8'h3F, "pattern 63 lane");

            // mapram must not steal a ZX bank.  With the DivMMC overlay
            // mapped (sel=1) and mapram set, $C000 is still ZX RAM:
            // div_ram.v:185 `div_sel = sel & ~sys_hit` makes the physical
            // bank win, and the same guard covers the $0000-$1FFF mapram
            // window itself (checked below).
            sys_sel = 1; sel = 1; mapram = 1; window = 3'b111;
            sys_bank = 7'd127;
            mem_write(6'd3, 13'h0408, 8'h5C);
            sys_sel = 0; sel = 1; mapram = 0; window = 3'b001;
            mem_write(6'd3, 13'h0408, 8'h3F);
            mem_read(6'd3, 13'h0408, v); check(v, 8'h3F, "mapram kept bank 3");
            sys_sel = 1; sel = 0; window = 3'b111; sys_bank = 7'd127;
            mem_read(6'd0, 13'h0408, v); check(v, 8'h5C, "mapram did not steal ZX");
            // both selects high at $0000-$1FFF: ZX still wins over bank 3
            sel = 1; mapram = 1; window = 3'b000;
            mem_write(6'd3, 13'h0000, 8'hA7);
            sys_sel = 0; sel = 1; mapram = 0; window = 3'b001;
            mem_read(6'd3, 13'h0000, v); check(v, 8'h00, "bank3 not redirected");
            sys_sel = 1; sel = 0; window = 3'b111; sys_bank = 7'd127;
            mem_read(6'd0, 13'h0000, v); check(v, 8'hA7, "ZX got the mapram write");
            // plain mapram still maps DivMMC bank 3 at $0000-$1FFF (writes
            // through that window are blocked by the CPLD model, so bank 3
            // is written via $2000-$3FFF first)
            sys_sel = 0; sel = 1; mapram = 0; window = 3'b001;
            mem_write(6'd3, 13'h0000, 8'hC3);
            mem_read(6'd0, 13'h1000, v);            // evict tag {bank3, 0}
            mapram = 1; window = 3'b000;
            mem_read(6'd5, 13'h0000, v); check(v, 8'hC3, "mapram read bank 3");
            mapram = 0;
            sys_sel = 0; sel = 1; window = 3'b001;   // back to the $E3 window
        end else begin
            sys_sel = 1; sys_bank = 15;
            mem_read(6'd0, 13'h0000, v); check(v, 8'hD0, "MULTI=0 ignores sys_sel");
            sys_sel = 0;
        end
        mem_read(6'd63, 13'h1fff, v); check(v, 8'h63, "DivMMC last byte");
        mem_read(6'd0, 13'h0000, v); check(v, 8'hD0, "DivMMC first byte reloaded");

        // 8. DDR stops answering: the watchdog must free the CPU, and from
        //    then on the window reads $FF instead of foreign cache bytes.
        //    (Freeze the model's command ready; a fresh line forces a miss.)
        force u_mem.app_cmd_rdy = 1'b0;
        @(negedge clk);
        addr = {3'b001, 13'h0300};
        nMREQ = 1'b0; nRD = 1'b0;
        #1;
        if (wait_n !== 1'b0) begin
            $display("FAIL dead DDR did not stall");
            errors = errors + 1;
        end
        waits = 0;
        while (!wait_n && (waits < 6000)) begin
            waits = waits + 1;
            @(negedge clk); #1;
        end
        if (wait_n !== 1'b1) begin
            $display("FAIL watchdog never released the CPU");
            errors = errors + 1;
        end else if (waits < 4090) begin
            $display("FAIL watchdog fired too early (%0d clk)", waits);
            errors = errors + 1;
        end else
            $display("ok   watchdog freed the CPU after %0d clk", waits);
        repeat (3) @(negedge clk);
        check(q, 8'hFF, "window $FF after fault");
        nMREQ = 1'b1; nRD = 1'b1;
        release u_mem.app_cmd_rdy;

        if (errors == 0) $display("PASS tb_div_ram");
        else             $fatal(1, "FAILED %0d checks", errors);
        $finish;
    end

    initial begin
        #8000000;
        $fatal(1, "TIMEOUT");
    end

endmodule
