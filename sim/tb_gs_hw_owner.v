`timescale 1ns/1ps
// End-to-end test of the loader/GS-CPU arbitration on the real zx_top wiring
// (GS_HW_SIM): the bench streams the whole 32 KiB BIOS through the forced
// loader inputs, commits, waits until the GS CPU has a read miss in the bridge,
// then pulses $51 (which resets the CPU) in the middle of that fetch and sends
// one byte.
//
// What must hold:
//   * every one of the 32768 streamed bytes really lands in DDR3 page 0 (the
//     image is compared line by line right after the commit, not just
//     snapshotted: a commit that counted bytes without writing them would
//     otherwise be invisible, the snapshot would just record the gap);
//   * the abandoned fetch completes without a store -- the only GS write
//     accepted by the DDR in the whole window after the commit is the loader
//     byte, and it is accepted for bank 416, line 0 (a store of the fetched
//     line, even byte-identical, would show up here as a second acceptance);
//   * the bridge is not handed to the loader before it is idle: the byte is
//     queued behind the fetch (bridge_idle = 0, ld_req = 1, req = 0);
//   * the byte lands at page-0 offset 0 and the rest of the image, including
//     the line the CPU was fetching, is byte-identical.
// Failure modes caught: "ld_own flips early" loses the byte (the loader counts
// it, the DDR keeps the BIOS byte), "bridge takes the live payload" writes the
// byte into the fetched line, and a store of the abandoned fetch shows up in
// the write-acceptance counter even when the line content would be unchanged.
`default_nettype none

module tb_gs_hw_owner;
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

    localparam FIRST = 416*512;          // GS page 0, 2048 x 16 bytes
    integer i, k, queued = 0;
    reg [10:0] cpu_line;                 // offset[20:4]: $4000 span = 1024 lines
    reg [127:0] snap [0:2047];
    reg [127:0] bios [0:2047];      // gs_rom.hex is 128 bits per line

    // Write acceptances after the commit.  The service handshake is the only
    // place where a store enters the DDR, so counting it catches a store whose
    // data happens to equal the line it overwrites.
    reg mon = 0, wr_line0 = 0;
    integer wr_acc = 0;
    always @(posedge dut.video_clk)
        if (mon && dut.ram_valid === 1'b1 && dut.ram_ready === 1'b1 &&
            dut.ram_write === 1'b1) begin
            wr_acc = wr_acc + 1;
            if (dut.ram_bank === 11'd416 && dut.ram_line === 9'd0)
                wr_line0 = 1;
        end

    task ctl(input [7:0] cmd);
        begin
            while (dut.g_gs.ld_status[0]) @(negedge dut.video_clk);
            force dut.g_gs.loader.cmd = cmd;
            force dut.g_gs.loader.cmd_sel = 1'b1;
            @(negedge dut.video_clk);
            force dut.g_gs.loader.cmd_sel = 1'b0;
        end
    endtask

    task byte_in(input [7:0] value);
        begin
            while (dut.g_gs.ld_status[0]) @(negedge dut.video_clk);
            force dut.g_gs.loader.din = value;
            force dut.g_gs.loader.data_sel = 1'b1;
            @(negedge dut.video_clk);
            force dut.g_gs.loader.data_sel = 1'b0;
            @(negedge dut.video_clk);
            if (dut.g_gs.ld_req !== 1) $fatal(1,"loader request not raised");
            while (dut.g_gs.ld_status[0]) @(negedge dut.video_clk);
        end
    endtask

    initial begin
        $readmemh("gs_rom.hex", bios);
        wait (dut.cpu_rst_n === 1'b1);
        repeat (4) @(negedge dut.video_clk);
        // 1. Stream the image exactly as .gsload does: $51, 32768 bytes, $AC.
        ctl(8'h51);
        for (i = 0; i < 32768; i = i + 1) byte_in(bios[i>>4][(i&15)*8 +: 8]);
        if (dut.g_gs.ld_status !== 8'ha2)      // a / bios_ok=0 / err=0 / full=1
            $fatal(1,"before commit: status %h",dut.g_gs.ld_status);
        ctl(8'hac);
        if (dut.g_gs.bios_ok !== 1'b1) $fatal(1,"commit did not release the GS CPU");
        // The commit is only honest if the DDR really holds the image.
        for (k = 0; k < 2048; k = k + 1)
            if (dut.u_ddr3.mem[FIRST+k] !== bios[k])
                $fatal(1,"committed image line %0d = %h",k,dut.u_ddr3.mem[FIRST+k]);
        for (k = 0; k < 2048; k = k + 1) snap[k] = dut.u_ddr3.mem[FIRST+k];
        mon = 1;

        // 2. Wait for a fetch above line 1 (so a stray store is visible in the
        //    page), then reset the CPU in the middle of it.
        while (!(dut.g_gs.stall === 1'b1 && dut.g_gs.ld_req === 1'b0 &&
                 dut.g_gs.offset >= 21'h0020 && dut.g_gs.offset < 21'h4000))
            @(negedge dut.video_clk);
        cpu_line = dut.g_gs.offset[20:4];
        if (cpu_line == 11'd0) $fatal(1,"abandoned fetch was line 0");
        @(negedge dut.video_clk);
        ctl(8'h51);
        if (dut.g_gs.bios_ok !== 1'b0) $fatal(1,"$51 kept bios_ok");
        // The bridge must still be finishing the abandoned fetch: the loader
        // has to wait for it (ld_own stays 0), not take the port over.
        if (dut.g_gs.bridge_idle !== 1'b0)
            $fatal(1,"bridge already idle before $51: ownership not exercised");
        while (dut.g_gs.ld_status[0]) @(negedge dut.video_clk);
        force dut.g_gs.loader.din = 8'h5a;
        force dut.g_gs.loader.data_sel = 1'b1;
        @(negedge dut.video_clk);
        force dut.g_gs.loader.data_sel = 1'b0;
        repeat (2) @(negedge dut.video_clk);
        queued = (dut.g_gs.ld_req === 1'b1 && dut.g_gs.req === 1'b0);
        if (!queued) $fatal(1,"loader not queued behind the fetch (ld_req=%b req=%b)",
                            dut.g_gs.ld_req,dut.g_gs.req);
        while (dut.g_gs.ld_status[0]) @(negedge dut.video_clk);
        if (dut.g_gs.loader.count !== 16'd1) $fatal(1,"count %0d",dut.g_gs.loader.count);
        if (dut.g_gs.ld_status !== 8'ha0)      // count=1, not full
            $fatal(1,"status after one byte %h",dut.g_gs.ld_status);

        // 3. Only byte 0 of the image may change, and it must be the only GS
        //    write the DDR accepted in this window.
        if (wr_acc !== 1) $fatal(1,"GS write acceptances %0d, expected 1",wr_acc);
        if (!wr_line0) $fatal(1,"the accepted write was not bank 416 line 0");
        for (k = 0; k < 2048; k = k + 1)
            if (k == 0) begin
                if (dut.u_ddr3.mem[FIRST] !== {snap[0][127:8],8'h5a})
                    $fatal(1,"page0 line 0 = %h",dut.u_ddr3.mem[FIRST]);
            end else if (dut.u_ddr3.mem[FIRST+k] !== snap[k])
                $fatal(1,"page0 line %0d changed: %h != %h",k,
                       dut.u_ddr3.mem[FIRST+k],snap[k]);
        $display("PASS tb_gs_hw_owner image=32768 byte0=5a fetch_line=%0d queued=%0d writes=%0d",
                 cpu_line,queued,wr_acc);
        $finish;
    end

    initial begin
        #400000000;
        $fatal(1,"timeout at %0t count=%0d",dut.g_gs.loader.count);
    end
endmodule
`default_nettype wire
