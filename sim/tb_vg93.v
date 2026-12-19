// ============================================================================
//  tb_vg93.v -- unit test for rtl/vg93.v (synthetic VG93, read-only)
// ----------------------------------------------------------------------------
//  Everything here follows the two things the controller has to satisfy:
//  the TR-DOS 6.05E I/O sequences (refb/tang9k-speccy/rom/src/trdos.rom) and the
//  work order (doc/VG93.md).  The sector image is an 80 x 2 x 16 model inside the
//  bench, served through the same abstract byte stream the DDR3 reader will
//  drive, so the RTL is tested without a disk, a DDR3 model or a Z80.
//
//  Checks:
//    1  backend model itself (identity of the implemented layout);
//    2  $3F/$5F/$7F/$1F/$FF registers, restore, seek *through the data
//       register*, step in/out, Track 0, Seek Error at track 80;
//    3  Read Sector, side 0 and side 1, cylinders 0/1, sectors 1/16, byte for
//       byte against the model, and command bit 3 must not select the side;
//    4  level vs edge: io_rd held 20 clocks returns exactly one byte;
//    5  status invariant (status & $7F) == 0 after a good read, Busy=1 up to
//       the last byte;
//    6  Read Address: 6 bytes, value for value;
//    7  Force Interrupt in the middle of a transfer, then the ROM's
//       `DB 1F / E6 01` check;
//    8  Write Sector / Write Track -> Write Protect, Busy=0, INTRQ=1, image
//       unchanged;
//    9  Not Ready: disk_valid=0, ddr_ok=0, and another drive number;
//   10  INDEX moves status bit 1 in Type I status (fast counter parameter);
//   11  sec_err ends the command with RNF + INTRQ (no hang);
//   12  system-register reset ($FF with d[2]=0) clears registers and status;
//   13  cancellation before sec_ok and immediate retry on another LBA;
//   14  reject invalid CHS before sec_req, read the last legal LBA.
//
//  Icarus: `$finish` ignores its argument, so a failure leaves through
//  `$fatal(1, ...)` to get a non-zero exit code for sim/run_suite.ps1.
// ============================================================================
`timescale 1ns/1ps

module tb_vg93;

    localparam [1:0]  DRV       = 2'd0;
    localparam [21:0] FAST_IDX  = 22'd8;      // ~9 clk per INDEX half period

    // ------------------------------------------------------------- clock/reset
    reg clk   = 1'b0;
    reg rst_n = 1'b0;

    always #40 clk = ~clk;                    // 80 ns period (video_clk ballpark)

    // --------------------------------------------------------------- DUT ports
    reg         io_rd = 1'b0;
    reg         io_wr = 1'b0;
    reg         sel   = 1'b0;
    reg  [7:0]  port  = 8'h1F;
    reg  [7:0]  din   = 8'h00;
    wire [7:0]  dout;

    reg         disk_valid = 1'b1;
    reg         ddr_ok     = 1'b1;

    wire        sec_req, sec_act;
    wire [11:0] sec_lba;
    wire        sec_ack;
    reg  [7:0]  sec_data  = 8'h00;
    reg         sec_valid = 1'b0;
    reg         sec_ok    = 1'b0;
    reg         sec_err   = 1'b0;

    wire        drq, intrq, busy, xfer_active;

    vg93 #(
        .DISK_DRIVE (DRV),
        .INDEX_DIV  (FAST_IDX)
    ) dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .io_rd       (io_rd),
        .io_wr       (io_wr),
        .sel         (sel),
        .port        (port),
        .din         (din),
        .dout        (dout),
        .disk_valid  (disk_valid),
        .ddr_ok      (ddr_ok),
        .sec_req     (sec_req),
        .sec_act     (sec_act),
        .sec_lba     (sec_lba),
        .sec_ok      (sec_ok),
        .sec_err     (sec_err),
        .sec_ack     (sec_ack),
        .sec_data    (sec_data),
        .sec_valid   (sec_valid),
        .drq         (drq),
        .intrq       (intrq),
        .busy        (busy),
        .xfer_active (xfer_active)
    );

    // ---------------------------------------------------------------- counters
    integer errs = 0;

    task chk;
        input cond;
        input [8*96-1:0] name;
        begin
            if (cond) begin
                $display("PASS: %0s", name);
            end else begin
                errs = errs + 1;
                $display("FAIL: %0s (t=%0t)", name, $time);
            end
        end
    endtask

    // ------------------------------------------------------- disk image model
    // 80 cylinders x 2 sides x 16 sectors x 256 bytes.
    function [7:0] mbyte;
        input integer cyl;       // 0..79
        input integer side;      // 0..1
        input integer sec;       // 1..16
        input integer idx;       // 0..255
        begin
            mbyte = (cyl * 11 + (side ? 90 : 0) + sec * 7 + idx * 3 + 33) % 256;
        end
    endfunction

    // LBA -> (cyl, side, sec), the .TRD layout: cyl*32 + side*16 + sector-1
    function [7:0] be_byte;
        input integer lba;
        input integer i;
        integer c, r;
        begin
            c = lba / 32;
            r = lba % 32;
            be_byte = mbyte(c, (r >= 16) ? 1 : 0, (r % 16) + 1, i);
        end
    endfunction

    // ------------------------------------------------------------ backend model
    // sec_req -> (delay) -> sec_ok -> bytes on sec_valid/sec_data, pulled by
    // sec_ack.  Exactly the contract in the module header: a byte is only
    // replaced after it was acknowledged, so the DUT cannot overrun anything,
    // and dropping sec_act cancels both pending requests and held bytes.
    reg  [11:0] be_lba   = 12'd0;
    reg  [8:0]  be_i     = 9'd0;
    integer     be_st    = 0;         // 0 idle, 1 wait, 2 stream
    integer     be_dly   = 0;
    reg  [7:0]  be_dly_set = 8'd2;
    reg         be_bad   = 1'b0;
    reg         be_err_inject = 1'b0; // bench-only: make the next sector fail
    integer     req_cycles = 0;
    always @(posedge clk) begin
        if (sec_req !== 1'b0) req_cycles = req_cycles + 1;
        if (rst_n && (sec_act !== (xfer_active && dut.cmd_type == 2'd1) ||
                      (sec_ack && (!sec_act || !sec_valid))))
            $fatal(1, "invalid sector activity or byte handshake");
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            be_st <= 0; be_lba <= 12'd0; be_i <= 9'd0; be_dly <= 0;
            be_bad <= 1'b0;
            sec_ok <= 1'b0; sec_valid <= 1'b0; sec_err <= 1'b0;
            sec_data <= 8'h00;
        end else if (!sec_act) begin
            be_st <= 0; sec_ok <= 1'b0; sec_valid <= 1'b0; sec_err <= 1'b0;
        end else begin
            sec_ok  <= 1'b0;
            sec_err <= 1'b0;
            if (be_st == 0) begin
                if (sec_req && !sec_err) begin
                    be_lba <= sec_lba;
                    be_bad <= be_err_inject | (sec_lba >= 12'd2560);
                    be_i   <= 9'd0;
                    be_dly <= be_dly_set;
                    be_st  <= 1;
                end
            end else if (be_st == 1) begin
                if (be_dly == 0) begin
                    if (be_bad) begin
                        sec_err <= 1'b1;
                        be_st   <= 0;
                    end else begin
                        sec_ok <= 1'b1;
                        be_i   <= 9'd0;
                        be_st  <= 2;
                    end
                end else begin
                    be_dly <= be_dly - 1;
                end
            end else begin
                if (!sec_valid) begin
                    sec_data  <= be_byte(be_lba, be_i);
                    sec_valid <= 1'b1;
                end else if (sec_ack) begin
                    if (be_i == 9'd255) begin
                        sec_valid <= 1'b0;
                        be_st     <= 0;
                    end else begin
                        be_i      <= be_i + 9'd1;
                        sec_data  <= be_byte(be_lba, be_i + 9'd1);
                        sec_valid <= 1'b1;
                    end
                end
            end
        end
    end

    // ------------------------------------------------------------- bus helpers
    // One OUT.  io_wr is a level in the real machine (~29 clk), the module
    // strobes on its rising edge, so two clocks here are already more than the
    // RTL needs; test 4 covers the long-level case on the read side.
    task wr;
        input [7:0] p;
        input [7:0] v;
        begin
            @(negedge clk);
            sel = 1'b1; port = p; din = v; io_wr = 1'b1;
            @(negedge clk);
            io_wr = 1'b0; sel = 1'b0;
            @(negedge clk);
        end
    endtask

    // Sample late like TV80. Check every held $7F cycle, including Read Address.
    task rd_hold;
        input  [7:0] p;
        input  integer n;
        output [7:0] v;
        integer k;
        reg [7:0] first;
        begin
            @(negedge clk);
            sel = 1'b1; port = p; io_rd = 1'b1;
            #1;
            first = dout;
            for (k = 0; k < n; k = k + 1) begin
                @(negedge clk);
                if (p == 8'h7F && (dout !== first || sec_ack !== 1'b0 || drq !== 1'b0))
                    $fatal(1, "$7F changed while held: first=%h now=%h cycle=%0d", first, dout, k);
            end
            v = dout;
            io_rd = 1'b0; sel = 1'b0;
            @(negedge clk);
        end
    endtask

    task rd;
        input [7:0] p;
        output [7:0] v;
        begin
            rd_hold(p, (p == 8'h7F) ? 12 : 2, v);
        end
    endtask

    reg idle_ok = 1'b0;

    task wait_idle;
        input integer maxc;
        integer i;
        begin
            idle_ok = 1'b0;
            for (i = 0; i < maxc && !idle_ok; i = i + 1) begin
                @(negedge clk);
                if (!busy) idle_ok = 1'b1;
            end
        end
    endtask

    // --------------------------------------------------------------- buffers
    reg  [7:0] rbuf [0:255];
    reg  [7:0] refb [0:255];

    integer mism = 0;
    integer hold_used = 0;        // proves test 4 really took the held path

    task cmp_buf;
        input integer cyl;
        input integer side;
        input integer sec;
        input integer n;
        integer i;
        begin
            mism = 0;
            for (i = 0; i < n; i = i + 1) begin
                if (rbuf[i] !== mbyte(cyl, side, sec, i)) begin
                    if (mism < 4)
                        $display("      byte %0d: got %02x want %02x", i, rbuf[i],
                                 mbyte(cyl, side, sec, i));
                    mism = mism + 1;
                end
            end
        end
    endtask

    task cmp_ref;
        input integer n;
        integer i;
        begin
            mism = 0;
            for (i = 0; i < n; i = i + 1)
                if (rbuf[i] !== refb[i]) begin
                    if (mism < 4)
                        $display("      byte %0d: got %02x want %02x", i, rbuf[i], refb[i]);
                    mism = mism + 1;
                end
        end
    endtask

    // Seek through the data register -- the only way TR-DOS moves the head
    // ($2F50 `D3 7F`, $2F55 `3E 18 / D3 1F`).
    task seek_to;
        input integer cyl;
        begin
            wr(8'h7F, cyl);
            wr(8'h1F, 8'h18);
            wait_idle(200);
        end
    endtask

    // Full Read Sector, collected exactly like the ROM's loop $3FE5-$3FF0:
    // poll $FF, leave on bit 7 (INTRQ), INI on bit 6 (DRQ).  `hold_at` >= 0
    // makes byte number `hold_at` be taken with a 20-clock io_rd level.
    task collect_sector;
        input integer cyl;
        input integer side;
        input integer sec;
        input integer hold_at;
        integer i, k, done;
        reg [7:0] v;
        begin
            k = 0; done = 0;
            for (i = 0; i < 4000 && !done; i = i + 1) begin
                rd(8'hFF, v);
                if (v[7]) begin
                    done = 1;
                end else if (v[6]) begin
                    if (k == hold_at) begin
                        rd_hold(8'h7F, 20, v);
                        hold_used = hold_used + 1;
                    end
                    else              rd(8'h7F, v);
                    if (k < 256) rbuf[k] = v;
                    k = k + 1;
                end
            end
            mism = 0;
            if (k != 256 || !done || busy !== 1'b0 || sec_act !== 1'b0 ||
                be_lba !== (cyl * 32 + side * 16 + sec - 1)) begin
                $display("      collected %0d bytes, done=%d LBA=%d", k, done, be_lba);
                mism = -1;
            end
            if (mism == 0) cmp_buf(cyl, side, sec, 256);
        end
    endtask

    task read_sector;
        input integer cyl, side, sec;
        input [7:0] cmd;
        input integer hold_at;
        begin
            seek_to(cyl);
            wr(8'h5F, sec);
            wr(8'hFF, side ? 8'h2C : 8'h3C);
            wr(8'h1F, cmd);
            collect_sector(cyl, side, sec, hold_at);
        end
    endtask

    task reject_chs;
        input integer cyl, sec;
        integer prior_reqs;
        reg [7:0] status;
        reg rejected;
        begin
            seek_to(cyl);
            rd(8'h1F, status); // clear Seek INTRQ
            wr(8'h5F, sec);
            prior_reqs = req_cycles;
            wr(8'h1F, 8'h80);
            rejected = {intrq, busy, drq, sec_act, xfer_active} === 5'b10000;
            rd(8'h1F, status);
            $display("      cylinder=%0d sector=%0d", cyl, sec);
            chk(rejected && status === 8'h10 && req_cycles == prior_reqs,
                "14 invalid CHS: RNF + INTRQ without a backend request");
        end
    endtask

    // -------------------------------------------------------------- main test
    integer i, k, n;
    integer got;
    reg [7:0] v, w;
    reg [7:0] v0, v1;
    integer seen0, seen1;

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // ---------------------------------------------------------- 0. reset
        rd(8'h1F, v);
        chk(busy === 1'b0 && drq === 1'b0 && intrq === 1'b0 && sec_req === 1'b0 &&
            v[7] === 1'b0 && v[0] === 1'b0,
            "0  reset: Busy/DRQ/INTRQ low, status calm");

        // ------------------------------------------------ 1. image model check
        chk(be_byte(12'd0,   0) === mbyte(0, 0, 1,  0) &&
            be_byte(12'd15,  255) === mbyte(0, 0, 16, 255) &&
            be_byte(12'd16,  0) === mbyte(0, 1, 1,  0) &&
            be_byte(12'd32,  0) === mbyte(1, 0, 1,  0) &&
            be_byte(12'd2559, 255) === mbyte(79, 1, 16, 255),
            "1  backend model: 80 cyl x 2 side x 16 sec layout");

        // ------------------------------------- 2. registers and Type I commands
        wr(8'hFF, 8'h3C);                    // side 0, drive 0, no reset
        wr(8'h3F, 8'd40);
        rd(8'h3F, v);
        chk(v === 8'd40, "2a track register write/read");
        wr(8'h5F, 8'd5);
        rd(8'h5F, v);
        chk(v === 8'd5, "2b sector register write/read");
        wr(8'h7F, 8'h2A);
        rd(8'h7F, v);
        chk(v === 8'h2A, "2c data register holds what was written ($7F write)");

        wr(8'h1F, 8'h08);                    // Restore ($08 at $3D9A)
        wait_idle(200);
        chk(idle_ok, "2d restore: Busy clears");
        rd(8'h3F, v);
        chk(v === 8'd0, "2e restore: track = 0");
        rd(8'h1F, v);
        chk(v[2] === 1'b1 && v[4] === 1'b0 && v[6] === 1'b0 && v[0] === 1'b0,
            "2f restore: Track0=1, no Seek Error, no WP, not Busy");

        wr(8'h7F, 8'd5);                     // Seek target lives in $7F
        wr(8'h1F, 8'h18);
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd5, "2g seek through the data register: track = 5");
        rd(8'h1F, v);
        chk(v[2] === 1'b0 && v[4] === 1'b0, "2h seek: Track0=0, no Seek Error");

        wr(8'h1F, 8'h48);                    // Step In
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd6, "2i step in ($48): track = 6");
        wr(8'h1F, 8'h68);                    // Step Out
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd5, "2j step out ($68): track = 5");
        wr(8'h1F, 8'h34);                    // Step, d[4]=1 -> in
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd6, "2k step $34 with d[4]=1 goes in: track = 6");
        wr(8'h1F, 8'h24);                    // Step, d[4]=0 -> out
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd5, "2l step $24 with d[4]=0 goes out: track = 5");

        wr(8'h7F, 8'd80);                    // Seek Error boundary
        wr(8'h1F, 8'h18);
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd80, "2m seek to 80: target is taken into the track register");
        rd(8'h1F, v);
        chk(v[4] === 1'b1, "2n seek to 80: Seek Error (bit 4)");
        wr(8'h1F, 8'h08);
        wait_idle(200);
        rd(8'h1F, v);
        chk(v[4] === 1'b0 && v[2] === 1'b1, "2o restore clears Seek Error, Track0=1");
        wr(8'h1F, 8'h6C);                    // Step Out from track 0
        wait_idle(200);
        rd(8'h3F, v);
        chk(v === 8'd0, "2p step out at track 0 stays at 0");

        // ------------------------------------------- 3. Read Sector, byte exact
        read_sector(0, 0, 1, 8'h80, -1);
        chk(mism == 0, "3a read sector cyl0 side0 sec1: 256 bytes match");

        read_sector(0, 1, 1, 8'h80, -1);
        chk(mism == 0, "3b read sector cyl0 side1 sec1 (side via system $2C)");

        read_sector(1, 0, 16, 8'h80, -1);
        chk(mism == 0, "3c read sector cyl1 side0 sec16");

        read_sector(1, 1, 16, 8'h80, -1);
        chk(mism == 0, "3d read sector cyl1 side1 sec16");

        // command bit 3 (the side bit of a real WD1793) must be ignored
        read_sector(0, 0, 2, 8'h88, -1);
        chk(mism == 0, "3e read sector $88 on side 0 still reads side 0 (d[3] dead)");

        // ------------------------------------ 4. io_rd level must be one byte
        read_sector(0, 0, 3, 8'h80, 3);
        chk(mism == 0 && hold_used == 1,
            "4  io_rd held 20 clocks at byte 3: still 256 bytes, none skipped");

        // ------------------------------------------ 5. status invariant, Busy
        seek_to(0);
        wr(8'h5F, 8'd4);
        wr(8'hFF, 8'h3C);
        wr(8'h1F, 8'h80);
        k = 0;
        // take the first 255 bytes, then look at Busy / status
        while (k < 255) begin
            rd(8'hFF, v);
            if (v[7]) k = 255;                 // error: give up here
            else if (v[6]) begin
                rd(8'h7F, v);
                k = k + 1;
            end
        end
        rd(8'hFF, w);
        chk(k == 255 && busy === 1'b1 && xfer_active === 1'b1 && w[6] === 1'b1,
            "5a before the last byte: Busy=1, xfer_active=1, DRQ up");
        rd(8'h1F, v);
        chk(v[0] === 1'b1, "5b before the last byte: status Busy (bit 0) = 1");
        rd(8'h7F, v);
        chk(v === mbyte(0, 0, 4, 255), "5c last byte value");
        chk(busy === 1'b0 && intrq === 1'b1, "5d after the read: Busy=0, INTRQ=1");
        rd(8'h1F, v);
        chk((v & 8'h7F) === 8'h00, "5e after the read: (status & $7F) == 0");

        // ------------------------------------------------- 6. Read Address
        seek_to(3);
        wr(8'h5F, 8'd7);
        wr(8'hFF, 8'h2C);                      // side 1
        wr(8'h1F, 8'hC0);                      // $C0 at $3EC9
        for (k = 0; k < 6; k = k + 1) begin
            rd(8'hFF, v);
            if (v[6]) rd(8'h7F, v);
            else      v = 8'hEE;
            rbuf[k] = v;
        end
        rd(8'h1F, v);
        chk(rbuf[0] === 8'd3 && rbuf[1] === 8'd1 && rbuf[2] === 8'd7 &&
            rbuf[3] === 8'h01 && rbuf[4] === 8'hFF && rbuf[5] === 8'hFF,
            "6a read address: {cyl=3, side=1, sec=7, 1, FF, FF}");
        chk((v & 8'h7F) === 8'h00, "6b read address: (status & $7F) == 0");

        // ------------------------------- 7. Force Interrupt inside a transfer
        seek_to(0);
        wr(8'h5F, 8'd5);
        wr(8'hFF, 8'h3C);
        wr(8'h1F, 8'h80);
        k = 0;
        while (k < 10) begin
            rd(8'hFF, v);
            if (v[6]) begin
                rd(8'h7F, v);
                k = k + 1;
            end
        end
        chk(sec_act && !sec_req && sec_valid && !sec_ack && drq,
            "7  backend holds an unacknowledged byte after sec_ok");
        wr(8'h1F, 8'hD0);                      // $D0 at $3F4D
        chk(busy === 1'b0 && drq === 1'b0 && intrq === 1'b1 && xfer_active === 1'b0,
            "7a force interrupt: Busy=0, DRQ=0, INTRQ=1, xfer off");
        chk(!sec_act && !sec_valid && be_st == 0, "7b abort drops the held byte");
        wr(8'h5F, 8'd6);
        wr(8'h1F, 8'h80);
        collect_sector(0, 0, 6, -1);
        chk(mism == 0, "7c immediate retry on another LBA: all 256 bytes match");

        // ------------------------------------------- 8. Write is write-protected
        read_sector(0, 0, 6, 8'h80, -1);
        if (mism !== 0) $fatal(1, "8 invalid baseline sector before write attempt");
        for (i = 0; i < 256; i = i + 1) refb[i] = rbuf[i];
        seek_to(0);
        wr(8'h5F, 8'd6);
        wr(8'hFF, 8'h3C);
        wr(8'h1F, 8'hA0);                      // Write Sector ($A0 at $2D80)
        wait_idle(200);
        chk(idle_ok && intrq === 1'b1 && drq === 1'b0,
            "8a write sector: INTRQ=1, no DRQ, Busy cleared");
        rd(8'h1F, v);
        chk(v[6] === 1'b1 && v[0] === 1'b0,
            "8a2 write sector: status WP (bit 6), Busy=0");
        read_sector(0, 0, 6, 8'h80, -1);
        // cmp_ref clears mism. Preserve a short read even if stale bytes match.
        if (mism == 0) cmp_ref(256);
        chk(mism == 0, "8b write sector: image unchanged");

        wr(8'h1F, 8'hF4);                      // Write Track ($F4)
        wait_idle(200);
        rd(8'h1F, v);
        chk(idle_ok && v[6] === 1'b1 && v[0] === 1'b0,
            "8c write track: WP (bit 6), Busy=0");

        // ------------------------------------------------------- 9. Not Ready
        wr(8'h1F, 8'h08);                      // Restore: Type I, Track 0
        wait_idle(200);
        rd(8'h1F, v);
        chk(idle_ok && v[2] === 1'b1, "9 Restore sets Track 0 before disk removal");
        disk_valid = 1'b0;
        n = req_cycles;
        wr(8'h1F, 8'hC0);
        chk({intrq, busy, drq, xfer_active, sec_act, sec_ack} === 6'b100000,
            "9 Read Address without disk raises INTRQ without a transfer");
        rd(8'h1F, v);
        repeat (FAST_IDX + 1 - 4) @(negedge clk); // rd takes 4 clocks, space samples by half an INDEX period
        rd(8'h1F, w);
        chk(v === 8'h90 && w === 8'h90 && req_cycles == n,
            "9 Read Address without disk: $90 in both INDEX phases, no Track 0 or request");
        rd(8'h1F, v);
        chk(v[7] === 1'b1, "9a not ready: disk_valid = 0");
        wr(8'h1F, 8'h80);
        wait_idle(200);
        rd(8'h1F, v);
        chk(idle_ok && v[7] === 1'b1 && v[0] === 1'b0 && v[4] === 1'b1,
            "9b read on no disk: no hang, Not Ready + RNF");
        disk_valid = 1'b1;
        ddr_ok = 1'b0;
        rd(8'h1F, v);
        chk(v[7] === 1'b1, "9c not ready: ddr_ok = 0");
        ddr_ok = 1'b1;
        wr(8'hFF, 8'h3D);                      // drive 1, this image is drive 0
        rd(8'h1F, v);
        chk(v[7] === 1'b1, "9d not ready: another drive selected ($3C|1)");
        wr(8'h1F, 8'h80);
        wait_idle(200);
        chk(idle_ok, "9e read on the wrong drive: no hang");
        wr(8'hFF, 8'h3C);
        rd(8'h1F, v);
        chk(v[7] === 1'b0, "9f ready again after the drive is restored");

        // --------------------------------------------------------- 10. INDEX
        wr(8'h1F, 8'h08);                      // Type I, so bit 1 is INDEX
        wait_idle(200);
        seen0 = 0; seen1 = 0;
        for (i = 0; i < 200; i = i + 1) begin
            rd(8'h1F, v);
            if (v[1]) seen1 = seen1 + 1;
            else      seen0 = seen0 + 1;
        end
        chk(seen0 > 0 && seen1 > 0, "10 INDEX toggles status bit 1 in Type I");
        $display("      index samples: bit1=0 -> %0d, bit1=1 -> %0d", seen0, seen1);

        // ------------------------------------ 11. sec_err ends with RNF
        be_err_inject = 1'b1;
        seek_to(0);
        wr(8'h5F, 8'd8);
        wr(8'hFF, 8'h3C);
        wr(8'h1F, 8'h80);
        wait_idle(400);
        chk(idle_ok && intrq === 1'b1 && drq === 1'b0,
            "11 sec_err: INTRQ, Busy cleared, DRQ low");
        rd(8'h1F, v);
        chk(v[4] === 1'b1 && v[0] === 1'b0,
            "11b sec_err: status RNF (bit 4), Busy=0");
        be_err_inject = 1'b0;

        // ---------------------------- 12. system-register reset (d[2]=0)
        seek_to(9);
        wr(8'h7F, 8'hA5);
        wr(8'h1F, 8'h18);                      // leave INTRQ set
        wait_idle(200);
        wr(8'hFF, 8'h00);                      // d[2]=0: reset, drive 0
        rd(8'h3F, v);
        rd(8'h5F, w);
        chk(v === 8'd0 && w === 8'd0 && intrq === 1'b0 && drq === 1'b0 &&
            busy === 1'b0 && xfer_active === 1'b0,
            "12 system reset: track/sector cleared, INTRQ/DRQ/Busy low");
        n = req_cycles;
        wr(8'h3F, 8'd11);
        wr(8'h5F, 8'd1);
        wr(8'h7F, 8'hAB);
        wr(8'h1F, 8'h80);
        repeat (16) @(negedge clk);
        rd(8'h3F, v);
        rd(8'h5F, w);
        chk(v === 0 && w === 0 && !busy && !intrq && !drq && !sec_act && n == req_cycles,
            "12a held reset ignores register writes and Read Sector");
        wr(8'hFF, 8'h3C);
        rd(8'h7F, v);
        chk(v === 8'd0, "12a2 data register remains clear on release");
        rd(8'h1F, v);
        chk(v[6] === 1'b0 && v[4] === 1'b0 && v[0] === 1'b0 && v[7] === 1'b0,
            "12b system reset: no WP, no RNF, not Busy, ready");

        // -------------------------------- 13. late answer to a cancelled request
        be_dly_set = 8'd40;                    // keep the sector request pending
        seek_to(0);
        wr(8'h5F, 8'd9);
        wr(8'hFF, 8'h3C);
        wr(8'h1F, 8'h80);                      // command -> S_WAIT
        @(negedge clk);
        chk(busy === 1'b1 && sec_req === 1'b1 && xfer_active === 1'b1,
            "13a read sector waits for the backend (sec_req up)");
        wr(8'h1F, 8'hD0);                      // cancel before sec_ok arrives
        chk(!busy && !drq && !xfer_active && !sec_act && be_st == 0,
            "13b pending request discarded before sec_ok");
        rd(8'h1F, v);
        chk((v & 8'h01) === 8'h00, "13 Force Interrupt: ROM's DB 1F / E6 01 = 0");
        be_dly_set = 8'd2;
        wr(8'h5F, 8'd10);
        wr(8'h1F, 8'h80);
        collect_sector(0, 0, 10, -1);
        chk(mism == 0, "13c next read after the cancelled request is clean");

        reject_chs(80, 1);
        reject_chs(128, 1);
        reject_chs(0, 17);
        reject_chs(0, 0);
        read_sector(79, 1, 16, 8'h80, -1);
        chk(mism == 0 && be_lba === 12'd2559, "14 last legal sector: LBA 2559, all bytes match");

        // ------------------------------------------------------------ verdict
        if (errs == 0) begin
            $display("VG93 PASS");
            $finish;
        end else begin
            $display("VG93 FAILED (%0d)", errs);
            $fatal(1, "VG93 failures");
        end
    end

    // Global watchdog: a hang must be a FAIL, not a never-ending suite.
    initial begin
        #20000000;
        $display("FAIL: global timeout, DUT hung");
        $fatal(1, "timeout");
    end

endmodule
