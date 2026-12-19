`timescale 1ns/1ps
// Real CPU and mailbox. Skip middle rows only (full count in tb_trd_mount).
module tb_f12_io;
    reg clk=0,rst_n=0;
    always #50 clk=~clk;
    initial #4000 rst_n=1;
    zx_top #(.ROMFILE("zx48.hex"),.COMPACT48(0),.MULTI(1),.TRDOS(1),
        .TRD_EN(1),.TRD_PRELOAD(0),.DIVMMC_EN(1),.DBG_STAT(0),.AUTO_NMI(0)) dut(
        .clk_27(clk),.rst_n(rst_n),.kbd_col_n(5'b11111),.ulpi_clk(1'b0),
        .ulpi_dir(1'b0),.ulpi_nxt(1'b0),.audio_l(16'd0),.audio_r(16'd0),
        .sd_miso(1'b1),.btn_nmi(1'b1));
    integer pc=1,i,writes=0,edges=0;
`ifdef F12_FAULT_SIM
    // Kill the DDR while the F12 mount transfer is in flight. This bench also
    // runs without GS_SERVICE_SIM, so keep the injection outside that block.
    reg die_sent=0;
    always @(posedge dut.video_clk)
        if (!die_sent && dut.rst_n_sync && dut.g_trd.mount.pending) begin
            die_sent=1; $display("DDR killed at %0t",$time); force dut.u_ddr3.die=1'b1;
        end
`endif
`ifdef GS_SERVICE_SIM
    defparam dut.u_ddr3.GS_EN=1;
    defparam dut.u_ddr3.STALL=1;
    integer transfers=0, conflicts=0, last_conflict=0;
    // Count only a GS request that really needs DDR (gs_wait high): a cached
    // byte read does not compete for the mailbox.
    always @(posedge dut.video_clk) if (dut.rst_n_sync && dut.svc_valid && dut.g_gs.stall) begin
        conflicts=conflicts+1;
        last_conflict=transfers;
    end
`ifdef GS_CPU_SIM
    integer fetches=0;
    reg [7:0] zx_status_rd;
    always @(posedge dut.video_clk) if (dut.io_rd && dut.gs_host_sel && dut.addr[3])
        zx_status_rd=dut.cpu_din;
    initial begin
        #2; $readmemh("gs_rom.hex",dut.u_ddr3.mem,416*512,420*512-1);
    end
    always @(posedge dut.video_clk) if (dut.cpu_rst_n && dut.g_gs.req && !dut.g_gs.stall) begin
        if (dut.g_gs.error!==0) $fatal(1,"unexpected GS error during checksum");
        if (dut.g_gs.sound.fetch) begin
            case (fetches)
                0: if ({dut.g_gs.offset,dut.g_gs.dout}!==29'h000000f3) $fatal(1,"BIOS DI");
                1: if ({dut.g_gs.offset,dut.g_gs.dout}!==29'h000001c3) $fatal(1,"BIOS JP");
                2: if ({dut.g_gs.offset,dut.g_gs.dout}!==29'h000148f3) $fatal(1,"BIOS entry");
            endcase
            fetches=fetches+1;
        end
        transfers<=transfers+1;
    end
`else
`ifndef F12_FAULT_SIM
    // The fault bench kills the DDR on purpose; the GS probe must stay quiet.
    task gs_byte(input wr,input [20:0] offset,input [7:0] value);
        begin
            @(negedge dut.video_clk);
            dut.g_gs.req=1; dut.g_gs.write=wr; dut.g_gs.offset=offset; dut.g_gs.din=value;
            @(posedge dut.video_clk);
            while (dut.g_gs.stall===1) @(posedge dut.video_clk);
            if (dut.g_gs.stall!==0 || dut.g_gs.error!==0 || (!wr && dut.g_gs.dout!==value))
                $fatal(1,"FAIL GS data at %h",offset);
            @(negedge dut.video_clk); dut.g_gs.req=0;
            transfers=transfers+1;
        end
    endtask
    initial begin
        wait (dut.cpu_rst_n===1);
        forever begin
            gs_byte(1,0,8'h57); gs_byte(1,21'hbffff,8'h26);
            gs_byte(0,0,8'h57); gs_byte(0,21'hbffff,8'h26);
        end
    end
`endif
`endif
`endif
    reg [7:0] spi_byte=0;
    always @(posedge dut.video_clk) if (dut.rst_n_sync) begin
        if (dut.g_trd.start_sd || (!dut.trd_done && !dut.sd_cs))
            $fatal(1,"FAIL unexpected SD preload");
        if (dut.cpu_rst_n && !dut.g_trd.mounted && dut.disk_valid!==0)
            $fatal(1,"FAIL disk visible before first mount");
    end
    always @(posedge dut.sd_clk) if (dut.cpu_rst_n && !dut.sd_cs) begin
        edges=edges+1;
        spi_byte={spi_byte[6:0],dut.sd_mosi};
    end
    reg returned=0;
    task emit(input [7:0] op);
        begin dut.g_models.memory.div_rom[pc]=op; pc=pc+1; end
    endtask
    task fdc(input [7:0] op);
        begin dut.g_models.memory.g_trdos.trdos_rom.mem[pc]=op; pc=pc+1; end
    endtask
    initial begin
        #1;
        dut.g_models.memory.g_basic48.basic48.mem[0]=0;
        // Leave the actual RST $18 vector and its implementation intact.
        emit('hc3); emit(0); emit(2); pc='h200;
        for(i=0;i<32;i=i+1) dut.g_models.memory.div_rom[256+i]=8'ha0+i;
        // Verify the first DivMMC transfer on the external pins after boot.
        emit('haf); emit('hd3); emit('he7);
        emit('h3e); emit('ha6); emit('hd3); emit('heb);
        emit('h3e); emit(1); emit('hd3); emit('he7);
`ifdef GS_CPU_SIM
        // Send command and argument while BIOS checks ROM with interrupts off.
        emit('h3e); emit('h53); emit('hd3); emit('hbb);
        emit('h3e); emit('hac); emit('hd3); emit('hb3);
        emit('hdb); emit('hbb); emit('hfe); emit('hff); emit('h28); emit(1); emit('h76);
        emit('hdb); emit('hb3); emit('hb7); emit('h28); emit(1); emit('h76);
`endif
        emit('h3e); emit('h51); emit('hd3); emit('hf3);
        emit('h21); emit(0); emit(1);
`ifdef F12_FAULT_SIM
        // Three rows: the one accepted just before the fault hangs, the next
        // one must be refused instead of leaving busy high forever.
        for(i=0;i<3;i=i+1) begin
`else
        for(i=0;i<2;i=i+1) begin
`endif
            emit(1); emit('hf7); emit(16); emit('hed); emit('hb3);
            emit('hdb); emit('hf3); emit('he6); emit(1); emit('h20); emit('hfa);
        end
        emit('h3e); emit('hac); emit('hd3); emit('hf3);
`ifdef F12_FAULT_SIM
        // The overlay is dead: report completion through the border port.
        emit('h3e); emit('h77); emit('hd3); emit('hfe);
        emit('h76);
`else
        emit('h31); emit(0); emit('h80);
        // Real esxDOS RST $18 calls the Spectrum ROM, which returns through
        // $3DFD after automap has closed. Use RET at $0052 as the ROM call.
        emit('h21); emit('hfd); emit('h3d); emit('h36); emit('hc9);
        emit('hdf); emit('h52); emit(0);
        emit('h21); emit(0); emit('h3d); emit('he5);
        emit('h21); emit('h52); emit(0); emit('he5);
        emit('hc3); emit('hfa); emit('h1f);
        pc='h3d00;
        fdc('h3e); fdc('h3c); fdc('hd3); fdc('hff);
        fdc('h3e); fdc(1); fdc('hd3); fdc('h5f);
        fdc('h3e); fdc('h80); fdc('hd3); fdc('h1f);
        fdc('hdb); fdc('hff); fdc('he6); fdc('h40); fdc('h28); fdc('hfa);
        fdc('hdb); fdc('h7f); fdc('h76);
        wait(dut.g_trd.mount.rows===1);
        @(negedge dut.video_clk); dut.g_trd.mount.rows=40959;
`endif
    end
    always @(posedge dut.video_clk) begin
        if(dut.cpu_rst_n && dut.opcode_accept && dut.addr==16'h3dfd) begin
            if(dut.trdos_eff!==0 || dut.div_map_v!==1 || dut.di!==8'hc9)
                $fatal(1,"FAIL esxDOS return $3DFD Beta=%b data=%h",dut.trdos_eff,dut.di);
            returned=1;
        end
        if(dut.svc_valid && dut.svc_ready && dut.svc_write) begin
`ifdef F12_FAULT_SIM
            if(dut.svc_bank!==11'd336 || dut.svc_line!==writes)
                $fatal(1,"FAIL F12 fault address b=%h l=%h n=%0d",dut.svc_bank,dut.svc_line,writes);
`else
            if(dut.svc_bank!==(writes?415:336) || dut.svc_line!==(writes?511:0))
                $fatal(1,"FAIL F12 address b=%h l=%h n=%0d",dut.svc_bank,dut.svc_line,writes);
`endif
            writes=writes+1;
        end
        if(dut.cpu_rst_n && dut.io_rd && dut.addr[7:0]==8'h7f) begin
            if(!returned || writes!=2 || dut.trdos_eff!==1 || dut.di!==8'ha0)
                $fatal(1,"FAIL F12 data %h",dut.di);
            if (edges!=8 || spi_byte!==8'ha6 || dut.sd_cs!==1 || dut.sd_clk!==0)
                $fatal(1,"FAIL DivMMC pins edges=%d byte=%h",edges,spi_byte);
`ifdef GS_SERVICE_SIM
`ifdef GS_CPU_SIM
            // The ZX program itself read $BB (must be $FF) and then read $B3,
            // which acknowledges the data flag: the final status is $7F.
            if (fetches<100 || zx_status_rd!==8'hff || dut.g_gs.sound.command!==8'h53 ||
                dut.g_gs.sound.incoming!==8'hac || dut.g_gs.sound.status!==8'h7f)
                $fatal(1,"GS BIOS or ZX ports f=%0d cmd=%h in=%h st=%h pc=%h",fetches,
                    dut.g_gs.sound.command,dut.g_gs.sound.incoming,dut.g_gs.sound.status,
                    dut.g_gs.sound.a);
            // With the BSRAM BIOS code cache the boot probe is served from the
            // code cache: it raises no DDR request, so the GS/TRD overlap counter
            // may legitimately stay 0.  Forced arbitration cases stay in
            // tb_gs_service; here the probe must simply run without DDR faults.
            if (transfers<4 || dut.dr_stat[7]!==0) $fatal(1,"FAIL GS probe");
`else
            if (transfers<4 || conflicts==0 || dut.dr_stat[7]!==0) $fatal(1,"FAIL GS overlap");
`endif
            // The active byte increments transfers only after its response is checked.
            @(negedge dut.video_clk);
            while (transfers<=last_conflict) @(negedge dut.video_clk);
            if (dut.dr_stat[7]!==0) $fatal(1,"FAIL DDR after GS overlap");
            $display("GS F12-IO PASS transfers=%0d overlap=%0d",transfers,conflicts);
`else
            $display("F12-IO PASS");
`endif
            $finish;
        end
    end
`ifdef F12_FAULT_SIM
    reg fault_done=0;
    always @(posedge dut.video_clk) if (!fault_done && dut.io_wr && dut.addr[7:0]==8'hfe && dut.cpu_dout==8'h77) begin
        fault_done=1;
        if (dut.dr_stat[7]!==1) $fatal(1,"FAIL DDR did not fail");
        if (dut.g_trd.mount.busy!==0) $fatal(1,"FAIL mount stuck busy");
        if (dut.g_trd.mounted!==0 || dut.disk_valid!==0) $fatal(1,"FAIL dead overlay visible");
        // loading must be dropped too: the next row would set a fresh offer
        // that never completes.
        if (dut.g_trd.mount.status[2]!==0) $fatal(1,"FAIL loading left set %h",dut.g_trd.mount.status);
        if (writes!=2) $fatal(1,"FAIL fault writes=%0d",writes);
        $display("F12-FAULT PASS writes=%0d",writes);
        $finish;
    end
`endif
    initial begin repeat(3000000) @(posedge dut.video_clk);
        $fatal(1,"FAIL F12 timeout addr=%h writes=%d status=%h",dut.addr,writes,dut.mount_status);
    end
endmodule
