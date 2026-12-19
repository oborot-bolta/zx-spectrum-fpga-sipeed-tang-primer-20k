`default_nettype none
// One cold boot per reset. All ports use clk (div_ram CPU side, svc_write=1).
// Stream speculative lines into the private DDR image. Only successful CRCs,
// all write completions and the final EOC can make those lines visible.
module trd_boot #(
    parameter [26:0] TIMEOUT = 27'd100000000,
    parameter [15:0] ROOT_LIMIT = 16'd4096,
    parameter PRELOAD = 1'b1
)(
    input wire clk, rst_n, start, ready, failed, released,
    input wire byte_valid, input wire [7:0] byte_data,
    input wire block_done, svc_ready, svc_done,
    output wire host_start, release_bus, read_req,
    output reg [31:0] read_lba,
    output reg svc_valid,
    output wire [10:0] svc_bank,
    output wire [8:0] svc_line,
    output reg [127:0] svc_wdata,
    output reg disk_valid, done,
    output wire pause_data
);
    localparam IDLE=0, START=1, REQUEST=2, RECEIVE=3, CHECK=4,
               LIMIT=5, RESERVED=6, TABLE=7, ROOT=8, CLUSTER=9,
               SCALE=10, ADDRESS=11, NEXT=12, OFFER=13, ACK=14,
               GIVE=15, FINISH=16, PARTITION=17;
    localparam BOOT=0, DIR=1, FAT=2, DATA=3;
    reg [4:0] state;
    reg [1:0] kind;
    reg [26:0] timer;
    reg [9:0] count;
    reg [15:0] line_no;
    reg file_mode, full_image;
    assign svc_bank = {4'b0010,line_no[15:9]};
    assign svc_line = line_no[8:0];
    assign host_start = state == START;
    assign read_req = state == REQUEST && !failed;
    assign release_bus = state == GIVE && !released;

    wire receiving = state == RECEIVE && byte_valid && !count[9];
    // Stop at the low SCK boundary before the next byte (including CRC).
    wire line_end = receiving && kind == DATA && (&count[3:0]);
    assign pause_data = line_end || state == OFFER || state == ACK;
    always @(posedge clk)
        if (receiving && kind == DATA) svc_wdata <= {byte_data,svc_wdata[127:8]};

    // Little-endian sliding window, including the current byte.
    reg [23:0] history;
    wire [31:0] word_in = {byte_data,history};
    wire [15:0] half_in = word_in[31:16];
    reg signature, bps_ok, part_type, part_found, fats_ok, two_fats;
    reg [31:0] part_start, part_size, total;
    reg [7:0] spc;
    reg [15:0] reserved, entries;
    reg fat32, size_ok, flags_ok, use_second;
    reg [21:0] fat_size;
    reg [27:0] root_cluster, entry_cluster, link, cluster;
    reg match, found, ended, exact_size;
    wire [8:0] link_end = fat32 ? {cluster[6:0],2'b11} : {cluster[7:0],1'b1};
    wire eoc = fat32 ? link >= 28'hffffff8 : link >= 28'h000fff8;
    wire [20:0] fat_offset = fat32 ? cluster[27:7] : {1'b0,cluster[27:8]};

    always @(posedge clk) begin
        if (state == REQUEST) begin
            if (kind == BOOT) part_found <= 0;
            found <= 0;
            ended <= 0;
        end
        if (receiving) begin
            history <= word_in[31:8];
            case (kind)
                BOOT: begin
                    case (count)
                        12: bps_ok <= half_in == 512;
                        13: spc <= byte_data;
                        15: reserved <= half_in;
                        16: begin
                            fats_ok <= byte_data == 1 || byte_data == 2;
                            two_fats <= byte_data == 2;
                        end
                        18: entries <= half_in;
                        20: total <= {16'd0,half_in};
                        23: begin
                            fat32 <= half_in == 0;
                            fat_size <= {6'd0,half_in};
                            size_ok <= 1;
                        end
                        35: if (total == 0) total <= word_in;
                        39: if (fat32) begin
                            size_ok <= word_in[31:22] == 0;
                            fat_size <= word_in[21:0];
                        end
                        40: begin
                            use_second <= fat32 && byte_data[7] && byte_data[3:0] == 1;
                            flags_ok <= !byte_data[7] || byte_data[3:0] == 0 ||
                                        (two_fats && byte_data[3:0] == 1);
                        end
                        47: root_cluster <= word_in[27:0];
                        450,466,482,498: part_type <= byte_data == 4 || byte_data == 6 ||
                            byte_data == 8'h0e || byte_data == 8'h0b || byte_data == 8'h0c;
                        457,473,489,505: if (!part_found) part_start <= word_in;
                        461,477,493,509: if (!part_found && part_type && part_start != 0 && word_in != 0) begin
                            part_found <= 1;
                            part_size <= word_in;
                        end
                        511: signature <= half_in == 16'haa55;
                    endcase
                end
                DIR: if (!ended && !found) case (count[4:0])
                    0: if (byte_data == 0) ended <= 1;
                    3: match <= word_in == 32'h4b534944; // DISK
                    7: match <= match && word_in == 32'h20202020;
                    11: match <= match && word_in[23:0] == 24'h445254 && !(| (byte_data & 8'h18));
                    21: entry_cluster[27:16] <= fat32 ? half_in[11:0] : 12'd0;
                    27: entry_cluster[15:0] <= half_in;
                    31: begin
                        found <= match;
                        exact_size <= word_in == 32'd655360;
                    end
                endcase
                FAT: if (count[8:0] == link_end)
                    link <= fat32 ? word_in[27:0] : {12'd0,half_in};
            endcase
        end
    end

    reg [31:0] limit_lba, fat_base, data_base, offset;
    reg [15:0] root_left;
    reg [7:0] scale_by, sectors_left;
    reg second, in_partition;
    // Share the LBA adder across layout, cluster and FAT calculations.
    reg [31:0] lhs, rhs;
    always @* begin
        lhs = read_lba;
        rhs = 1;
        case (state)
            LIMIT: rhs = total;
            RESERVED: rhs = {16'd0,reserved};
            TABLE: rhs = {10'd0,fat_size};
            ROOT: rhs = {20'd0,entries[15:4]};
            ADDRESS: begin lhs = data_base; rhs = offset; end
            NEXT: if (full_image || sectors_left == 1) begin
                lhs = fat_base;
                rhs = {11'd0,fat_offset};
            end
        endcase
    end
    wire [32:0] sum = {1'b0,lhs} + {1'b0,rhs};
    wire bad_addr = sum[32] || sum[31:0] >= limit_lba;
    wire waiting = state == REQUEST || state == RECEIVE || state == OFFER || state == ACK;
    wire progress = (state == REQUEST && ready) || (state == RECEIVE && (byte_valid || block_done)) ||
                    (state == OFFER && svc_ready) || (state == ACK && svc_done);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            disk_valid <= 0;
            done <= 0;
            svc_valid <= 0;
            timer <= 0;
            line_no <= 0;
            read_lba <= 0;
            in_partition <= 0;
            kind <= BOOT;
            file_mode <= 0;
            full_image <= 0;
            limit_lba <= 32'hffffffff;
        end else begin
            // Even on abort an outstanding offer cannot be withdrawn.
            if (svc_valid && svc_ready) svc_valid <= 0;
            if (!waiting || progress) timer <= 0;
            else timer <= timer + 1'b1;
            if (state != IDLE && state != FINISH && state != GIVE &&
                (failed || (waiting && !progress && timer == TIMEOUT))) begin
                disk_valid <= 0;
                state <= GIVE;
            end else case (state)
                // F12-only mode still parks the SPI master via TAIL/PARK.
                IDLE: if (start) state <= PRELOAD ? START : GIVE;
                START: state <= REQUEST;
                REQUEST: if (ready) begin
                    count <= 0;
                    state <= RECEIVE;
                end
                RECEIVE: if (block_done) begin
                    state <= count == 512 && !byte_valid ? CHECK : GIVE;
                end else if (byte_valid) begin
                    if (count[9]) state <= GIVE;
                    else begin
                        count <= count + 1'b1;
                        if (line_end) begin
                            svc_valid <= 1;
                            state <= OFFER;
                        end
                    end
                end
                CHECK: case (kind)
                    BOOT: if (!signature) state <= GIVE;
                    else if (!bps_ok || spc == 0 || (spc & (spc-1'b1)) != 0 ||
                             reserved == 0 || !fats_ok || !size_ok || fat_size == 0 ||
                             total == 0 || total > limit_lba ||
                             (fat32 ? (entries != 0 || !flags_ok) : (entries == 0 || entries[3:0] != 0))) begin
                        state <= PARTITION;
                    end else state <= LIMIT;
                    DIR: if (found) begin
                        file_mode <= 1;
                        cluster <= entry_cluster;
                        state <= exact_size ? CLUSTER : GIVE;
                    end else if (ended || root_left <= 1) state <= PARTITION;
                    else begin
                        root_left <= root_left - 1'b1;
                        if (fat32) state <= NEXT;
                        else begin
                            read_lba <= sum[31:0];
                            state <= REQUEST;
                        end
                    end
                    FAT: if (full_image || eoc) begin
                        disk_valid <= full_image && eoc;
                        state <= file_mode ? GIVE : PARTITION;
                    end else begin
                        cluster <= link;
                        state <= CLUSTER;
                    end
                    DATA: state <= NEXT;
                endcase
                // Keep the LBA0 partition candidate through layout validation.
                PARTITION: if (part_found && !in_partition && !file_mode) begin
                    kind <= BOOT;
                    in_partition <= 1;
                    read_lba <= part_start;
                    limit_lba <= part_size;
                    state <= REQUEST;
                end else state <= GIVE;
                LIMIT: begin
                    limit_lba <= sum[31:0];
                    state <= sum[32] ? GIVE : RESERVED;
                end
                RESERVED: begin
                    fat_base <= sum[31:0];
                    read_lba <= sum[31:0];
                    second <= two_fats;
                    state <= bad_addr ? PARTITION : TABLE;
                end
                TABLE: begin
                    if (second && use_second) fat_base <= sum[31:0];
                    read_lba <= sum[31:0];
                    second <= 0;
                    state <= bad_addr ? PARTITION : (second ? TABLE : ROOT);
                end
                ROOT: begin
                    kind <= DIR;
                    root_left <= fat32 ? ROOT_LIMIT : {4'd0,entries[15:4]};
                    data_base <= sum[31:0];
                    cluster <= root_cluster;
                    state <= bad_addr ? PARTITION : (fat32 ? CLUSTER : REQUEST);
                end
                CLUSTER: begin
                    offset <= {4'd0,cluster} - 2;
                    scale_by <= spc;
                    sectors_left <= spc;
                    if (cluster < 2 || cluster >= (fat32 ? 28'hffffff0 : 28'h000fff0) ||
                        fat_offset >= fat_size) state <= PARTITION;
                    else state <= SCALE;
                end
                SCALE: if (scale_by == 1) state <= ADDRESS;
                else begin
                    offset <= offset << 1;
                    scale_by <= scale_by >> 1;
                    if (offset[31]) state <= PARTITION;
                end
                ADDRESS: begin
                    read_lba <= sum[31:0];
                    kind <= file_mode ? DATA : DIR;
                    state <= bad_addr ? PARTITION : REQUEST;
                end
                NEXT: begin
                    read_lba <= sum[31:0];
                    sectors_left <= sectors_left - 1'b1;
                    if (full_image || sectors_left == 1) kind <= FAT;
                    state <= bad_addr ? GIVE : REQUEST;
                end
                OFFER: if (svc_ready) state <= ACK;
                ACK: if (svc_done) begin
                    if (line_no == 40959) full_image <= 1;
                    else line_no <= line_no + 1'b1;
                    state <= RECEIVE;
                end
                GIVE: begin
                    if (failed) disk_valid <= 0;
                    if (released) begin done <= 1; state <= FINISH; end
                end
                FINISH: state <= FINISH;
                default: state <= GIVE;
            endcase
        end
    end
endmodule
`default_nettype wire
