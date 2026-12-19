`default_nettype none
// video_clk only. Share the mailbox reset. TRD keeps priority at each new
// offer. Once offered, the owner and payload stay fixed through acceptance.
// GS owns banks 416..511 exclusively. Byte offset zero is bank 416.
// Hold gs_req and payload through !gs_wait, then drop gs_req for >=1 clk.
// Out-of-range reads return FF, writes are discarded and gs_error is high.
//
// Eight direct-mapped slots, one 16-byte DDR line each.  The slot index is a
// pure function of the physical address, never of the client, so the loader
// and the GS CPU go through the same map and neither can hide a byte from the
// other:
//   $00000-$07FFF  BIOS image (page 0)   -> 0 or 1   by addr[6]^addr[7]
//   $0A000-$0BFFF  page 1 / DAC samples  -> 4..7     by addr[9:8]
//   everything else (RAM/TRD pages)      -> 2 or 3   by addr[8]
// Every index bit is part of the tag, so two different lines never share a
// slot with a matching tag: a hit is always the line that was asked for.
module gs_service(
    input wire clk, rst_n,
    input wire ddr_fault, // sticky div_ram.st_stat[7], also abort TRD clients externally
    input wire gs_req, gs_write,
    input wire [20:0] gs_addr,
    input wire [7:0] gs_din,
    output wire gs_wait, gs_error,
    output wire [7:0] gs_dout,
    output wire gs_idle,       // no request and no service transaction
    input wire tr_valid, tr_write,
    input wire [10:0] tr_bank,
    input wire [8:0] tr_line,
    input wire [127:0] tr_wdata,
    output wire tr_ready, tr_done,
    output wire [127:0] tr_rdata,
    output wire svc_valid, svc_write,
    output wire [10:0] svc_bank,
    output wire [8:0] svc_line,
    output wire [127:0] svc_wdata,
    input wire svc_ready, svc_done,
    input wire [127:0] svc_rdata
);
    localparam IDLE=3'd0, WB=3'd1, FETCH=3'd2, COMPLETE=3'd3, STORE=3'd4,
               FILL=3'd5, CLR=3'd6;
    reg [2:0] state;
    reg busy, owner_gs, held_gs;
    // Slot s is the line lines[{s,7'd0} +: 128], its tag is tags[{s,4'd0} +: 16]
    // and vld[s] says the tag means something.  Lines and tags have no reset
    // (as the single line before them): vld alone decides what is a hit.
    // `lines` is a wire: the storage itself is one 8-bit register per byte lane
    // (see the store write port below).  Both read ports select through
    // explicit two-stage muxes with constant slices: the 1024-bit vector is
    // never used as a variable part-select.
    wire [1023:0] lines;
    reg [127:0] tags;
    reg [7:0] vld;
    // Write-back for the RAM pages; page 0 (BIOS image, written only by the
    // .gsload loader) stays write-through through STORE: $AC raises bios_ok
    // at once and the copy in DDR must already be complete even if the ZX is
    // reset before any eviction.  A slot written through the CPU is dirty and
    // differs from DDR until evicted; on a miss a dirty victim is written back
    // first (state WB).
    reg [7:0] dirty;
    reg [15:0] wb_tag;
    // Payload of the request accepted in IDLE.  The owner may disappear
    // before the DDR answers (a $51 resets the GS CPU in the middle of a read
    // miss), so write/enable/byte offset/slot must be latched with the tag;
    // taking them live at gs_done would put another client's byte into this
    // line, and a live address in COMPLETE would return a foreign byte.
    reg [2:0] idx_q;
    reg [15:0] tag_q;
    reg [6:0] bit_q;
    reg wr_q;
    reg [7:0] din_q;
    reg page0_q;
    reg [127:0] fill_q;
    reg [2:0] fill_cnt;
    reg [6:0] clr_cnt;
    reg code_sel_q;
    reg [7:0] code_byte_q;
    reg code_ready;      // tag sweep done and the BSRAM read data is fresh

    wire is_bios = !(|gs_addr[20:15]);                    // $00000-$07FFF
    // $0A000-$0BFFF is page 1, where a GS player keeps its four sample
    // streams: addr[9:8] is the channel, so each voice owns a slot.
    wire is_dac = !(|gs_addr[20:16]) && gs_addr[15] && !gs_addr[14] && gs_addr[13];
    // Slot index: the bits below come from the trace study in
    // out_review/gs-night-test (cache_scan*.py): BIOS by addr[6]^addr[7] and
    // RAM by addr[8] cut code fetches by ~5% and RAM misses by ~26% against
    // addr[4] on both.  Every index bit is part of the tag, so two different
    // lines never share a slot with a matching tag: a hit is always exact.
    wire [2:0] idx = is_bios ? {2'b00, gs_addr[6] ^ gs_addr[7]} :
                     is_dac  ? {1'b1, gs_addr[9:8]} :
                               {2'b01, gs_addr[8]};
    wire [15:0] tag_live = gs_addr[19:4];
    wire [6:0] bitpos = {gs_addr[3:0],3'b000};
    wire hit = vld[idx] && tags[{idx,4'd0} +: 16] == tag_live;
    // ------------------------------------------------------------------
    // Read-only code cache for the BIOS image (page 0), 128 direct-mapped
    // lines x 16 B in two BSRAMs: cmem as 1024x16 (line = addr[10:4],
    // word = addr[3:1]) and ctag as 128x10 ({valid, addr[19:11]}),
    // cleared by state CLR after reset/fault.
    // gs_cpu presents the address at least one clk before req, so the
    // synchronous read is pipelined: c_data_q/c_tag_q/c_addr_q always hold
    // the result for the previous clk's gs_addr.  A client that changes
    // addr and req together misses the c_addr_q check and takes the normal
    // LUT/miss path -- never a stale byte.  Page 0 writes are write-through
    // and invalidate the line (code_inval); nothing else writes ctag.
    reg [15:0] cmem [0:1023];
    reg [9:0]  ctag [0:127];
    reg [15:0] c_data_q;
    reg [9:0]  c_tag_q;
    reg [9:0]  c_addr_q;
    // code_ready gates a hit: after reset/fault the CLR sweep has just
    // cleared ctag, but c_tag_q still holds the value sampled on the last
    // CLR cycle until one more clock has passed in IDLE.
    wire code_hit = code_ready && (c_addr_q == gs_addr[10:1]) &&
                    c_tag_q[9] && (c_tag_q[8:0] == gs_addr[19:11]);
    wire [7:0] code_byte = gs_addr[0] ? c_data_q[15:8] : c_data_q[7:0];
    wire serve_code = !gs_write && is_bios && code_hit;
    wire hit_any = hit || serve_code;
    wire code_inval = state == IDLE && gs_req && !gs_error && is_bios && gs_write;
    // One 8:1x128 slot mux is shared by gs_dout and st_line.  WB, FETCH and
    // COMPLETE use the captured slot; IDLE looks at the live one, so the
    // offered payload never changes before it is accepted (svc_wdata is
    // don't-care for the read, but must stay fixed).
    // gs_dout is only sampled in IDLE (live slot/byte) and COMPLETE (captured
    // slot/byte) -- in WB/FETCH gs_wait is high.
    // Every slice is a constant part select: synthesis builds a plain 8:1
    // line mux plus an 8-bit 16:1 byte mux, and the 1024-bit vector is never
    // a variable part-select.
    wire rd_q = state != IDLE;
    wire [2:0] rd_slot = rd_q ? idx_q : idx;
    wire [3:0] rd_lane = rd_q ? bit_q[6:3] : gs_addr[3:0];
    reg [127:0] rd_line;
    always @* begin
        case (rd_slot)
            3'd0: rd_line = lines[127:0];
            3'd1: rd_line = lines[255:128];
            3'd2: rd_line = lines[383:256];
            3'd3: rd_line = lines[511:384];
            3'd4: rd_line = lines[639:512];
            3'd5: rd_line = lines[767:640];
            3'd6: rd_line = lines[895:768];
            default: rd_line = lines[1023:896];
        endcase
    end
    reg [7:0] rd_byte;
    always @* begin
        case (rd_lane)
            4'd0:  rd_byte = rd_line[7:0];
            4'd1:  rd_byte = rd_line[15:8];
            4'd2:  rd_byte = rd_line[23:16];
            4'd3:  rd_byte = rd_line[31:24];
            4'd4:  rd_byte = rd_line[39:32];
            4'd5:  rd_byte = rd_line[47:40];
            4'd6:  rd_byte = rd_line[55:48];
            4'd7:  rd_byte = rd_line[63:56];
            4'd8:  rd_byte = rd_line[71:64];
            4'd9:  rd_byte = rd_line[79:72];
            4'd10: rd_byte = rd_line[87:80];
            4'd11: rd_byte = rd_line[95:88];
            4'd12: rd_byte = rd_line[103:96];
            4'd13: rd_byte = rd_line[111:104];
            4'd14: rd_byte = rd_line[119:112];
            default: rd_byte = rd_line[127:120];
        endcase
    end
    assign gs_error = gs_req && (ddr_fault || gs_addr >= 21'h0c0000);
    assign gs_wait = gs_req && !gs_error && state != COMPLETE &&
                     !((state == IDLE) && hit_any && !(gs_write && is_bios));
    assign gs_dout = gs_error ? 8'hff :
                     (state == COMPLETE && code_sel_q) ? code_byte_q :
                     (state == IDLE && gs_req && serve_code) ? code_byte :
                     rd_byte;
    assign gs_idle = state == IDLE && !busy;

    wire tr_offer = tr_valid && tr_bank >= 256 && tr_bank <= 415;
    wire gs_offer = state == FETCH || state == WB || state == STORE;
    wire pick_gs = held_gs || (!tr_offer && gs_offer);
    assign svc_valid = !ddr_fault && !busy && (tr_offer || gs_offer);
    // WB writes the evicted line at the tag it was cached under (wb_tag,
    // captured at the miss); FETCH and STORE use the requested tag (tag_q).
    assign svc_bank = pick_gs ? 11'd416 + {4'd0,(state == WB ? wb_tag[15:9] : tag_q[15:9])} : tr_bank;
    assign svc_line = pick_gs ? (state == WB ? wb_tag[8:0] : tag_q[8:0]) : tr_line;
    assign svc_write = pick_gs ? (state == WB || state == STORE) : tr_write;
    // The store payload is the captured slot, so WB keeps its data when
    // gs_req/payload change underneath it.  Shared with gs_dout: see rd_line.
    wire [127:0] st_line = rd_line;
    assign svc_wdata = pick_gs ? st_line : tr_wdata;
    assign tr_ready = svc_valid && !pick_gs && svc_ready;
    assign tr_done = !ddr_fault && busy && !owner_gs && svc_done;
    assign tr_rdata = svc_rdata;
    wire gs_done = busy && owner_gs && svc_done;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 0;
            owner_gs <= 0;
            held_gs <= 0;
            vld <= 8'd0;
            dirty <= 8'd0;
            state <= CLR;
            clr_cnt <= 7'd0;
            code_sel_q <= 1'b0;
            code_ready <= 1'b0;
        end else if (ddr_fault) begin
            // An abandoned DDR operation has no ACK. Never reuse its cached
            // data, and never let a late one fill a slot afterwards.  A fault
            // that interrupts an operation restarts the tag sweep (CLR); the
            // sweep advances even under a sticky fault and then settles in
            // IDLE, so gs_idle returns and the loader still reports its error.
            // A fault seen in IDLE leaves the BSRAM tags alone: their lines
            // are coherent (page 0 writes invalidate, fills publish the tag
            // only after the data words).
            busy <= 0;
            held_gs <= 0;
            vld <= 8'd0;
            dirty <= 8'd0;
            code_sel_q <= 1'b0;
            code_ready <= 1'b0;
            if (state == CLR) begin
                clr_cnt <= clr_cnt + 7'd1;
                if (clr_cnt == 7'd127) state <= IDLE;
            end else if (state == COMPLETE) begin
                state <= IDLE;
            end else if (state != IDLE) begin
                state <= CLR;
                clr_cnt <= 7'd0;
            end
        end else begin
            if (svc_valid && svc_ready) begin
                busy <= 1;
                owner_gs <= pick_gs;
                held_gs <= 0;
            end else if (svc_valid && pick_gs) held_gs <= 1;
            if (svc_done) busy <= 0;
            case (state)
                IDLE: begin
                    if (!code_ready) code_ready <= 1'b1;  // one cycle after CLR
                    if (gs_req && !gs_error) begin
                        idx_q <= idx;
                        tag_q <= tag_live;
                        bit_q <= bitpos;
                        wr_q <= gs_write;
                        din_q <= gs_din;
                        page0_q <= is_bios;
                        code_sel_q <= serve_code;
                        if (serve_code) code_byte_q <= code_byte;
                        if (!hit_any) begin
                            vld[idx] <= 1'b0;   // the line is fetched, not kept
                            if (dirty[idx]) begin
                                wb_tag <= tags[{idx,4'd0} +: 16];
                                state <= WB;
                            end else state <= FETCH;
                        end else if (gs_write) begin
                            if (is_bios) state <= STORE;   // loader: write-through
                            else begin
                                dirty[idx] <= 1'b1;        // wr_evt wrote the slot
                                state <= COMPLETE;
                            end
                        end else state <= COMPLETE;
                    end
                end
                WB: if (gs_done) begin
                    dirty[idx_q] <= 1'b0;   // evicted line is back in DDR
                    state <= FETCH;
                end
                FETCH: if (gs_done) begin
                    vld[idx_q] <= 1'b1;
                    if (wr_q && page0_q) begin
                        dirty[idx_q] <= 1'b0;
                        state <= STORE;     // page 0 write: straight to DDR
                    end else begin
                        dirty[idx_q] <= wr_q; // write miss left its byte in
                        if (!wr_q && page0_q) begin
                            fill_q <= fill_line;
                            fill_cnt <= 3'd0;
                            state <= FILL;  // BIOS read: copy line to BSRAM
                        end else state <= COMPLETE;
                    end
                end
                FILL: begin
                    if (fill_cnt == 3'd7) state <= COMPLETE;
                    else fill_cnt <= fill_cnt + 3'd1;
                end
                STORE: if (gs_done) state <= COMPLETE;
                COMPLETE: if (!gs_req) state <= IDLE;
                CLR: begin
                    clr_cnt <= clr_cnt + 7'd1;
                    if (clr_cnt == 7'd127) state <= IDLE;
                end
            endcase
        end
    end

    // ------------------------------------------------------------------
    // Store write port.  `lines` is assembled from constant byte lanes, and
    // the read side in turn uses explicit constant-slice muxes (gs_dout keeps
    // its 0-WAIT hit path).  The write side is elaborated as 8 slots x 16 byte
    // lanes with constant part selects.  Every lane then owns one enable and takes
    // its data from the shared {fill_line,wdata} bus, so the store no longer
    // pays a full per-bit mux across the 1024-bit vector.
    //   fill (FETCH done): the DDR line with the accepted write byte merged
    //                      at its captured lane - one NBA per byte; a write
    //                      miss leaves the slot dirty (write-back);
    //   write hit (IDLE):  the live gs_din, delivered only to the addressed
    //                      byte of the addressed slot, 0-WAIT, slot dirty.
    // The two events live in different states, so one data select covers both.
    wire fill_evt = state == FETCH && gs_done;
    wire wr_evt   = state == IDLE && gs_req && !gs_error && hit && gs_write;
    wire [15:0] lane_oh   = 16'd1 << bitpos[6:3];   // live byte lane
    wire [15:0] lane_q_oh = 16'd1 << bit_q[6:3];    // captured byte lane
    wire [127:0] fill_line;                         // DDR data + merged byte
    wire [127:0] wdata = fill_evt ? fill_line : {16{gs_din}};

    genvar gi, gj;
    generate
        // Fill payload: DDR data with the accepted write byte merged at the
        // captured lane.  Assembled once, shared by all eight slots.
        for (gj = 0; gj < 16; gj = gj + 1) begin : g_merge
            assign fill_line[gj*8 +: 8] = (wr_q && lane_q_oh[gj]) ?
                                          din_q : svc_rdata[gj*8 +: 8];
        end
        for (gi = 0; gi < 8; gi = gi + 1) begin : g_slot
            wire fill_s  = fill_evt && idx_q == gi;
            wire wr_slot = wr_evt && idx == gi;
            for (gj = 0; gj < 16; gj = gj + 1) begin : g_byte
                // One register, one enable and one data source per byte lane.
                reg [7:0] b;
                always @(posedge clk) begin
                    if (fill_s || (wr_slot && lane_oh[gj]))
                        b <= wdata[gj*8 +: 8];
                end
                assign lines[gi*128 + gj*8 +: 8] = b;
            end
        end
    endgenerate

    // The tag only means something once the line it belongs to is filled.
    always @(posedge clk) begin
        if (state == FETCH && gs_done) tags[{idx_q,4'd0} +: 16] <= tag_q;
    end

    // BSRAM code cache, separate write/read always blocks (Gowin SDP).
    // FILL writes one 16-bit word per clk through constant fill_q slices;
    // the 128-bit vector is never a variable part-select.
    always @(posedge clk) begin
        if (state == FILL) begin
            case (fill_cnt)
                3'd0: cmem[{tag_q[6:0], 3'd0}] <= fill_q[15:0];
                3'd1: cmem[{tag_q[6:0], 3'd1}] <= fill_q[31:16];
                3'd2: cmem[{tag_q[6:0], 3'd2}] <= fill_q[47:32];
                3'd3: cmem[{tag_q[6:0], 3'd3}] <= fill_q[63:48];
                3'd4: cmem[{tag_q[6:0], 3'd4}] <= fill_q[79:64];
                3'd5: cmem[{tag_q[6:0], 3'd5}] <= fill_q[95:80];
                3'd6: cmem[{tag_q[6:0], 3'd6}] <= fill_q[111:96];
                default: cmem[{tag_q[6:0], 3'd7}] <= fill_q[127:112];
            endcase
        end
    end

    // One ctag write port: explicit priority CLR > FILL > page 0 write
    // invalidation (the three states are mutually exclusive anyway).
    always @(posedge clk) begin
        if (state == CLR)
            ctag[clr_cnt] <= 10'd0;
        else if (state == FILL && fill_cnt == 3'd7)
            ctag[tag_q[6:0]] <= {1'b1, tag_q[15:7]};
        else if (code_inval)
            ctag[gs_addr[10:4]] <= 10'd0;
    end

    // Read port: always tracks the live address (one clk behind the client).
    always @(posedge clk) begin
        c_data_q <= cmem[{gs_addr[10:4], gs_addr[3:1]}];
        c_tag_q  <= ctag[gs_addr[10:4]];
        c_addr_q <= gs_addr[10:1];
    end
endmodule
`default_nettype wire
