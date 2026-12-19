`timescale 1ns/1ps
// Full top, real SPI pins and DDR model. Only the Z80 test program is patched.
module tb_trd_system;
`ifdef CARD_PRESENT
    localparam PRESENT=1;
`else
    localparam PRESENT=0;
`endif
    reg clk=0, rst_n=0, miso=1;
    always #50 clk=~clk;
    initial #4000 rst_n=1;
    wire sck,cs,mosi;
    zx_top #(.ROMFILE("zx48.hex"),.COMPACT48(0),.MULTI(1),.TRDOS(1),
             .TRD_EN(1),.DIVMMC_EN(0),.DBG_STAT(0),.AUTO_NMI(0)) dut(
        .clk_27(clk),.rst_n(rst_n),.kbd_col_n(5'b11111),.ulpi_clk(1'b0),
        .ulpi_dir(1'b0),.ulpi_nxt(1'b0),.audio_l(16'd0),.audio_r(16'd0),
        .sd_miso(miso),.sd_clk(sck),.sd_cs(cs),.sd_mosi(mosi),.btn_nmi(1'b1));

    integer edges=0, clocks=0, blocks=0;
    reg [47:0] packet;
    reg [7:0] reply[0:518];
    task decode;
        integer i,j,c,lba;
        reg [15:0] crc;
        begin
            for(i=0;i<519;i=i+1) reply[i]=8'hff;
            lba=packet[39:8];
            case(packet[47:40])
                8'h40,8'h77: reply[1]=1;
                8'h48: begin reply[1]=1; {reply[2],reply[3],reply[4],reply[5]}=32'h1aa; end
                8'h69: reply[1]=0;
                8'h7a: begin reply[1]=0; {reply[2],reply[3],reply[4],reply[5]}=32'hc0ff8000; end
                8'h51: begin
                    reply[1]=0; reply[4]=8'hfe;
                    for(i=0;i<512;i=i+1) reply[5+i]=0;
                    // FAT16, 16000 sectors, two 32-sector FATs, root at 65.
                    if(lba==0) begin
                        reply[17]=2; reply[18]=2; reply[19]=1; reply[21]=2;
                        reply[22]=32; reply[24]=8'h80; reply[25]=8'h3e;
                        reply[27]=32; reply[515]=8'h55; reply[516]=8'haa;
                    end else if(lba==65) begin
                        {reply[5],reply[6],reply[7],reply[8]}="DISK";
                        {reply[9],reply[10],reply[11],reply[12]}="    ";
                        {reply[13],reply[14],reply[15],reply[16]}={"TRD",8'h20};
                        reply[31]=2; reply[35]=10; // cluster 2, size $0a0000
                    end else if(lba>=1 && lba<=3) begin
                        for(i=0;i<256;i=i+1) begin
                            c=(lba-1)*256+i;
                            {reply[6+2*i],reply[5+2*i]}=c==641 ? 16'hffff : c+1;
                        end
                    end else if(lba>=67 && lba<1347) begin
                        if(lba!=67+blocks) $fatal(1,"FAIL SD order %d",lba);
                        blocks=blocks+1;
                        for(i=0;i<512;i=i+1) reply[5+i]=i^lba^(i>=256 ? 8'ha5 : 0);
                    end else $fatal(1,"FAIL SD LBA %d",lba);
                    crc=0;
                    for(i=5;i<517;i=i+1) begin
                        crc=crc^{reply[i],8'd0};
                        for(j=0;j<8;j=j+1) crc=(crc<<1)^(crc[15] ? 16'h1021 : 0);
                    end
                    {reply[517],reply[518]}=crc;
                end
                default: $fatal(1,"FAIL SPI packet %h",packet);
            endcase
        end
    endtask
    always @(negedge cs) edges=0;
    always @(posedge sck) if(rst_n && !dut.trd_done) begin
        clocks=clocks+1;
        if(PRESENT && !cs) begin
            if(edges<48) packet={packet[46:0],mosi};
            edges=edges+1;
            if(edges==48) decode;
        end
    end
    always @(negedge sck or posedge cs) begin
        miso=1;
        if(PRESENT && !cs && edges>=48 && edges<48+519*8)
            miso=reply[(edges-48)/8][7-edges%8];
    end

    integer pc=16'h3d00;
    task emit(input [7:0] op);
        begin dut.g_models.memory.g_trdos.trdos_rom.mem[pc]=op; pc=pc+1; end
    endtask
    initial begin
        #1;
        dut.g_models.memory.g_basic48.basic48.mem[0]=8'hc3; // JP $3D00
        dut.g_models.memory.g_basic48.basic48.mem[1]=0;
        dut.g_models.memory.g_basic48.basic48.mem[2]=8'h3d;
        dut.g_models.memory.g_basic48.basic48.mem[16'h3d00]=8'h76;
        emit('h3e); emit('h3c); emit('hd3); emit('hff); // drive A, side 0
        emit('h3e); emit(2); emit('hd3); emit('h5f);   // sector 2
        emit('h3e); emit('h80); emit('hd3); emit('h1f);
        emit('hdb); emit('hff); emit('h87);           // IN A,($FF), ADD A,A
        emit('h38); emit(7);                          // JR C,done (INTRQ)
        emit('hf2); emit('h0c); emit('h3d);           // JP P,poll (no DRQ)
        emit('hdb); emit('h7f); emit('h18); emit('hf4); // IN data, JR poll
        emit('hdb); emit('h1f); emit('hd3); emit('hfe); // export status
        emit('h76);
    end
    integer bytes=0,writes=0,reads=0;
    reg prev_rd=0,entered=0;
    always @(posedge dut.video_clk) begin
        if(dut.svc_valid && dut.svc_ready) begin
            if(dut.svc_write) writes=writes+1; else reads=reads+1;
        end
        if(dut.cpu_rst_n) begin
            if(dut.trd_done!==1 || dut.disk_valid!==PRESENT || cs!==1 || sck!==0 || clocks<2104)
                $fatal(1,"FAIL handoff valid=%b blocks=%d clocks=%d",dut.disk_valid,blocks,clocks);
            if(dut.opcode_accept && dut.addr==16'h3d00) begin
                if(dut.trdos_eff!==PRESENT || dut.di!==(PRESENT ? 8'h3e : 8'h76))
                    $fatal(1,"FAIL ROM selection");
                entered=1;
                if(!PRESENT) begin $display("TRD-ABSENT PASS"); $finish; end
            end
            if(dut.io_rd && !prev_rd && dut.addr[7:0]==8'h7f) begin
                if(dut.di!==(bytes[7:0]^8'h43^8'ha5)) $fatal(1,"FAIL data %d %h",bytes,dut.di);
                bytes=bytes+1;
            end
            prev_rd=dut.io_rd;
            if(dut.io_wr && dut.addr[7:0]==8'hfe) begin
                if(!entered || blocks!=1280 || writes!=40960 || reads!=16 || bytes!=256 || dut.cpu_dout!==0)
                    $fatal(1,"FAIL blocks=%d writes=%d reads=%d bytes=%d status=%h",blocks,writes,reads,bytes,dut.cpu_dout);
                $display("TRD-SYSTEM PASS 655360 bytes SD, 256 bytes Z80"); $finish;
            end
        end
    end
    initial begin repeat(30000000) @(posedge dut.video_clk); $fatal(1,"FAIL timeout blocks=%d bytes=%d",blocks,bytes); end
endmodule
