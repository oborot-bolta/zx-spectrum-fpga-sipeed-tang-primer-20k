// ============================================================================
//  ula_plus.v -- ULAplus v1.1 palette (CLUT) + mode register
// ----------------------------------------------------------------------------
//  Spec: https://sinclair.wiki.zxnet.co.uk/wiki/ULAplus (version 1.1)
//
//    $BF3B (write) -- register select: {group[1:0], sub[5:0]}
//                     group 00 = palette, sub = entry 0..63
//                     group 01 = mode group (sub mirrors Timex $FF; optional,
//                                not implemented -- the sub-group is ignored)
//    $FF3B (write) -- data: palette group -> entry value (GRB 3:3:2)
//                            mode group    -> bit0 = palette on, bit1 = gray
//
//  Palette entry: bits 7..5 = green (3), 4..2 = red (3), 1..0 = blue (2).
//  The 3-bit blue value Bb gets its LSB from the OR of the two stored bits,
//  so Bb = {b1, b0, b1|b0}.  Each channel is expanded to RGB565 by repeating
//  its bits and truncating (hml -> hmlhm), exactly as the spec asks.
//
//  $FF3B is a read/write port in the spec, so the entry selected by $BF3B can
//  be read back (that is how software detects a ULAplus: write an entry, then
//  read it; a plain ULA returns $FF).
//
//  Display index (4 CLUTs of 16, mutually exclusive per cell):
//    ink   = (FLASH*2 + BRIGHT)*16 + INK        -> {attr[7], attr[6], 1'b0, ink}
//    paper = (FLASH*2 + BRIGHT)*16 + PAPER + 8  -> {attr[7], attr[6], 1'b1, pap}
//  The border takes the paper colour of CLUT 0, i.e. {1'b0, bright, 1'b1, c}.
//
//  The renderer preselects ink, paper or border on port A. Port B remains
//  available for independent lookups and is pruned when unused.
//
//  The palette uses asynchronous reads and a resettable written mask.
//  Power-on values are the spec's "standard palette": colours 6/7 (normal/
//  bright), blue 2/3, and the FLASH CLUTs hold the colours of entries 0..31
//  with the colour number reversed (7-c), which is what the reference table
//  in the spec shows.
// ============================================================================

module ula_plus (
    input  wire        clk,
    input  wire        rst_n,       // physical reset + model switch (rst_n_sync)

    // palette write ("wr" is the decoded $FF3B write while group 00 is selected)
    input  wire        wr,
    input  wire [5:0]  addr,        // $BF3B sub-group
    input  wire [7:0]  data,        // CPU data
    input  wire        mode_wr,     // decoded $FF3B write while group 01 selected
    input  wire        mode_data,   // data[0]: palette on

    // display lookup
    input  wire [5:0]  idx_a,
    input  wire [5:0]  idx_b,
    output wire [15:0] rgb_a,       // {R5,G6,B5}
    output wire [15:0] rgb_b,

    // $FF3B read-back: the entry currently selected by $BF3B
    input  wire [5:0]  rd_idx,
    output wire [7:0]  rd_data,

    output wire        enabled      // mode bit 0 (1 = palette active)
);

    // ---------------------------------------------------------- power-on CLUT
    // Standard palette exactly as printed in the spec's palette file:
    //   normal 00 02 18 1B C0 C3 D8 DB
    //   bright 00 03 1C 1F E0 E3 FC FF
    // and the FLASH CLUTs hold the same bytes in reverse colour order, so a
    // flashing cell shows the other half of the pair.
    function [7:0] DEFPAL;
        input [5:0] i;
        reg   [2:0] c;
        begin
            c = i[5] ? (3'd7 - i[2:0]) : i[2:0];
            if (!i[4]) begin
                case (c)
                    3'd0: DEFPAL = 8'h00;
                    3'd1: DEFPAL = 8'h02;
                    3'd2: DEFPAL = 8'h18;
                    3'd3: DEFPAL = 8'h1B;
                    3'd4: DEFPAL = 8'hC0;
                    3'd5: DEFPAL = 8'hC3;
                    3'd6: DEFPAL = 8'hD8;
                    default: DEFPAL = 8'hDB;
                endcase
            end else begin
                case (c)
                    3'd0: DEFPAL = 8'h00;
                    3'd1: DEFPAL = 8'h03;
                    3'd2: DEFPAL = 8'h1C;
                    3'd3: DEFPAL = 8'h1F;
                    3'd4: DEFPAL = 8'hE0;
                    3'd5: DEFPAL = 8'hE3;
                    3'd6: DEFPAL = 8'hFC;
                    default: DEFPAL = 8'hFF;
                endcase
            end
        end
    endfunction

    // GRB 3:3:2 -> RGB565, "repeat the bits and truncate":
    //   R5 = {r2,r1,r0,r2,r1}   G6 = {g2,g1,g0,g2,g1,g0}   B5 = {b2,b1,b0,b2,b1}
    function [15:0] GRB2RGB;
        input [7:0] p;
        reg   [2:0] b3;             // 3-bit blue: {b1, b0, b1|b0}
        begin
            b3 = {p[1], p[0], p[1] | p[0]};
            GRB2RGB = {p[4:2], p[4:3],
                       p[7:5], p[7:5],
                       b3, b3[2:1]};
        end
    endfunction

    reg [7:0] pal [0:63];
    reg       en  = 1'b0;

    // Keep reset off the data array so it can map to distributed RAM.
    // Reset hides all stored bytes immediately, including across model changes.
    reg [63:0] written;
    always @(posedge clk)
        if (rst_n && wr) pal[addr] <= data;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            written <= 64'd0;
            en <= 1'b0;
        end else begin
            if (wr)      written[addr] <= 1'b1;
            if (mode_wr) en <= mode_data;
        end
    end

    assign rgb_a   = GRB2RGB(written[idx_a] ? pal[idx_a] : DEFPAL(idx_a));
    assign rgb_b   = GRB2RGB(written[idx_b] ? pal[idx_b] : DEFPAL(idx_b));
    assign enabled = en;
    assign rd_data = written[rd_idx] ? pal[rd_idx] : DEFPAL(rd_idx);

endmodule
