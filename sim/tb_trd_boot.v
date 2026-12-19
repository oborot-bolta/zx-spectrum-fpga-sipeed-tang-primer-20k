`timescale 1ns/1ps
`default_nettype none
module tb_trd_boot;
    reg clk=0, rst_n=0, start=0, ready=0, failed=0, released=0;
    reg byte_valid=0, block_done=0, svc_ready=0, svc_done=0;
    reg [7:0] byte_data=0;
    wire host_start, release_bus, read_req, svc_valid, disk_valid, done, pause_data;
    wire [31:0] read_lba;
    wire [10:0] svc_bank;
    wire [8:0] svc_line;
    wire [127:0] svc_wdata;
    trd_boot #(.TIMEOUT(40), .ROOT_LIMIT(8)) dut(
        .clk(clk), .rst_n(rst_n), .start(start), .ready(ready),
        .failed(failed), .released(released), .byte_valid(byte_valid),
        .byte_data(byte_data), .block_done(block_done), .svc_ready(svc_ready),
        .svc_done(svc_done), .host_start(host_start), .release_bus(release_bus),
        .read_req(read_req), .read_lba(read_lba), .svc_valid(svc_valid),
        .svc_bank(svc_bank), .svc_line(svc_line), .svc_wdata(svc_wdata),
        .disk_valid(disk_valid), .done(done), .pause_data(pause_data));
    always #5 clk=~clk;

    localparam OK16=0, OK32=1, EXTRA=2, SHORT=3, BAD=4, SIZE=5,
               ABSENT=6, SILENT=7, TRUNC=8, LONG_FRAME=9, STALL=10,
               NO_ACK=11, NO_FILE=12, LOST_BLOCK=13, FAKE_BPB=14,
               FAKE_ROOT=15, FAKE_CLUSTER=16, FAKE_DIR=17, FAKE_EOC=18, CRC_FAIL=19;
    integer test_id, rows, acks, delay_left, starts, reads, lane, available;
    reg stalled, eoc_sent, auto_release;
    reg [147:0] held;
    reg [7:0] buf_sd [0:512];

    task fail;
        input [8*64-1:0] why;
        begin
            $display("FAIL case=%0d t=%0t reads=%0d rows=%0d ack=%0d %0s",
                     test_id,$time,reads,rows,acks,why);
            $finish;
        end
    endtask
    function [7:0] pattern;
        input integer p;
        begin pattern = p ^ (p>>8) ^ ((p>>16)*37); end
    endfunction

    // A delayed completion and a varying ready. No combinational response.
    always @(posedge clk) begin
        if (!rst_n) begin
            rows=0; acks=0; delay_left=0; starts=0; stalled=0;
            svc_ready <= 0; svc_done <= 0;
        end else begin
            if (host_start) starts=starts+1;
            if (disk_valid && (!eoc_sent || acks != 40960)) fail("premature disk_valid");
            if (done && !released) fail("done before SD released");
            if (stalled && ({svc_valid,svc_bank,svc_line,svc_wdata} !== {1'b1,held}))
                fail("service offer changed under backpressure");
            stalled=svc_valid && !svc_ready;
            held={svc_bank,svc_line,svc_wdata};
            svc_ready <= svc_valid && test_id != STALL && !svc_ready;
            svc_done <= 0;
            if (svc_valid && rows != acks) fail("second outstanding line");
            if (svc_valid && svc_ready) begin
                if (rows >= available || rows >= 40960 || svc_bank !== (256+rows/512) ||
                    svc_line !== (rows%512)) fail("unexpected service address/count");
                for (lane=0;lane<16;lane=lane+1)
                    if (svc_wdata[8*lane+:8] !== pattern(rows*16+lane)) fail("wrong line data");
                rows=rows+1;
                if (test_id != NO_ACK) delay_left=2+(rows%5);
            end else if (delay_left>0) begin
                delay_left=delay_left-1;
                if (delay_left==0) svc_done <= 1;
            end
            if (svc_done) acks=acks+1;
        end
    end

    task clear_sector;
        integer i;
        begin for (i=0;i<=512;i=i+1) buf_sd[i]=0; end
    endtask
    task put32;
        input integer p;
        input [31:0] v;
        begin {buf_sd[p+3],buf_sd[p+2],buf_sd[p+1],buf_sd[p]}=v; end
    endtask
    // Enter and leave on falling edges. Explicitly check each expected CMD17.
    task request;
        input [31:0] lba;
        begin
            while (!read_req) begin
                if (release_bus || done) fail("early abort");
                @(negedge clk);
            end
            if (acks != available || read_lba !== lba) begin
                $display("expected LBA=%0d actual=%0d",lba,read_lba);
                fail("wrong LBA or read before drain");
            end
            repeat(2) begin
                @(negedge clk);
                if (!read_req || read_lba !== lba) fail("request changed before acceptance");
            end
            ready=1; @(negedge clk); ready=0; reads=reads+1;
        end
    endtask
    task send_sector;
        input [31:0] lba;
        input integer length;
        integer j;
        begin
            request(lba);
            for (j=0;j<length;j=j+1) begin
                if (read_req || release_bus) fail("unexpected command during block");
                byte_valid=1; byte_data=buf_sd[j]; @(negedge clk);
                byte_valid=0; #1; // let combinational line_end settle after the pulse
                if (pause_data) begin
                    if (j%16!=15 || !svc_valid) fail("misaligned pause");
                    available=available+1;
                    while (pause_data && !release_bus) @(negedge clk);
                    if (release_bus) begin
                        if (test_id!=STALL && test_id!=NO_ACK) fail("unexpected abort");
                        disable send_sector;
                    end
                end
            end
            if (test_id==CRC_FAIL && lba==73) begin
                failed=1; auto_release=1; repeat(3) @(negedge clk); released=1;
                disable send_sector;
            end
            byte_valid=0; block_done=1; @(negedge clk); block_done=0;
        end
    endtask
    task finish_case;
        input integer expected;
        input success;
        begin
            while (!release_bus && !released) begin
                if (read_req && test_id != SILENT) fail("unexpected extra read");
                @(negedge clk);
            end
            repeat(4) begin
                if (!auto_release && release_bus !== 1) fail("release request dropped");
                @(negedge clk);
            end
            released=1;
            repeat(4) @(negedge clk);
            if (starts != 1 || done !== 1 || disk_valid !== success || release_bus || read_req ||
                rows != expected || acks != expected-(test_id==NO_ACK)) fail("terminal state/count");
            if (test_id==STALL && !svc_valid) fail("withdrew stalled write on abort");
            $display("case=%0d reads=%0d writes=%0d acknowledgements=%0d valid=%b",
                     test_id,reads,rows,acks,disk_valid);
        end
    endtask

    // FAT16 superfloppy: two 32-sector FATs, two root sectors, SPC=2.
    // FAT32: second MBR slot, root chain 2 -> 130, SPC=1, high file cluster bits.
    task boot_sector;
        input is32;
        begin
            clear_sector;
            buf_sd[12]=2; buf_sd[13]=is32 ? 1 : 2;
            buf_sd[14]=is32 ? 32 : 1; buf_sd[16]=is32 ? 1 : 2;
            if (is32) begin
                put32(32,100000); put32(36,800); put32(44,2);
                buf_sd[16]=2; buf_sd[40]=8'h81;
            end else begin
                buf_sd[17]=32; put32(19,16000); buf_sd[22]=32;
            end
            buf_sd[510]=8'h55; buf_sd[511]=8'haa;
        end
    endtask
    task directory;
        input is32;
        integer i;
        begin
            if (is32) begin
                clear_sector;
                buf_sd[466]=8'h0c; put32(470,2048); put32(474,100000);
                // MBR code resembles a BPB, but has zero volume size.
                buf_sd[12]=2; buf_sd[13]=1; buf_sd[14]=32; buf_sd[16]=2;
                buf_sd[510]=8'h55; buf_sd[511]=8'haa;
                send_sector(0,512);
            end
            boot_sector(is32);
            send_sector(is32 ? 2048 : 0,512);
            clear_sector;
            for (i=0;i<512;i=i+32) buf_sd[i]=8'he5;
            send_sector(is32 ? 3680 : 65,512);
            if (is32) begin
                clear_sector; put32(8,130); send_sector(2880,512);
            end
            clear_sector;
            if (test_id != NO_FILE) begin
                for (i=0;i<=32;i=i+32) begin
                    put32(i,32'h4b534944); put32(i+4,32'h20202020);
                    put32(i+8,{8'h20,"DRT"}); // little endian bytes T R D attr
                end
                buf_sd[11]=8'h10; // matching directory must be skipped
                buf_sd[52]=is32 ? 1 : 0; buf_sd[58]=5;
                put32(60,test_id==SIZE ? 655359 : 655360);
            end
            send_sector(is32 ? 3808 : 66,512);
        end
    endtask
    task image;
        input is32;
        integer s,j,c,spc,link_value;
        begin
            spc=is32 ? 1 : 2;
            for (s=0;s<1280;s=s+1) begin
                c=(is32 ? 65541 : 5)+3*(s/spc);
                for (j=0;j<512;j=j+1) buf_sd[j]=pattern(s*512+j);
                send_sector((is32 ? 3680 : 67)+(c-2)*spc+s%spc,512);
                if (test_id==STALL || test_id==NO_ACK || test_id==CRC_FAIL) disable image;
                if ((s+1)%spc==0) begin
                    clear_sector;
                    link_value=c+3;
                    if (test_id==SHORT || (s==1279 && test_id!=EXTRA)) link_value=32'hffffffff;
                    if (test_id==BAD) link_value=16'hfff7;
                    if (is32) begin
                        put32((c%128)*4,link_value | 32'ha0000000);
                        send_sector(2880+c/128,512);
                    end else begin
                        buf_sd[(c%256)*2]=link_value[7:0];
                        buf_sd[(c%256)*2+1]=link_value[15:8];
                        send_sector(1+c/256,512);
                    end
                    if (test_id==SHORT || test_id==BAD) disable image;
                    if (s==1279 && test_id!=EXTRA) eoc_sent=1;
                end
            end
        end
    endtask
    initial begin
        for (test_id=0;test_id<=CRC_FAIL;test_id=test_id+1) begin
            rst_n=0; released=0; failed=0; reads=0; available=0; eoc_sent=0; auto_release=0;
            repeat(3) @(negedge clk);
            rst_n=1; start=1; @(negedge clk); start=0;
            case (test_id)
                ABSENT: begin
                    repeat(4) @(negedge clk);
                    failed=1; auto_release=1; repeat(3) @(negedge clk); released=1;
                    finish_case(0,0);
                end
                SILENT: begin repeat(3) @(negedge clk); finish_case(0,0); end
                TRUNC,LONG_FRAME: begin
                    boot_sector(0); send_sector(0,test_id==TRUNC ? 511 : 513); finish_case(0,0);
                end
                LOST_BLOCK: begin request(0); finish_case(0,0); end
                FAKE_BPB,FAKE_ROOT,FAKE_CLUSTER,FAKE_DIR,FAKE_EOC: begin
                    boot_sector(test_id!=FAKE_ROOT);
                    if (test_id==FAKE_BPB) put32(32,32);
                    if (test_id==FAKE_ROOT) put32(19,67);
                    if (test_id==FAKE_CLUSTER) put32(44,0);
                    buf_sd[466]=8'h0c; put32(470,2048); put32(474,100000);
                    send_sector(0,512);
                    if (test_id==FAKE_DIR) begin clear_sector; send_sector(1632,512); end
                    if (test_id==FAKE_EOC) begin
                        clear_sector;
                        for (lane=0;lane<512;lane=lane+32) buf_sd[lane]=8'he5;
                        send_sector(1632,512);
                        clear_sector; put32(8,32'h0fffffff); send_sector(832,512);
                    end
                    boot_sector(0); send_sector(2048,512);
                    clear_sector; send_sector(2113,512);
                    finish_case(0,0);
                end
                default: begin
                    directory(test_id==OK32);
                    if (test_id!=SIZE && test_id!=NO_FILE) image(test_id==OK32);
                    case (test_id)
                        OK16,OK32: finish_case(40960,1);
                        EXTRA: finish_case(40960,0);
                        SHORT,BAD: finish_case(64,0);
                        NO_ACK: finish_case(1,0);
                        CRC_FAIL: finish_case(32,0);
                        default: finish_case(0,0);
                    endcase
                end
            endcase
        end
        $display("TEST_PASS trd_boot");
        $finish;
    end
    initial begin #150000000; fail("watchdog"); end
endmodule
`default_nettype wire
