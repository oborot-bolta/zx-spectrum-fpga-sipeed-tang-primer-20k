// ============================================================================
//  tb_nmi_trdos.v -- F12/C7 during TR-DOS goes to the TR-DOS NMI handler
// ----------------------------------------------------------------------------
//  Replaces the old tb_nmi_mask.v.  That bench forced trdos_eff and then
//  watched a blocked output, i.e. it tested the block that is now removed.
//  This one is a full-top integration: real rtl/zx_top.v (real TV80, real
//  rtl/zx_models.v, real rtl/trdos_ovl.v, real zx48.hex + trdos.hex from the
//  prepared tree) with no force on any control signal.  The only stimulus is
//  the F12 key at the HID decoder output (`f12_usb`, the signal the USB
//  keyboard path drives); everything downstream -- the arming block, nmi_hold,
//  /NMI to the CPU, the ROM mux -- runs for real.
//
//  Why.  A delta review found that gating the request with trdos_eff races on
//  the entry: F12 on the last T-state of JP $3D00 leaves the CPU with /NMI
//  already latched, and the request was dropped.  But the premise ("the TR-DOS
//  ROM has no NMI stub, so the machine hangs") is false: trdos.hex answers
//  $0066 with C3 56 2A (JP $2A56 -> JP $0A1A), a complete NMI handler that
//  pushes AF, refreshes R, checks the "DSC" signature at $5C7F-$5C81 and then
//  either jumps through ($0A41: LD HL,($5CB3); JP (HL)) or copies 5 bytes from
//  RAM $8A63 to $5CDD and executes them.  So the request must not be blocked;
//  the esxDOS $0066 stub stays out of the way through the zx_models nmi_fetch
//  gate instead.  What happens after the copy depends on $8A63, so this bench
//  checks the machine code it put there, not a "return to the program".
//
//  Program (patched into the 48K ROM; every asserted byte is the real image):
//      $0000  F3          DI
//      $0001  31 00 FF    LD SP,$FF00
//      $0004  21 63 8A    LD HL,$8A63    <- the handler's copy source
//      $0007  3E 3E       LD A,$3E
//      $0009  77          LD (HL),A       pattern 3E 5A 18 00 00
//      $000A  23          INC HL          (LD A,$5A; JR $+0)
//      $000B  3E 5A       LD A,$5A
//      $000D  77          LD (HL),A
//      $000E  23          INC HL
//      $000F  3E 18       LD A,$18
//      $0011  77          LD (HL),A
//      $0012  23          INC HL
//      $0013  AF          XOR A
//      $0014  77          LD (HL),A
//      $0015  23          INC HL
//      $0016  77          LD (HL),A
//      $0017  06 00       LD B,$00
//      $0019  10 FE       DJNZ $0019     <- phase 1 press lands here
//      $001B  CD 00 3D    CALL $3D00     <- real M1 entry fetch
//      $001E  18 FE       JR $001E
//  $8A63 is filled by that program, not by the bench: the 5 bytes the TR-DOS
//  handler copies must be the RAM content that really exists at handler time.
//  The old fixture left $8A63 zero and $5CDD zero, so "LDIR copied the
//  pattern" was indistinguishable from "nothing was written".
//  $5CB0 (screen BSRAM) is preloaded non-zero, so the 48K ROM NMI path
//  (PUSH AF/PUSH HL/LD HL,($5CB0)/... RETN) returns instead of JP ($5CB0)=0;
//  that is the documented 48K behaviour when a routine is installed.
//  $5CDD-$5CE1 (the LDIR destination) is pre-filled with $FF; the 5-byte data
//  checks below only pass if the whole copy landed.
//  $5D00 holds a restart pad (JP $0000): after the copied pattern and a short
//  NOP slide the CPU re-runs the patched program, so every phase gets its own
//  TR-DOS entry instead of one window with nested presses.  Without the pad
//  the exit would slide through RAM and never come back.
//
//  Phases:
//    1. press while the program runs in the 48K ROM  -> $0066 must fetch $F5
//       (zx48.hex push af) with trdos_eff=0, and the handler must RETN;
//    2. the CALL $3D00 raises the window, press -> $0066 must
//       fetch $C3 (trdos.hex JP $2A56) with trdos_eff=1, $2A56 must fetch $C3,
//       $0A1A must follow, and the machine must keep fetching.  Without the
//       DSC signature the handler takes $0A45 -> $0A55: LDIR copies 5 bytes
//       from RAM $8A63 to $5CDD and JP $5CDD, so the leaving fetch must be
//       exactly $5CDD and must execute the copied $3E (LD A,$5A) with the
//       operand $5A on the bus;
//    3. press after the window is gone -> $0066 fetches $F5 again;
//    2b. after the restart pad the program enters TR-DOS again and the press is
//       sent on the CALL $3D00 fetch, before the entry. In the observed run
//       /NMI goes low before entry but does not overlap arming=1/on=0;
//       the CPU fetches the TR-DOS vector after the $3D00 fetch, with on=1.
//       Check delivery, entry and exit without claiming exact overlap coverage.
// ============================================================================
`timescale 1ns/1ps

module tb_nmi_trdos;

    reg clk_27 = 1'b0;
    always #50 clk_27 = ~clk_27;      // 10 MHz into the rPLL stub (video_clk /5)

    reg rst_n = 1'b0;
    initial begin
        #4000 rst_n = 1'b1;
    end

    wire        tmds_clk_p, tmds_clk_n;
    wire [2:0]  tmds_data_p, tmds_data_n;
    wire        i2s_bck, i2s_ws, i2s_din, pa_en;
    wire        sd_clk, sd_mosi, sd_cs;
    wire [7:0]  kbd_row_n;
    wire [4:0]  kbd_col_n = 5'b11111;
    wire [7:0]  ulpi_data;
    wire        ulpi_stp, ulpi_rst_n, dbg_txd;
    wire [3:0]  user_led;

    wire [13:0] ddr_addr;
    wire [2:0]  ddr_bank;
    wire        ddr_cs, ddr_ras, ddr_cas, ddr_we, ddr_ck, ddr_ck_n;
    wire        ddr_cke, ddr_odt, ddr_reset_n;
    wire [1:0]  ddr_dm, ddr_dqs, ddr_dqs_n;
    wire [15:0] ddr_dq;

    zx_top #(.ROMFILE   ("zx48.hex"),
             .COMPACT48 (1'b0),
             .MULTI     (1'b1),        // zx_models + the TR-DOS ROM
             .TRDOS     (1'b1),
             .DIVMMC_EN (1'b0),        // no esxDOS overlay: the 48K ROM runs
             .DBG_STAT  (1'b0),
             .AUTO_NMI  (1'b0)) dut (
        .clk_27     (clk_27),
        .rst_n      (rst_n),
        .tmds_clk_p (tmds_clk_p),
        .tmds_clk_n (tmds_clk_n),
        .tmds_data_p(tmds_data_p),
        .tmds_data_n(tmds_data_n),
        .i2s_bck    (i2s_bck),
        .i2s_ws     (i2s_ws),
        .i2s_din    (i2s_din),
        .pa_en      (pa_en),
        .kbd_row_n  (kbd_row_n),
        .kbd_col_n  (kbd_col_n),
        .ulpi_clk   (1'b0),
        .ulpi_data  (ulpi_data),
        .ulpi_dir   (1'b0),
        .ulpi_nxt   (1'b1),
        .ulpi_stp   (ulpi_stp),
        .ulpi_rst_n (ulpi_rst_n),
        .audio_l    (16'd0),
        .audio_r    (16'd0),
        .sd_clk     (sd_clk),
        .sd_mosi    (sd_mosi),
        .sd_cs      (sd_cs),
        .sd_miso    (1'b1),
        .btn_nmi    (1'b1),
        .dbg_txd    (dbg_txd),
        .user_led   (user_led),
        .ddr_addr   (ddr_addr),
        .ddr_bank   (ddr_bank),
        .ddr_cs     (ddr_cs),
        .ddr_ras    (ddr_ras),
        .ddr_cas    (ddr_cas),
        .ddr_we     (ddr_we),
        .ddr_ck     (ddr_ck),
        .ddr_ck_n   (ddr_ck_n),
        .ddr_cke    (ddr_cke),
        .ddr_odt    (ddr_odt),
        .ddr_reset_n(ddr_reset_n),
        .ddr_dm     (ddr_dm),
        .ddr_dq     (ddr_dq),
        .ddr_dqs    (ddr_dqs),
        .ddr_dqs_n  (ddr_dqs_n)
    );

    // C1 (kept from the old tb_nmi_mask): TRDOS alone must not enable the
    // latch -- a MULTI=0 build has no zx_models and no trdos.hex, so `eff`
    // would mask the FDC ports with no TR-DOS ROM behind it.  Only `enable`
    // is inspected here.
    zx_top #(.MULTI(1'b0), .TRDOS(1'b1)) dut_nomulti (
        .clk_27     (clk_27),
        .rst_n      (rst_n),
        .sd_miso    (1'b1),
        .btn_nmi    (1'b1),
        .kbd_col_n  (5'b11111),
        .ulpi_clk   (1'b0),
        .ulpi_dir   (1'b0),
        .ulpi_nxt   (1'b1),
        .audio_l    (16'd0),
        .audio_r    (16'd0)
    );

    // ------------------------------------------------------------------ patch
    // 48K ROM: reset vector replaced by the tiny program above.  $0066 and
    // every other asserted byte stay the real zx48.hex content.  #1 puts the
    // writes after every $readmemh of the same time step.
    integer i;
    initial begin
        #1;
        // $0000: DI / LD SP,$FF00 / fill $8A63 with 3E 5A 18 00 00
        dut.g_models.memory.g_basic48.basic48.mem[16'h0000] = 8'hF3;   // DI
        dut.g_models.memory.g_basic48.basic48.mem[16'h0001] = 8'h31;   // LD SP,$FF00
        dut.g_models.memory.g_basic48.basic48.mem[16'h0002] = 8'h00;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0003] = 8'hFF;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0004] = 8'h21;   // LD HL,$8A63
        dut.g_models.memory.g_basic48.basic48.mem[16'h0005] = 8'h63;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0006] = 8'h8A;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0007] = 8'h3E;   // LD A,$3E
        dut.g_models.memory.g_basic48.basic48.mem[16'h0008] = 8'h3E;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0009] = 8'h77;   // LD (HL),A
        dut.g_models.memory.g_basic48.basic48.mem[16'h000A] = 8'h23;   // INC HL
        dut.g_models.memory.g_basic48.basic48.mem[16'h000B] = 8'h3E;   // LD A,$5A
        dut.g_models.memory.g_basic48.basic48.mem[16'h000C] = 8'h5A;
        dut.g_models.memory.g_basic48.basic48.mem[16'h000D] = 8'h77;   // LD (HL),A
        dut.g_models.memory.g_basic48.basic48.mem[16'h000E] = 8'h23;   // INC HL
        dut.g_models.memory.g_basic48.basic48.mem[16'h000F] = 8'h3E;   // LD A,$18
        dut.g_models.memory.g_basic48.basic48.mem[16'h0010] = 8'h18;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0011] = 8'h77;   // LD (HL),A
        dut.g_models.memory.g_basic48.basic48.mem[16'h0012] = 8'h23;   // INC HL
        dut.g_models.memory.g_basic48.basic48.mem[16'h0013] = 8'hAF;   // XOR A
        dut.g_models.memory.g_basic48.basic48.mem[16'h0014] = 8'h77;   // LD (HL),A
        dut.g_models.memory.g_basic48.basic48.mem[16'h0015] = 8'h23;   // INC HL
        dut.g_models.memory.g_basic48.basic48.mem[16'h0016] = 8'h77;   // LD (HL),A
        dut.g_models.memory.g_basic48.basic48.mem[16'h0017] = 8'h06;   // LD B,$00
        dut.g_models.memory.g_basic48.basic48.mem[16'h0018] = 8'h00;
        dut.g_models.memory.g_basic48.basic48.mem[16'h0019] = 8'h10;   // DJNZ $0019
        dut.g_models.memory.g_basic48.basic48.mem[16'h001A] = 8'hFE;
        dut.g_models.memory.g_basic48.basic48.mem[16'h001B] = 8'hCD;   // CALL $3D00
        dut.g_models.memory.g_basic48.basic48.mem[16'h001C] = 8'h00;
        dut.g_models.memory.g_basic48.basic48.mem[16'h001D] = 8'h3D;
        dut.g_models.memory.g_basic48.basic48.mem[16'h001E] = 8'h18;   // JR $001E
        dut.g_models.memory.g_basic48.basic48.mem[16'h001F] = 8'hFE;

        // Screen halves are BSRAM content, uninitialised in simulation.  Zero
        // them (the handler's NOP slide runs through $5CDD-$5FFF) and mark
        // $5CB0 non-zero so the 48K ROM NMI path takes its RETN branch
        // ($0068: LD HL,($5CB0); JR NZ at $006D reads the low byte first).
        for (i = 0; i < 8192; i = i + 1) begin
            dut.g_models.memory.screens[0].mem[i] = 8'h00;
            dut.g_models.memory.screens[1].mem[i] = 8'h00;
        end
        dut.g_models.memory.screens[0].mem[13'h1CB0] = 8'h40;   // ($5CB0)=$0040
        // $5CDD-$5CE1 (the LDIR destination) must NOT be zero: with a zeroed
        // screen a 3-byte copy leaves the same $00 and the $5CE1 data check
        // could not tell a full 5-byte copy from a short one.  $FF garbage
        // makes every byte the handler fails to copy visible.  The screen BSRAM
        // is indexed by addr[12:0], so $5CDD -> 13'h1CDD.
        for (i = 13'h1CDD; i <= 13'h1CE1; i = i + 1)
            dut.g_models.memory.screens[0].mem[i] = 8'hFF;
        // Restart pad: after the handler's JP $5CDD the copied pattern runs
        // (LD A,$5A / JR $+0), then a NOP slide through the zeroed screen.
        // `JP $0000` at $5D00 sends the CPU back to the patched program, so
        // every phase gets its own clean TR-DOS entry instead of one window
        // with nested presses.  It is fixture content, not asserted data (the
        // trace checks only $5CE2, the first NOP after the copy).
        dut.g_models.memory.screens[0].mem[13'h1D00] = 8'hC3;   // JP $0000
        dut.g_models.memory.screens[0].mem[13'h1D01] = 8'h00;
        dut.g_models.memory.screens[0].mem[13'h1D02] = 8'h00;
    end

    // --------------------------------------------------------------- M1 trace
    // Recorded where the CPU latches the byte, not on a clk7 edge: `opcode_accept`
    // is the adapter's qualified accept pulse (rise && mcycle[0] && tstate2 &&
    // wait_q && !mreq_n && !rd_n, rtl/cpu/tv80n_sync.v:73) -- the same edge on
    // which the core samples its dinst port -- and `dut.di` is that port's
    // input net (rtl/zx_top.v:394).  The old sampler read mem_q on a clk7 edge,
    // which during /WAIT can take the intermediate byte instead of the byte the
    // CPU accepts.  The monitor has to run in video_clk: opcode_accept lives in
    // that domain (clk7 is a video_clk register, its edge is 2-3 video_clk
    // earlier), so a clk7-edge monitor sees opcode_accept and di too early.
    // `tr_o[]` keeps the byte of the operand read that follows a fetch, so the
    // immediate of LD A,$5A (not an M1 fetch) is visible too.
    localparam integer TR = 3072;
    reg [15:0] tr_a [0:TR-1];
    reg [7:0]  tr_d [0:TR-1];
    reg [7:0]  tr_o [0:TR-1];      // operand byte read after the fetch
    reg        tr_e [0:TR-1];      // trdos_eff when the opcode was accepted
    integer    tn    = 0;

    integer    n0066 = 0;
    integer    i0066 [0:7];
    reg        seen_loop = 1'b0;       // the DJNZ loop at $0019
    reg        seen_exit = 1'b0;       // trdos_eff 1 -> 0
    reg        eff_d     = 1'b0;
    integer    exit_tn   = -1;         // trace index of the fetch that dropped
    reg [15:0] drop_a    = 16'hFFFF;   // address on the bus at the drop
    integer    exit_tn2  = -1;         // the same for the second drop (phase 2b)
    reg [15:0] drop_a2   = 16'hFFFF;
    integer    n_call    = 0;          // CALL $3D00 fetches seen
    integer    n_3d00    = 0;          // $3D00 entry fetches seen
    integer    n_drop    = 0;          // trdos_eff falling edges seen

    // Sample the CPU-facing /NMI and the overlay in video_clk. The transient
    // arming=1/on=0 can end before opcode_accept records the $3D00 fetch.
    reg        b2b_arm    = 1'b0;      // 2b press issued
    reg        b2b_closed = 1'b0;      // /NMI low before entry
    reg        b2b_overlap = 1'b0;     // /NMI low during arming-only entry
    reg        b2b_on     = 1'b0;      // registered window reached after entry
    reg        b2b_vector_on;
    always @(posedge dut.video_clk) begin
        if (b2b_arm) begin
            if (!dut.nmi_n_cpu && !dut.trdos_eff && n_3d00 == 1)
                b2b_closed <= 1'b1;
            if (!dut.nmi_n_cpu && dut.addr == 16'h3D00 &&
                dut.u_trdos_ovl.arming && !dut.u_trdos_ovl.on)
                b2b_overlap <= 1'b1;
            if (dut.u_trdos_ovl.on)
                b2b_on <= 1'b1;
            if (dut.opcode_accept && dut.addr == 16'h0066)
                b2b_vector_on <= dut.u_trdos_ovl.on;
        end
    end

    integer    pend_i  = 0;            // index of the last accepted fetch
    reg [15:0] op_a    = 16'h0000;
    reg        op_pend = 1'b0;

    always @(posedge dut.video_clk) begin
        eff_d <= dut.trdos_eff;
        // The latch drops on the M1 fetch whose address leaves $0000-$3FFF
        // (rtl/trdos_ovl.v:90).  `tn` is still that fetch's index: it is
        // incremented only when the fetch is accepted, a few video_clk later.
        // So exit_tn/drop_a tie the falling edge to one trace record.  The
        // bench runs the ROM program more than once (the copied pattern ends
        // with a restart pad, see the fixture), so the first and the second
        // drop are stored separately.
        if (eff_d && !dut.trdos_eff) begin
            seen_exit <= 1'b1;
            n_drop    <= n_drop + 1;
            if (!seen_exit) begin
                exit_tn   <= tn;
                drop_a    <= dut.addr;
            end else begin
                exit_tn2  <= tn;
                drop_a2   <= dut.addr;
            end
        end
        if (dut.opcode_accept) begin
            if (tn < TR) begin
                tr_a[tn] <= dut.addr;
                tr_d[tn] <= dut.di;
                tr_e[tn] <= dut.trdos_eff;
            end
            if (tn < 40)
                $display("  %0t: M1=%04h data=%02h trdos=%b", $time, dut.addr,
                         dut.di, dut.trdos_eff);
            if (dut.addr == 16'h0066 && n0066 < 8) begin
                i0066[n0066] = tn;
                n0066 = n0066 + 1;
            end
            if (dut.addr == 16'h0019) seen_loop <= 1'b1;
            if (dut.addr == 16'h001B) begin
                n_call    = n_call + 1;
            end
            if (dut.addr == 16'h3D00) begin
                n_3d00    <= n_3d00 + 1;
            end
            pend_i  <= tn;
            op_a    <= dut.addr + 16'd1;
            op_pend <= 1'b1;
            tn      <= tn + 1;
        end else if (op_pend && dut.u_cpu.rise && dut.u_cpu.wait_q &&
                     dut.tstate2 && !dut.nMREQ && dut.m1_n && !dut.nRD &&
                     dut.addr == op_a) begin
            // The adapter latches di into di_reg exactly at rise && tstate[2]
            // && wait_q (rtl/cpu/tv80n_sync.v:131-134); /MREQ and /RD select a
            // memory read, m1_n a non-M1 (operand) cycle.  One sample is
            // enough: the byte is stable for the whole read.
            if (pend_i < TR) tr_o[pend_i] <= dut.di;
            op_pend <= 1'b0;
        end
    end

    // ------------------------------------------------------------- checks
    integer errs = 0;

    task check(input cond, input [8*92-1:0] msg);
        begin
            if (cond !== 1'b1) begin
                errs = errs + 1;
                $display("FAIL: %0s (t=%0t)", msg, $time);
            end
        end
    endtask

    task dump_from(input integer first, input integer cnt);
        integer k;
        begin
            for (k = 0; k < cnt && first + k < tn; k = k + 1)
                $display("  [%0d] M1=%04h data=%02h trdos=%b", first + k,
                         tr_a[first+k], tr_d[first+k], tr_e[first+k]);
        end
    endtask

    function integer find_from(input integer start, input [15:0] a);
        integer k;
        begin
            find_from = -1;
            for (k = start; k < tn && find_from < 0; k = k + 1)
                if (tr_a[k] == a) find_from = k;
        end
    endfunction

    // Checks shared by every window exit (phase 2 and 2b): the latch must fall
    // on the M1 fetch that leaves $0000-$3FFF ($5CDD here) and the 5 copied
    // bytes must execute.  The destination was pre-filled with $FF, so the data
    // checks only pass if all five bytes were copied: a 3-byte LDIR would run
    // JR with operand $FF (target $5CE0 = RST 38), a 4-byte one would fetch
    // $FF at $5CE1. $5CE2 is outside the copy; only PC progression is checked there.
    task check_drop(input integer et, input [15:0] da);
        begin
            check(da === 16'h5CDD,
                  "the window dropped on a fetch other than $5CDD");
            check(tr_a[et] === 16'h5CDD,
                  "the trace record at the drop is not the $5CDD fetch");
            check(tr_e[et] === 1'b0,
                  "the $5CDD fetch is still marked as inside the window");
            check(tr_d[et] === 8'h3E,
                  "the $5CDD byte is not the copied LD A,$5A ($3E)");
            check(tr_o[et] === 8'h5A,
                  "the operand read after $5CDD is not $5A");
            check(tr_a[et+1] === 16'h5CDF && tr_d[et+1] === 8'h18 &&
                  tr_o[et+1] === 8'h00,
                  "the copied JR is not 18 00 at $5CDF/$5CE0");
            check(tr_a[et+2] === 16'h5CE1 && tr_d[et+2] === 8'h00,
                  "the 5th copied byte is not $00 at $5CE1");
            check(tr_a[et+3] === 16'h5CE2,
                  "the copied NOP slide does not continue at $5CE2");
        end
    endtask

    // F12 from the USB keyboard path.  f12_usb is the HID report slot in the
    // USB clock domain (usb_clk12) -- the last signal before the clk7
    // synchronizer (f12_ff) that feeds the block under test.  The dock button
    // (btn_nmi) would need its 20 ms debounce, i.e. 70000 clk7, which is 0.4 s
    // of simulated time for three presses.
    task press_f12;
        begin
            @(negedge dut.clk7);
            force dut.f12_usb = 1'b1;
            repeat (3) @(negedge dut.clk7);
            force dut.f12_usb = 1'b0;
            @(negedge dut.clk7);
        end
    endtask

    task wait_flag(input integer which, input integer maxc, output ok);
        integer n;
        begin
            ok = 1'b0;
            for (n = 0; n < maxc && !ok; n = n + 1) begin
                @(posedge dut.clk7);
                case (which)
                0: ok = seen_loop;
                1: ok = (n0066 >= 1);
                2: ok = (n_3d00 >= 1);
                3: ok = (n0066 >= 2);
                4: ok = (n_drop >= 1);
                5: ok = (n0066 >= 3);
                6: ok = (n_call >= 2);
                7: ok = (n0066 >= 4);
                8: ok = (n_drop >= 2);
                default: ok = 1'b1;
                endcase
            end
        end
    endtask

    integer ok, i1, i2, i3, ib, k, fill_b;
    reg [15:0] a0;
    reg [7:0]  d0;

    initial begin
        // ---- wait for the CPU to be released and to run the DJNZ loop
        wait_flag(0, 4000000, ok);
        check(ok, "the patched ROM program never reached $0019 (CPU not released)");

        // ------------------------------------------------ 1. NMI in the 48K ROM
        press_f12;
        wait_flag(1, 20000, ok);
        check(ok, "phase 1: the NMI was not taken in the 48K ROM");
        // wait until the handler has run to its RETN (it is a few fetches
        // ahead of the $0066 fetch: PUSH AF/PUSH HL/LD HL/.../RETN)
        for (k = 0; k < 400 && find_from(i0066[0], 16'h0073) < 0; k = k + 1)
            @(posedge dut.clk7);
        i1 = i0066[0];
        $display("phase 1: $0066 at trace index %0d", i1);
        dump_from(i1, 6);
        check(tr_a[i1] === 16'h0066, "phase 1: trace index is not $0066");
        check(tr_d[i1] === 8'hF5, "phase 1: $0066 is not the 48K ROM push af ($F5)");
        check(tr_e[i1] === 1'b0, "phase 1: trdos_eff was high before the entry");
        check(find_from(i1, 16'h0072) > 0 && tr_d[find_from(i1, 16'h0072)] === 8'hED,
              "phase 1: the 48K ROM NMI handler did not reach RETN (ED at $0072)");
        check(find_from(i1, 16'h0073) > 0 && tr_d[find_from(i1, 16'h0073)] === 8'h45,
              "phase 1: the 48K ROM NMI handler did not reach RETN (45 at $0073)");

        // ------------------------------------ 2. NMI while TR-DOS owns $0000-$3FFF
        wait_flag(2, 200000, ok);
        check(ok, "phase 2: the CPU never fetched $3D00 (no TR-DOS entry)");
        // a few fetches into the TR-DOS entry code, so the press is not on the
        // entry fetch itself but on the fetches that follow it
        repeat (8) @(posedge dut.clk7);
        check(dut.trdos_eff === 1'b1, "phase 2: the window is not up after $3D00");
        press_f12;
        wait_flag(3, 20000, ok);
        check(ok, "phase 2: /NMI during TR-DOS was not delivered");
        // let the CPU work through the vector and a few handler opcodes before
        // the trace is inspected (the NMI acknowledge alone is ~11 T-states)
        repeat (80) @(posedge dut.clk7);
        i2 = i0066[1];
        $display("phase 2: $0066 at trace index %0d", i2);
        check(tr_a[i2] === 16'h0066, "phase 2: trace index is not $0066");
        check(tr_d[i2] === 8'hC3, "phase 2: $0066 is not the TR-DOS JP ($C3)");
        check(tr_e[i2] === 1'b1, "phase 2: the fetch of $0066 was not made in the window");
        if (find_from(i2, 16'h2A56) > 0) begin
            k = find_from(i2, 16'h2A56);
            check(tr_d[k] === 8'hC3, "phase 2: $2A56 is not the second JP ($C3)");
            $display("phase 2: $2A56 at trace index %0d", k);
        end else
            check(1'b0, "phase 2: the TR-DOS handler never reached $2A56");
        $display("phase 2: M1 fetches after the NMI");
        dump_from(i2, 12);
        // the machine must keep running: the 10 fetches after $0066 must not
        // all be the same address (the old failure mode: PC parked)
        a0 = tr_a[i2 + 1];
        check(!(tr_a[i2+2] === a0 && tr_a[i2+3] === a0 && tr_a[i2+4] === a0 &&
                tr_a[i2+5] === a0 && tr_a[i2+6] === a0 && tr_a[i2+7] === a0),
              "phase 2: PC is parked after the NMI");

        // ------------------------------ 3. the window closes on the exit fetch
        wait_flag(4, 200000, ok);
        check(ok, "phase 2: the TR-DOS window never closed (no fetch outside $3FFF)");
        // the trace record of the drop is written a few video_clk later (it is
        // stored at the fetch's opcode_accept), and the copied pattern plus the
        // first NOP after it run a few fetches after that -- wait for both.
        // `tn` counts stored records, so record [exit_tn+3] needs tn >= +4.
        repeat (4) @(posedge dut.clk7);
        for (k = 0; k < 400 && (exit_tn < 0 || tn < exit_tn + 4); k = k + 1)
            @(posedge dut.clk7);
        $display("phase 2 exit: trdos_eff fell on M1=$%04h, trace index %0d (tn=%0d)",
                 drop_a, exit_tn, tn);
        dump_from(exit_tn > 30 ? exit_tn - 30 : 0, 34);
        check(exit_tn >= 0, "phase 2: the trdos_eff falling edge was not seen");
        check(tn >= exit_tn + 4, "phase 2: the copied pattern was not executed");
        if (exit_tn >= 0) begin
            $display("phase 2 exit: $5CDD..$5CE1 = %02h %02h %02h %02h %02h (over $FF fill)",
                     tr_d[exit_tn], tr_o[exit_tn], tr_d[exit_tn+1],
                     tr_o[exit_tn+1], tr_d[exit_tn+2]);
            check_drop(exit_tn, drop_a);
        end
        check(dut.trdos_eff === 1'b0, "phase 2: trdos_eff did not fall after the exit");

        // ------------------------------------------ 4. NMI after TR-DOS again
        repeat (4) @(posedge dut.clk7);
        press_f12;
        wait_flag(5, 20000, ok);
        check(ok, "phase 3: the NMI after TR-DOS was not delivered");
        // the trace entry is stored at the accept that also fills i0066[];
        // a few clk7 so the dump below sees it
        repeat (8) @(posedge dut.clk7);
        i3 = i0066[2];
        $display("phase 3: $0066 at trace index %0d", i3);
        dump_from(i3, 6);
        check(tr_d[i3] === 8'hF5, "phase 3: $0066 is not the 48K ROM push af ($F5)");
        check(tr_e[i3] === 1'b0, "phase 3: trdos_eff was still high after the exit");

        // ------------- 2b. NMI pressed BEFORE an entry fetch, on a clean run
        // The window of phase 2 ended at $5CDD, the copied pattern slid to the
        // restart pad (JP $0000 at $5D00) and the patched program runs again.
        // This time the press is sent on the CALL $3D00 opcode fetch ($001B),
        // i.e. while the window is still down (arming=0, on=0), so the request
        // can be observed before entry. TV80 latches /NMI and services it at
        // an instruction boundary; monitor the pulse separately from $0066.
        // The rest is the same consistency rule as phase 2: the handler must
        // run, the machine must not hang, the window must close on $5CDD with
        // the copied pattern.
        wait_flag(6, 2000000, ok);
        check(ok, "phase 2b: the CALL $3D00 of the second entry was never seen");
        if (!ok) begin
            $display("NMI-TRDOS FAILED (%0d)", errs);
            $finish;
        end
        // Refill after phase 2 so stale copied zeros cannot mask a short copy.
        for (fill_b = 13'h1CDD; fill_b <= 13'h1CE1; fill_b = fill_b + 1)
            dut.g_models.memory.screens[0].mem[fill_b] = 8'hFF;
        b2b_arm = 1'b1;
        press_f12;
        check(n_3d00 == 1,
              "phase 2b: the entry fetch was accepted during the press (too late)");
        wait_flag(7, 20000, ok);
        check(ok, "phase 2b: the NMI on the entry fetch was not delivered");
        if (!ok) begin
            $display("NMI-TRDOS FAILED (%0d)", errs);
            $finish;
        end
        repeat (80) @(posedge dut.clk7);
        ib = i0066[3];
        $display("phase 2b: $0066 at trace index %0d, trdos_eff=%b, previous fetch %04h trdos=%b",
                 ib, tr_e[ib], tr_a[ib-1], tr_e[ib-1]);
        $display("phase 2b: /NMI low before entry=%b, during arming=1/on=0=%b; on at $0066=%b",
                 b2b_closed, b2b_overlap, b2b_vector_on);
        dump_from(ib > 6 ? ib - 6 : 0, 14);
        check(b2b_closed,
              "phase 2b: /NMI was not armed while the window was down (request gated?)");
        check(tr_a[ib] === 16'h0066, "phase 2b: trace index is not $0066");
        if (tr_e[ib] === 1'b1) begin
            // the branch this model takes: the TR-DOS handler owns $0066
            check(ib > 0 && tr_a[ib-1] === 16'h3D00 && tr_e[ib-1] === 1'b1,
                  "phase 2b: the TR-DOS vector did not follow the entry fetch");
            check(tr_d[ib] === 8'hC3, "phase 2b: $0066 in the window is not $C3");
            k = find_from(ib, 16'h2A56);
            check(k > 0 && tr_d[k] === 8'hC3,
                  "phase 2b: the TR-DOS handler never reached $2A56 ($C3)");
        end else begin
            check(tr_d[ib] === 8'hF5,
                  "phase 2b: $0066 before the entry is not the 48K push af ($F5)");
            k = find_from(ib, 16'h0073);
            check(k > ib && tr_d[k-1] === 8'hED && tr_d[k] === 8'h45,
                  "phase 2b: the 48K handler did not reach RETN");
        end
        // no hang at the boundary: the trace continues and PC moves
        for (k = 0; k < 400 && tn < ib + 5; k = k + 1)
            @(posedge dut.clk7);
        check(tn >= ib + 5, "phase 2b: the trace stopped after $0066 (PC parked)");
        a0 = tr_a[ib + 1];
        check(!(tr_a[ib+2] === a0 && tr_a[ib+3] === a0 && tr_a[ib+4] === a0),
              "phase 2b: PC is parked after the entry-boundary NMI");
        // the window closes on the handler's JP $5CDD, exactly as in phase 2
        wait_flag(8, 400000, ok);
        check(ok, "phase 2b: the window never closed after the boundary NMI");
        check(n_3d00 == 2 && b2b_on,
              "phase 2b: $3D00 did not latch the second TR-DOS entry");
        b2b_arm = 1'b0;
        for (k = 0; k < 400 && (exit_tn2 < 0 || tn < exit_tn2 + 4); k = k + 1)
            @(posedge dut.clk7);
        check(exit_tn2 > ib && tn >= exit_tn2 + 4,
              "phase 2b: no completed exit trace after the NMI");
        $display("phase 2b exit: trdos_eff fell on M1=$%04h, trace index %0d (tn=%0d)",
                 drop_a2, exit_tn2, tn);
        dump_from(exit_tn2 > 12 ? exit_tn2 - 12 : 0, 18);
        if (exit_tn2 >= 0) begin
            $display("phase 2b exit: $5CDD..$5CE1 = %02h %02h %02h %02h %02h (over $FF fill)",
                     tr_d[exit_tn2], tr_o[exit_tn2], tr_d[exit_tn2+1],
                     tr_o[exit_tn2+1], tr_d[exit_tn2+2]);
            check_drop(exit_tn2, drop_a2);
        end
        check(dut.trdos_eff === 1'b0, "phase 2b: trdos_eff is high after the exit");

        // ------------------------------------------------ C1: enable gate
        check(dut.u_trdos_ovl.enable === 1'b1,
              "TRDOS=1 MULTI=1: the latch is disabled");
        check(dut_nomulti.u_trdos_ovl.enable === 1'b0,
              "TRDOS=1 MULTI=0: the latch is still enabled");

        if (errs == 0) $display("NMI-TRDOS PASS");
        else           $display("NMI-TRDOS FAILED (%0d)", errs);
        $finish;
    end

    initial begin
        #4000000000;                  // 4 s watchdog
        $display("NMI-TRDOS FAILED: timeout");
        $finish;
    end

endmodule
