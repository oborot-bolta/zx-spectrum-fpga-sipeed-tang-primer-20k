`timescale 1ns/1ps
`default_nettype none
module tb_sd_host;
    reg clk=0, rst_n=0, start=0, release_bus=0, miso=1, req=0;
    reg [31:0] lba, expected_lba;
    wire sck, cs, mosi, ready, failed, released, valid, complete;
    wire [7:0] data;
    reg pause_data=0;
    sd_host dut(clk,rst_n,start,release_bus,miso,sck,cs,mosi,
                ready,failed,released,req,lba,valid,data,complete,pause_data);
    always #19.841 clk = ~clk;

    localparam HC=0, SC=1, LEGACY=2, ABSENT=3, BAD_TOKEN=4, BAD_CRC=5;
    integer kind, edges, high_clocks, commands, expected_cmd, attempts;
    integer received, blocks, cycle, last_rise, last_fall;
    reg [47:0] packet;
    reg [7:0] reply [0:518];
    reg pending, prev_valid, reading;
    wire high_capacity = kind == HC || kind == BAD_TOKEN || kind == BAD_CRC;

    task fail;
        input [511:0] reason;
        begin
            $display("TEST_FAIL %0s time=%0t card=%0d cmd=%h edges=%0d bytes=%0d",
                     reason,$time,kind,packet,edges,received);
            $finish;
        end
    endtask
    function [7:0] payload;
        input integer index;
        begin
            payload = index[7:0] ^ (index[8] ? 8'hb6 : 8'h31) ^ expected_lba[7:0];
        end
    endfunction

    // Decode only external pins. One FF byte precedes every R1.
    task decode;
        integer j;
        reg [31:0] arg;
        begin
            commands = commands + 1;
            arg = packet[39:8];
            if (packet[47:40] !== (8'h40 | expected_cmd) || !packet[0])
                fail("command order/framing");
            for (j=0; j<519; j=j+1) reply[j] = 8'hff;
            reply[1] = 1;
            case (expected_cmd)
                0: begin
                    if (packet !== 48'h400000000095) fail("CMD0");
                    if (kind == ABSENT) reply[1] = 8'hff;
                    expected_cmd = 8;
                end
                8: begin
                    if (packet !== 48'h48000001aa87) fail("CMD8");
                    if (kind == LEGACY) reply[1] = 5;
                    else {reply[2],reply[3],reply[4],reply[5]} = 32'h1aa;
                    expected_cmd = 55;
                end
                55: begin
                    if (arg !== 0) fail("CMD55");
                    expected_cmd = 41;
                end
                41: begin
                    if (arg !== (kind == LEGACY ? 32'd0 : 32'h40000000)) fail("HCS");
                    attempts = attempts + 1;
                    if (attempts == 1) expected_cmd = 55;
                    else begin
                        reply[1] = 0;
                        expected_cmd = 58;
                    end
                end
                58: begin
                    if (arg !== 0) fail("CMD58");
                    reply[1] = 0;
                    {reply[2],reply[3],reply[4],reply[5]} =
                        high_capacity ? 32'hc0ff8000 : 32'h80ff8000;
                    expected_cmd = high_capacity ? 17 : 16;
                end
                16: begin
                    if (arg !== 512) fail("CMD16 length");
                    reply[1] = 0;
                    expected_cmd = 17;
                end
                17: begin
                    if (!pending || arg !== (high_capacity ? expected_lba : expected_lba << 9))
                        fail("unexpected CMD17 or wrong address");
                    reply[1] = 0;
                    reply[4] = kind == BAD_TOKEN ? 8'h0b : 8'hfe;
                    for (j=0; j<512; j=j+1) reply[5+j] = payload(j);
                    // Independent binascii.crc_hqx(payload, 0) vectors.
                    case (expected_lba[7:0])
                        8'h78: {reply[517],reply[518]} = 16'h7558;
                        8'h21: {reply[517],reply[518]} = 16'h7c94;
                        0: {reply[517],reply[518]} = 16'h3947;
                        42: {reply[517],reply[518]} = 16'h25d1; // bit flipped
                    endcase
                end
            endcase
        end
    endtask

    always @(posedge clk) cycle = cycle + 1;
    always @(negedge cs) if (rst_n) begin
        if (sck || high_clocks < (commands == 0 ? 80 : 8)) fail("CS setup/gap");
        high_clocks = 0;
        edges = 0;
        reading = expected_cmd == 17;
        packet = 0;
    end
    always @(posedge sck) if (rst_n) begin
        if (released) fail("SCK after handoff");
        if (!cs && cycle-last_fall < (reading ? 1 : 32)) fail("short low phase");
        last_rise = cycle;
        if (cs) begin
            high_clocks = high_clocks + 1;
            if (mosi !== 1) fail("MOSI during deselect");
        end else begin
            if (edges < 48) packet = {packet[46:0],mosi};
            else if (mosi !== 1) fail("MOSI during response");
            edges = edges + 1;
            if (edges == 48) decode;
        end
    end
    always @(negedge sck or posedge cs) begin
        miso = 1;
        if (rst_n) begin
            if (sck) fail("CS rose with SCK high");
            if (!cs) begin
                if (cycle-last_rise != (reading ? 1 : 32)) fail("SCK high duration");
                if (edges >= 48 && edges < 48+519*8)
                    miso = reply[(edges-48)/8][7-edges%8];
            end
            last_fall = cycle;
        end
    end

    always @(negedge clk) if (rst_n) begin
        if (valid) begin
            if (!pending || prev_valid || received >= 512 || !reading || cs ||
                edges != 48+(6+received)*8 || data !== payload(received))
                fail("byte strobe, position or content");
            received = received + 1;
        end
        prev_valid = valid;
        if (complete) begin
            if (!pending || valid || received != 512 || edges != 48+519*8)
                fail("block_done / CRC boundary");
            pending = 0;
            blocks = blocks + 1;
        end
        if (ready && (pending || failed || released || expected_cmd != 17))
            fail("unexpected ready");
    end

    task boot;
        input integer model;
        begin
            @(negedge clk); #1;
            rst_n = 0;
            kind = model;
            cycle = 0; last_fall = 0; high_clocks = 0; commands = 0;
            expected_cmd = 0; attempts = 0; pending = 0; prev_valid = 0;
            received = 0; blocks = 0; reading = 0; edges = 0;
            repeat (3) @(negedge clk);
            #1 rst_n = 1; start = 1;
            @(negedge clk); #1 start = 0;
        end
    endtask
    task request_block;
        input [31:0] sector;
        begin
            wait (ready);
            @(negedge clk); #1;
            pending = 1; received = 0;
            expected_lba = sector; lba = sector; req = 1;
            @(negedge clk); #1;
            req = 0; lba = ~sector;
            if (ready) fail("request ignored");
        end
    endtask
    task handoff;
        input error_expected;
        begin
            if (!error_expected) begin
                @(negedge clk); #1;
                high_clocks = 0;
                release_bus = 1;
            end
            wait (released);
            @(negedge clk); #1;
            if (high_clocks < 8) fail("missing trailing clocks");
            release_bus = 0; start = 1; req = 1;
            repeat (40) begin
                @(negedge clk);
                if ({released,failed,ready,sck,cs,mosi,valid,complete} !==
                    {1'b1,error_expected,6'b001100}) fail("pins/status after release");
            end
            start = 0; req = 0;
        end
    endtask
    integer model;
    initial begin
        for (model=HC; model<=LEGACY; model=model+1) begin
            boot(model);
            request_block(model == HC ? 32'h92345678 : 32'h00654321);
            repeat(32) begin
                @(negedge clk); #1;
                while (!(valid && (received%16==0))) begin @(negedge clk); #1; end
                pause_data=1;
                repeat(70) begin
                    @(negedge clk);
                    if (sck || cs || valid || complete) fail("SPI advanced during DDR pause");
                end
                #1 pause_data=0;
            end
            wait (ready);
            request_block(0);
            wait (ready);
            if (blocks != 2) fail("block count");
            handoff(0);
        end
        boot(ABSENT);
        handoff(1);
        if (commands != 1 || edges < 48+8*8) fail("no-card timeout");
        boot(BAD_TOKEN);
        request_block(42);
        handoff(1);
        if (received != 0) fail("data after error token");
        boot(BAD_CRC);
        request_block(42);
        handoff(1);
        if (received != 512 || blocks) fail("accepted corrupt data block");
        boot(HC);
        request_block(123);
        wait (received == 27);
        @(posedge sck);
        handoff(0);
        if (blocks || received != 27) fail("late data after abort");
        boot(HC);
        @(negedge cs);
        repeat (3) @(posedge sck);
        handoff(0);
        if (commands != 0) fail("abort during CMD0");
        $display("TEST_PASS sd_host SDHC SDSC-v2 SDSC-v1 absent bad-token abort handoff");
        $finish;
    end
    initial begin
        #80000000;
        fail("watchdog");
    end
endmodule
`default_nettype wire
