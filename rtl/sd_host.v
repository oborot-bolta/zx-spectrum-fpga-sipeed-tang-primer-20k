`default_nettype none
// Single-owner SD SPI reader. All control/data signals are in video_clk.
// Keep the pin mux on this master through released. Reset starts a new session.
module sd_host(
    input wire clk, rst_n, start, release_bus, sd_miso,
    output reg sd_clk, sd_cs,
    output wire sd_mosi, ready,
    output reg failed, released,
    input wire read_req,
    input wire [31:0] read_lba,
    output reg byte_valid,
    output reg [7:0] byte_data,
    output reg block_done,
    input wire pause_data
);
    localparam [3:0] IDLE=0, PRE=1, SELECT_CARD=2, SEND=3, R1=4,
                     EXTRA=5, GAP=6, AVAILABLE=7, TOKEN=8, DATA=9,
                     CRC=10, TAIL=11, PARK=12;
    localparam [2:0] C0=0, C8=1, C55=2, C41=3, C58=4, C16=5, C17=6;
    reg [3:0] state;
    reg [2:0] cmd;
    reg [17:0] count;
    reg [11:0] retries;
    reg v2, hc, fast;
    reg [31:0] address;
    assign ready = state == AVAILABLE && !release_bus;

    // Generate fixed packets byte-wise. Only CMD17 needs a saved argument.
    reg [7:0] tx;
    always @* begin
        tx = 8'hff;
        if (state == SEND) begin
            tx = 0;
            case (count[2:0])
                0: case (cmd)
                    C0:  tx = 8'h40;
                    C8:  tx = 8'h48;
                    C55: tx = 8'h77;
                    C41: tx = 8'h69;
                    C58: tx = 8'h7a;
                    C16: tx = 8'h50;
                    default: tx = 8'h51;
                endcase
                1: if (cmd == C17) tx = address[31:24];
                   else if (cmd == C41 && v2) tx = 8'h40;
                2: if (cmd == C17) tx = address[23:16];
                3: if (cmd == C17) tx = address[15:8];
                   else if (cmd == C8) tx = 1;
                   else if (cmd == C16) tx = 2;
                4: if (cmd == C17) tx = address[7:0];
                   else if (cmd == C8) tx = 8'haa;
                default: tx = cmd == C0 ? 8'h95 : cmd == C8 ? 8'h87 : 8'h01;
            endcase
        end
    end

    // Mode 0. SCK is an output only. Never truncate a high half-period.
    reg running, byte_done;
    reg [4:0] div;
    reg [2:0] bit_no;
    reg [7:0] shift, rx;
    // CRC16-CCITT, MSB first. Including the received CRC yields zero.
    reg [15:0] crc16;
    always @(posedge clk) begin
        if (state == TOKEN) crc16 <= 0;
        else if ((state == DATA || state == CRC) && running && !sd_clk && (fast || &div))
            crc16 <= {crc16[14:0],1'b0} ^ ((crc16[15] ^ sd_miso) ? 16'h1021 : 16'd0);
    end
    assign sd_mosi = shift[7];
    wire transfer = state != IDLE && state != SELECT_CARD &&
                    state != AVAILABLE && state != PARK;
    wire abort_req = release_bus && state != TAIL && state != PARK;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            running <= 0;
            byte_done <= 0;
            sd_clk <= 0;
            shift <= 8'hff;
            div <= 0;
            bit_no <= 0;
            rx <= 0;
        end else begin
            byte_done <= 0;
            if (running) begin
                div <= div + 1'b1;
                if (fast || &div) begin
                    sd_clk <= !sd_clk;
                    if (!sd_clk) rx <= {rx[6:0],sd_miso};
                    else begin
                        shift <= {shift[6:0],1'b1};
                        bit_no <= bit_no + 1'b1;
                        if (&bit_no) begin
                            running <= 0;
                            byte_done <= 1;
                        end
                    end
                end
            end else if (transfer && !byte_done && !abort_req &&
                         !((state == DATA || state == CRC) && pause_data)) begin
                // Let the sequencer consume rx before loading the next tx.
                shift <= tx;
                div <= 0;
                running <= 1;
            end
        end
    end

    task fail_card;
        begin
            failed <= 1;
            sd_cs <= 1;
            state <= TAIL;
        end
    endtask
    task next_cmd;
        input [2:0] next_id;
        begin
            cmd <= next_id;
            sd_cs <= 1;
            state <= GAP;
        end
    endtask

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            sd_cs <= 1;
            failed <= 0;
            released <= 0;
            byte_valid <= 0;
            block_done <= 0;
            fast <= 0;
            v2 <= 0;
            hc <= 0;
            retries <= 0;
            cmd <= C0;
            count <= 0;
        end else begin
            byte_valid <= 0;
            block_done <= 0;
            if (abort_req) begin
                if (!running) begin
                    sd_cs <= 1;
                    state <= TAIL;
                end
            end else case (state)
                IDLE: if (start) state <= PRE;
                // 256 FF bytes at 393.75 kHz also allow >5 ms for power up.
                PRE: if (byte_done) begin
                    count <= count + 1'b1;
                    if (&count[7:0]) state <= SELECT_CARD;
                end
                SELECT_CARD: begin
                    sd_cs <= 0;
                    count <= 0;
                    state <= SEND;
                end
                SEND: if (byte_done) begin
                    if (count[2:0] == 5) begin
                        count <= 0;
                        state <= R1;
                    end else count <= count + 1'b1;
                end
                R1: if (byte_done) begin
                    if (rx[7]) begin
                        if (&count[3:0]) fail_card;
                        else count <= count + 1'b1;
                    end else begin
                        count <= 0;
                        case (cmd)
                            C0: if (rx == 1) next_cmd(C8); else fail_card;
                            C8: if (rx == 1) begin
                                v2 <= 1;
                                state <= EXTRA;
                            end else if (rx == 5) next_cmd(C55); // SD v1
                            else fail_card;
                            C55: if (rx <= 1) next_cmd(C41); else fail_card;
                            C41: if (rx == 0) next_cmd(C58);
                            else if (rx == 1 && !(&retries)) begin
                                retries <= retries + 1'b1;
                                next_cmd(C55);
                            end else fail_card;
                            C58: if (rx == 0) state <= EXTRA; else fail_card;
                            C16: if (rx == 0) next_cmd(C17); else fail_card;
                            C17: if (rx == 0) state <= TOKEN; else fail_card;
                            default: fail_card;
                        endcase
                    end
                end
                EXTRA: if (byte_done) begin
                    count <= count + 1'b1;
                    if (cmd == C8) begin
                        if (count[1:0] == 2 && rx[3:0] != 1) fail_card;
                        if (count[1:0] == 3) begin
                            if (rx == 8'haa) next_cmd(C55); else fail_card;
                        end
                    end else begin
                        if (count[1:0] == 0) begin
                            if (!rx[7]) fail_card; // OCR power-up status
                            hc <= v2 && rx[6];
                        end
                        if (count[1:0] == 3) next_cmd(hc ? C17 : C16);
                    end
                end
                GAP: if (byte_done) begin
                    if (cmd == C17) begin
                        fast <= 1;
                        state <= AVAILABLE;
                    end else state <= SELECT_CARD;
                end
                AVAILABLE: if (read_req) begin
                    if (!hc && |read_lba[31:23]) fail_card;
                    else begin
                        address <= hc ? read_lba : {read_lba[22:0],9'b0};
                        state <= SELECT_CARD;
                    end
                end
                TOKEN: if (byte_done) begin
                    if (rx == 8'hfe) begin
                        state <= DATA;
                        count <= 0;
                    end else if (rx != 8'hff || &count) fail_card;
                    else count <= count + 1'b1;
                end
                DATA: if (byte_done) begin
                    byte_data <= rx;
                    byte_valid <= 1;
                    count <= count + 1'b1;
                    if (&count[8:0]) state <= CRC;
                end
                CRC: if (byte_done) begin
                    count <= count + 1'b1;
                    if (count[0] && crc16 != 0) fail_card;
                    else if (count[0]) begin
                        block_done <= 1;
                        next_cmd(C17);
                    end
                end
                TAIL: if (byte_done) begin
                    released <= 1;
                    state <= PARK;
                end
                PARK: state <= PARK;
                default: fail_card;
            endcase
        end
    end
endmodule

// F12-only boot. Reproduce trd_boot(PRELOAD=0) + sd_host cycle for cycle.
// T0 accepts start, T2 launches FF, T34..514 toggle SCK, T516 releases CPU.
module sd_park(input wire clk, rst_n, start, output reg sck, done);
    reg [9:0] ticks;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ticks <= 0;
            sck <= 0;
            done <= 0;
        end else if (!done && (start || ticks != 0)) begin
            ticks <= ticks + 1'b1;
            if (ticks[4:0] == 5'd2) sck <= ticks[5];
            if (ticks == 10'd516) done <= 1;
        end
endmodule
`default_nettype wire
