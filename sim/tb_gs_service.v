`timescale 1ns/1ps
`default_nettype none
module tb_gs_service;
    reg clk=0, rst_n=0, req=0, write=0, tv=0, tw=0, nr=1, nw=1;
    always #20 clk = ~clk;
    reg [20:0] addr=0;
    reg [7:0] din=0;
    reg [10:0] tbk=415;
    wire [7:0] dout, q, status;
    wire stall, err, tr, td, valid, ready, op, done, wait_n, cold, ok, idle;
    wire [10:0] bank;
    wire [8:0] row;
    wire [127:0] data, result, tout;
    wire dc, calib, en, crdy, wen, wend, wrdy, rv;
    wire [27:0] a;
    wire [2:0] cmd;
    wire [127:0] wd, rd;
    wire [15:0] mask;
    localparam [127:0] DISK=128'hffeeddccbbaa9988_7766554433221100;
    localparam [127:0] SEED=128'h0123456789abcdef_fedcba9876543210;
    // Distinct 16-byte lines for the BSRAM BIOS code-cache tests: byte k of
    // the line is 0x10*(line number) + k (see LINE_130/150 special cases).
    localparam [127:0] LINE_100=128'h1f1e1d1c1b1a1918_1716151413121110;
    localparam [127:0] LINE_110=128'h2f2e2d2c2b2a2928_2726252423222120;
    localparam [127:0] LINE_120=128'h3f3e3d3c3b3a3938_3736353433323130;
    localparam [127:0] LINE_130=128'h8f8e8d8c8b8a8988_8786858483828180;
    localparam [127:0] LINE_140=128'h4f4e4d4c4b4a4948_4746454443424140;
    localparam [127:0] LINE_150=128'h9f9e9d9c9b9a9998_9796959493929190;
    localparam [127:0] LINE_180=128'h6f6e6d6c6b6a6968_6766656463626160;
    localparam [127:0] LINE_1c0=128'h5f5e5d5c5b5a5958_5756555453525150;
    localparam [127:0] LINE_1d0=128'h7f7e7d7c7b7a7978_7776757473727170;
    localparam [127:0] LINE_900=128'hafaeadacabaaa9a8_a7a6a5a4a3a2a1a0;
    localparam FIRST=416*512, LAST=512*512-1;

    gs_service bridge(.clk(clk),.rst_n(rst_n),.ddr_fault(status[7]),.gs_req(req),.gs_write(write),
        .gs_addr(addr),.gs_din(din),.gs_wait(stall),.gs_error(err),.gs_dout(dout),
        .gs_idle(idle),
        .tr_valid(tv),.tr_write(tw),.tr_bank(tbk),.tr_line(9'd511),.tr_wdata(DISK),
        .tr_ready(tr),.tr_done(td),.tr_rdata(tout),.svc_valid(valid),.svc_ready(ready),
        .svc_write(op),.svc_bank(bank),.svc_line(row),.svc_wdata(data),
        .svc_done(done),.svc_rdata(result));
    // 128 cold-wipe lines instead of 16: keeps cold init running past the
    // 128-clk BSRAM tag clear (CLR) so the late-TRD-vs-cold-offer case below
    // still exercises an offer stalled by cold init.
    div_ram #(.SVC_EN(1),.GS_EN(1),.COLD_LAST(17'd127)) dut (
        .clk(clk),.rst_n(rst_n),.sel(1'b1),.mapram(1'b0),.bank(6'd0),
        .sys_sel(1'b0),.sys_bank(7'd0),.addr(16'h2003),.din(8'ha5),
        .nMREQ(nr & nw),.nRD(nr),.nWR(nw),.q(q),.wait_n(wait_n),
        .svc_valid(valid),.svc_ready(ready),.svc_write(op),.svc_bank(bank),
        .svc_line(row),.svc_wdata(data),.svc_done(done),.svc_rdata(result),
        .st_stat(status),.dbg_ddr_ok(ok),.cold_ready(cold),.calib(calib),.dc(dc),.dc_rst_n(rst_n),
        .app_addr(a),.app_cmd(cmd),.app_cmd_en(en),.app_cmd_rdy(crdy),
        .app_wdata(wd),.app_wmask(mask),.app_wen(wen),.app_wend(wend),
        .app_wrdy(wrdy),.app_rdata(rd),.app_rvalid(rv));
    ddr3_mem #(.LAT(16),.GS_EN(1),.STALL(1)) mem (
        .clk_27(1'b0),.memory_clk(1'b0),.pll_lock(1'b1),.rst_n(rst_n),
        .clk_out(dc),.calib(calib),.app_addr(a),.app_cmd(cmd),.app_cmd_en(en),
        .app_cmd_rdy(crdy),.app_wdata(wd),.app_wmask(mask),.app_wen(wen),
        .app_wend(wend),.app_wrdy(wrdy),.app_rdata(rd),.app_rvalid(rv));

    integer issued=0, completed=0, bursts=0, disks=0, cpu=0, gs_completed=0;
    reg disk_owner, pending=0;
    reg [148:0] payload;
    wire [148:0] offer={op,bank,row,data};
    reg [27:0] expected_addr;
    reg expected_write;
    always @(posedge clk) if (rst_n) begin
        if (pending && !status[7] && (valid !== 1 || offer !== payload)) $fatal(1,"offer changed during stall");
        pending = valid && !ready;
        payload = offer;
        if (td !== (done && disk_owner)) $fatal(1,"wrong completion owner");
        if (done) begin
            if (completed == issued || bursts != issued) $fatal(1,"unexpected done");
            completed = completed+1;
            if (!disk_owner) gs_completed <= gs_completed+1;
        end
        if (valid && ready) begin
            if (issued != completed || tr !== (bank==415)) $fatal(1,"owner mismatch");
            disk_owner = tr;
            if (tr) disks = disks+1;
            issued = issued+1;
            // A write-back burst targets the evicted line (wb_tag), a fetch
            // the requested one (live addr at accept time).
            expected_addr = tr ? (FIRST-1)*8 :
                            (op && bridge.state == 2'd1) ? (FIRST + bridge.wb_tag)*8 :
                            (FIRST + (addr >> 4))*8;
            expected_write = op;
        end
    end
    always @(posedge dc) if (en && dut.cold_done) begin
        if (a === 0) begin
            if (cmd !== (cpu==0 ? 3'd0 : 3'd1)) $fatal(1,"CPU command");
            cpu = cpu+1;
        end else begin
            bursts = bursts+1;
            if (bursts != issued || a !== expected_addr || cmd !== (expected_write ? 3'd0 : 3'd1)
                || (expected_write && mask !== 0)) $fatal(1,"unexpected burst %h",a);
        end
    end

    // Sample exactly at the CPU clock edge. Keep the request asserted after completion.
    task access_byte(input wr, input [20:0] offset, input [7:0] value, input integer cost);
        integer start;
        reg bad;
        begin
            start = gs_completed;
            req=1; write=wr; addr=offset; din=value; bad=offset>=21'hc0000;
            @(posedge clk);
            if (stall !== (cost!=0)) $fatal(1,"initial WAIT %h",addr);
            while (stall === 1) @(posedge clk);
            repeat (3) begin
                if (stall !== 0 || err !== bad || (!wr && dout !== value) ||
                    gs_completed != start+cost)
                    $fatal(1,"GS %h data=%h expected=%h cost=%d",addr,dout,value,cost);
                @(posedge clk);
            end
            @(negedge clk); req=0;
            @(negedge clk);
            if (err !== 0 || stall !== 0) $fatal(1,"idle flags");
        end
    endtask
    // Like gs_cpu: the address is present for at least one clk before req,
    // so the pipelined BSRAM read has the line/word/tag ready when req comes.
    task stable_read(input [20:0] offset, input [7:0] value, input integer cost);
        integer start;
        begin
            start = gs_completed;
            req=0; write=0; din=0; addr=offset;
            @(posedge clk);
            @(negedge clk);
            req=1;
            @(posedge clk);
            if (stall !== (cost!=0)) $fatal(1,"stable initial WAIT %h",offset);
            while (stall === 1) @(posedge clk);
            repeat (3) begin
                if (stall !== 0 || err !== 0 || dout !== value ||
                    gs_completed != start+cost)
                    $fatal(1,"stable GS %h data=%h expected=%h cost=%d",offset,dout,value,cost);
                @(posedge clk);
            end
            @(negedge clk); req=0;
            @(negedge clk);
            if (err !== 0 || stall !== 0) $fatal(1,"stable idle flags");
        end
    endtask
    // Address changes together with req (access_byte style): the BSRAM output
    // still belongs to the old address, so this must wait and fetch new.data.
    task unstable_read(input [20:0] old_a, input [20:0] new_a,
                       input [7:0] value, input integer cost);
        integer start;
        begin
            start = gs_completed;
            req=0; write=0; din=0; addr=old_a;
            @(posedge clk);
            @(negedge clk);
            req=1; addr=new_a;
            @(posedge clk);
            if (stall !== 1) $fatal(1,"unstable addr %h not stalled",new_a);
            while (stall === 1) @(posedge clk);
            repeat (3) begin
                if (stall !== 0 || err !== 0 || dout !== value ||
                    gs_completed != start+cost)
                    $fatal(1,"unstable GS %h data=%h expected=%h cost=%d",new_a,dout,value,cost);
                @(posedge clk);
            end
            @(negedge clk); req=0;
            @(negedge clk);
            if (err !== 0 || stall !== 0) $fatal(1,"unstable idle flags");
        end
    endtask
    task disk(input wr);
        begin
            tv=1; tw=wr; tbk=415;
            @(posedge clk);
            while (tr !== 1) @(posedge clk);
            @(negedge clk); tv=0; tw=~wr; tbk=0;
            while (td !== 1) @(negedge clk);
            if (!wr && tout !== DISK) $fatal(1,"disk readback");
            @(negedge clk);
        end
    endtask
    integer i;
    integer start;
    reg [127:0] refline;
    task cache_slots;
        integer ch;
        begin
            // Distinct lines in BIOS, RAM and all four DAC slots. These
            // addresses have not been touched in either entry path.
            access_byte(1,21'h100,8'h10,2);
            access_byte(1,21'h140,8'h11,2);
            access_byte(1,21'h8100,8'h21,1);
            access_byte(1,21'h8000,8'h20,1);
            for (ch=0; ch<4; ch=ch+1)
                access_byte(1,21'ha000+ch*256,8'h40+ch,1);
            access_byte(0,21'h100,8'h10,0);
            for (ch=0; ch<4; ch=ch+1) begin
                access_byte(0,21'ha000+ch*256,8'h40+ch,0);
                access_byte(0,21'h140,8'h11,0);
                access_byte(0,21'h8100,8'h21,0);
                access_byte(0,21'h8000,8'h20,0);
            end
            // addr[7] is in the BIOS index too: 0x180 maps to the same slot 1
            // as 0x140, so it must evict that line instead of hitting it.
            access_byte(1,21'h180,8'h30,2);
            access_byte(0,21'h180,8'h30,0);
            access_byte(0,21'h140,8'h11,1);
            if (mem.mem[FIRST+24] !== 128'h30) $fatal(1,"bio addr[7] index");
            // Two different lines map to DAC slot 4; RMW must not mix tags
            // or corrupt adjacent bytes. Other slots remain resident.
            access_byte(1,21'ha011,8'h7e,2);
            access_byte(0,21'ha010,8'h10,0);
            access_byte(0,21'ha01f,8'h01,0);
            access_byte(0,21'ha001,8'h00,2);   // evicts dirty 0xa01: WB + fetch
            access_byte(0,21'ha000,8'h40,0);
            access_byte(0,21'ha100,8'h41,0);
            access_byte(0,21'ha011,8'h7e,1);
            if (mem.mem[FIRST+'ha00] !== 128'h40 ||
                mem.mem[FIRST+'ha01] !== 128'h0123456789abcdef_fedcba9876547e10)
                $fatal(1,"DAC slot conflict corrupted DDR");
            $display("PASS GS cache slot isolation and RMW");
        end
    endtask
    initial #1200000 $fatal(1,"timeout issued=%d completed=%d",issued,completed);
    initial begin
        repeat (4) @(negedge clk);
        mem.mem[FIRST]=SEED; mem.mem[LAST]=SEED;
        mem.mem[FIRST+'ha01]=SEED;
        rst_n=1;
        if ($test$plusargs("cache_slots_only")) begin
            wait (cold && ok); @(negedge clk);
            cache_slots();
            $finish;
        end
        // Late TRD must not displace a GS offer stalled by cold init.
        fork
            access_byte(0,0,8'h10,1);
            begin
                // The BSRAM tag clear (CLR, 128 clks) holds the request in
                // gs_wait right after reset, still far inside cold init.
                wait (valid === 1);
                @(negedge clk);
                if (valid !== 1 || ready !== 0 || bank !== 416) $fatal(1,"cold offer");
                disk(1);
            end
        join
        for (i=0;i<16;i=i+1) access_byte(0,i,SEED[8*i +: 8],0);
        // New GS store and TRD read compete while DivMMC queues a write.
        fork
            access_byte(1,7,8'h35,1);
            begin @(negedge clk); disk(0); end
            begin
                @(negedge clk); nw=0;
                @(posedge clk);
                if (bank !== 415 || valid !== 1 || ready !== 0 || wait_n !== 1)
                    $fatal(1,"CPU/TRD priority");
                @(negedge clk); nw=1;
                wait (tr); @(posedge clk); @(negedge clk); nr=0;
                @(posedge clk);
                if (wait_n !== 0) $fatal(1,"missing CPU WAIT");
                while (wait_n !== 1) @(posedge clk);
                if (q !== 8'ha5) $fatal(1,"DivMMC data");
                @(negedge clk); nr=1;
            end
        join
        refline=SEED; refline[63:56]=8'h35;
        // Page 0 stays write-through: the slot and DDR are updated at once,
        // so $AC can raise bios_ok before any eviction.
        if (mem.mem[FIRST] !== refline) $fatal(1,"page 0 write hit not through");
        access_byte(1,21'hbffff,8'h42,1);
        if (mem.mem[LAST] !== SEED) $fatal(1,"write miss touched DDR");
        access_byte(1,21'hbffff,8'h81,0);
        access_byte(0,21'hbffff,8'h81,0);
        access_byte(0,21'hc0000,8'hff,0);
        access_byte(1,21'h100007,8'hff,0);
        access_byte(0,21'h1fffff,8'hff,0);
        access_byte(0,7,8'h35,0);
        access_byte(0,21'hbffff,8'h81,0);
        tv=1; tw=1; tbk=416;
        repeat (4) begin
            @(posedge clk);
            if (valid !== 0 || tr !== 0) $fatal(1,"TRD crossed partition");
        end
        if (cpu!=2 || disks!=2 || bursts!=5 || completed!=5 || issued!=5 || ok!==1 ||
            mem.mem[FIRST-1] !== DISK)
            $fatal(1,"totals CPU=%d disks=%d bursts=%d",cpu,disks,bursts);
        @(negedge clk); tv=0;
        access_byte(1,21'h10,8'h12,2);          // page 0 write: fetch + store
        access_byte(1,21'h50,8'h34,2);
        access_byte(1,21'h54b36,8'h56,2);       // RAM write miss: WB 0xbffff + fetch
        access_byte(0,21'h10,8'h12,0);
        // Page 0 is in DDR at once; RAM line 0x54b3 is dirty in the cache.
        if (mem.mem[LAST] !== {8'h81,SEED[119:0]})
            $fatal(1,"evicted dirty line lost");
        if (mem.mem[FIRST+5] !== 128'h34) $fatal(1,"interior address");
        if (mem.mem[FIRST+'h54b3] !== 128'd0)
            $fatal(1,"dirty line written before eviction");
        access_byte(1,21'h54b56,8'h00,2);       // evicts dirty line 0x54b3
        if (mem.mem[FIRST+'h54b3] !== (128'h56 << 48)) $fatal(1,"interior address 2");
        // Clean cache for the shared cache_slots() fixture (it has no dirty
        // victims when started from reset).
        rst_n=0; repeat(5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        // RAM write hit on a clean line: 0-WAIT, dirty, DDR untouched until
        // the line is evicted (a hit into an already-dirty line would not
        // prove that the hit itself sets the dirty bit).
        access_byte(0,21'h54d30,8'h00,1);      // read miss: slot 3 clean
        access_byte(1,21'h54d35,8'h7c,0);      // write hit 0-WAIT -> dirty
        if (mem.mem[FIRST+'h54d3] !== 128'd0) $fatal(1,"clean write hit touched DDR");
        access_byte(0,21'h54d35,8'h7c,0);      // served from the cache
        access_byte(1,21'h54d50,8'h00,2);      // dirty victim: WB + fetch
        if (mem.mem[FIRST+'h54d3] !== (128'h7c << 40)) $fatal(1,"clean write hit lost");
        rst_n=0; repeat(5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        cache_slots();
        rst_n=0; repeat(5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        // Abandoned fetch: $51 resets the GS CPU in the middle of a read miss,
        // so gs_req disappears while the DDR burst is already in flight.  The
        // bridge must finish the line, keep the fetched data, report nothing to
        // the vanished owner and only then release the bridge (gs_idle).
        begin
            start = gs_completed;
            req=1; write=0; addr=21'h60; din=8'h00;   // line 6, still untouched
            @(posedge clk);
            @(negedge clk);
            if (valid !== 1 || stall !== 1 || idle !== 0) $fatal(1,"abandon: no fetch");
            while (!(valid === 1 && ready === 1)) @(negedge clk);
            // $51 resets the GS CPU mid-fetch and the loader drives the same
            // wires: write/enable/offset change after the fetch was accepted.
            write=1; addr=21'h67; din=8'h99;
            wait (stall === 0);
            if (gs_completed != start+1) $fatal(1,"abandon: completions %0d",gs_completed-start);
            if (mem.mem[FIRST+6] !== 128'd0) $fatal(1,"abandon: new payload stored");
            req=0; write=0; addr=21'h0; din=8'h0;
            wait (idle === 1);
            // The fetched line stays cached, byte 7 untouched by the $99.
            access_byte(0,21'h60,8'h00,0);
            access_byte(0,21'h67,8'h00,0);
            access_byte(1,21'h60,8'h5a,1);         // page 0 write hit: through
            if (mem.mem[FIRST+6] !== {120'd0,8'h5a}) $fatal(1,"abandon: hit write");
            access_byte(0,21'h60,8'h5a,0);
        end
        // Clean cache so the fault tests see the first DDR command they expect.
        rst_n=0; req=0; repeat(5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        // Drop calibration while waiting for DDR read data. No ACK will arrive.
        req=1; write=0; addr=21'h40;
        wait (en && crdy && cmd==1); @(posedge dc); @(negedge dc);
        force mem.cal_r=0;
        repeat (30) begin
            @(negedge clk);
            if (done !== 0 || td !== 0) $fatal(1,"false ACK after calibration loss");
        end
        if (status[7] !== 1 || stall !== 0 || err !== 1 || dout !== 8'hff ||
            valid !== 0 || bridge.busy !== 0 || done !== 0 || td !== 0)
            $fatal(1,"GS stuck after lost calibration fault=%b stall=%b",status[7],stall);
        release mem.cal_r;
        rst_n=0; req=0;
        repeat (5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        req=1; addr=21'h50;
        wait (en && crdy && cmd==1); @(posedge dc); @(negedge dc);
        force mem.rd_v=0;
        while (dut.stuck_cnt !== 12'hfff) begin
            @(negedge clk);
            if (status[7] !== 0 || stall !== 1 || done !== 0 || td !== 0)
                $fatal(1,"early watchdog");
        end
        repeat (25) begin
            @(negedge clk);
            if (status[7] !== 1 || stall !== 0 || err !== 1) $fatal(1,"watchdog missed deadline");
            if (done !== 0 || td !== 0 || calib !== 1) $fatal(1,"false ACK or calibration loss");
        end
        if (status[7] !== 1 || stall !== 0 || err !== 1 || dout !== 8'hff || bridge.busy !== 0)
            $fatal(1,"missing response watchdog");
        force mem.rd_v=1;
        @(negedge dc); @(negedge dc); release mem.rd_v;
        repeat (12) begin
            @(negedge clk);
            if (done !== 0 || td !== 0 || err !== 1) $fatal(1,"late ACK");
        end
        if (dut.m_busy !== 0) $fatal(1,"late response did not reach mailbox");
        rst_n=0; req=0;
        repeat (5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        req=1; addr=21'h60;
        wait (en && crdy && cmd==1); @(posedge dc); @(negedge dc);
        force mem.rd_v=0;
        // DDR ACK crosses two synchronizer stages before consumption.
        wait (dut.stuck_cnt==12'hffd); @(negedge clk);
        force mem.rd_v=1;
        @(negedge dc); @(negedge dc); release mem.rd_v;
        wait (dut.ack_ff[1]!=dut.ack_seen); @(negedge clk);
        if (dut.stuck_cnt !== 12'hfff) $fatal(1,"boundary timing %h",dut.stuck_cnt);
        nr=0;
        @(negedge clk);
        if (status[7] !== 0 || done !== 1 || wait_n !== 0) $fatal(1,"deadline ACK");
        while (wait_n !== 1) @(negedge clk);
        if (status[7] !== 0 || q !== 0 || stall !== 0) $fatal(1,"CPU miss after deadline ACK");
        // ------------------------------------------------------------------
        // BSRAM BIOS code cache (page 0).  LUT slot index for BIOS is
        // addr[6]^addr[7]: 0x100/0x110/0x120/0x130/0x1C0/0x1D0 -> slot 0,
        // 0x140/0x180/0x150 -> slot 1.
        // ------------------------------------------------------------------
        rst_n=0; req=0; write=0; repeat(5) @(negedge clk);
        issued=completed; bursts=completed; pending=0;
        mem.mem[FIRST+'h10]=LINE_100;
        mem.mem[FIRST+'h11]=LINE_110;
        mem.mem[FIRST+'h12]=LINE_120;
        mem.mem[FIRST+'h13]=LINE_130;
        mem.mem[FIRST+'h14]=LINE_140;
        mem.mem[FIRST+'h15]=LINE_150;
        mem.mem[FIRST+'h18]=LINE_180;
        mem.mem[FIRST+'h1c]=LINE_1c0;
        mem.mem[FIRST+'h1d]=LINE_1d0;
        rst_n=1;
        wait (cold && ok); @(negedge clk);
        // (a) miss -> FETCH -> FILL; the line is now tagged in BSRAM.
        stable_read(21'h100, 8'h10, 1);
        if (bridge.ctag[7'h10] !== 10'h200)
            $fatal(1,"bsram tag after fill %h",bridge.ctag[7'h10]);
        // Same line, other words/bytes: 0-WAIT (served from code cache).
        stable_read(21'h108, 8'h18, 0);
        stable_read(21'h10a, 8'h1a, 0);
        stable_read(21'h10f, 8'h1f, 0);
        // Evict LUT slot 0 with another BIOS line (0x1C0 -> slot 0).
        stable_read(21'h1c0, 8'h50, 1);
        if (!(bridge.vld[0] && bridge.tags[15:0] == 16'h001c))
            $fatal(1,"lut slot0 not evicted by 0x1c0");
        // BSRAM-only hit: 0-WAIT, no DDR transaction, LUT untouched.
        stable_read(21'h100, 8'h10, 0);
        if (bridge.tags[15:0] !== 16'h001c) $fatal(1,"bsram hit touched lut");
        stable_read(21'h10a, 8'h1a, 0);
        // (d) unstable address: c_addr_q belongs to the old address, so the
        // BSRAM line valid for the old line must not be served (0-WAIT would
        // return stale data here).
        unstable_read(21'h10a, 21'h1d0, 8'h70, 1);
        // (b) addr and req change together, target line is in BSRAM (0x100,
        // valid) and its LUT slot is evicted: no stale hit, normal miss.
        access_byte(0,21'h100,8'h10,1);
        // (c) page-0 write hit (through LUT, write-through STORE) invalidates
        // the BSRAM line.
        if (bridge.ctag[7'h10] !== 10'h200) $fatal(1,"bsram tag before hit write");
        access_byte(1,21'h100,8'h77,1);
        if (bridge.ctag[7'h10] !== 10'd0) $fatal(1,"hit write did not invalidate");
        if (mem.mem[FIRST+'h10] !== 128'h1f1e1d1c1b1a1918_1716151413121177)
            $fatal(1,"page 0 hit write not through");
        // Evict LUT slot 0, then 0x100 can only be a miss: the invalidated
        // BSRAM tag must not serve the old data.
        stable_read(21'h130, 8'h80, 1);
        stable_read(21'h100, 8'h77, 1);
        if (bridge.ctag[7'h10] !== 10'h200) $fatal(1,"bsram tag after refill");
        // (c) page-0 write miss (FETCH -> STORE, no FILL) invalidates too.
        stable_read(21'h140, 8'h40, 1);     // slot 1, line 0x14 in BSRAM
        if (bridge.ctag[7'h14] !== 10'h200) $fatal(1,"bsram tag 0x140");
        stable_read(21'h180, 8'h60, 1);     // slot 1 evicted to 0x180
        access_byte(1,21'h140,8'h99,2);     // write miss: FETCH + STORE
        if (bridge.ctag[7'h14] !== 10'd0) $fatal(1,"miss write did not invalidate");
        if (mem.mem[FIRST+'h14] !== 128'h4f4e4d4c4b4a4948_4746454443424199)
            $fatal(1,"page 0 miss write not through");
        stable_read(21'h150, 8'h90, 1);     // evict LUT slot 1 (line 0x15)
        stable_read(21'h140, 8'h99, 1);     // must miss, fresh byte from DDR
        if (bridge.ctag[7'h14] !== 10'h200) $fatal(1,"bsram tag refill 0x140");
        stable_read(21'h145, 8'h45, 0);     // rest of the line kept in BSRAM
        // (e) the high tag bits (addr[19:11]) take part in the BSRAM compare:
        // 0x900 shares line index 0x10 with 0x100 but has tag 1, so it must
        // miss and refill the entry (and 0x100 then misses again).
        mem.mem[FIRST+'h90]=LINE_900;
        stable_read(21'h900, 8'ha0, 1);
        if (bridge.ctag[7'h10] !== 10'h201)
            $fatal(1,"bsram tag 0x900 %h",bridge.ctag[7'h10]);
        stable_read(21'h909, 8'ha9, 0);
        stable_read(21'h100, 8'h77, 1);
        if (bridge.ctag[7'h10] !== 10'h200)
            $fatal(1,"bsram tag 0x100 again %h",bridge.ctag[7'h10]);
        $display("PASS GS BSRAM BIOS code cache");
        $display("PASS tb_gs_service GS=%0d TRD=%0d DivMMC=%0d plus two aborted reads",gs_completed,disks,cpu);
        $finish;
    end
endmodule
`default_nettype wire
