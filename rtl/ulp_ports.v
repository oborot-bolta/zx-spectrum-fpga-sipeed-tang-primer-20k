// ============================================================================
//  ulp_ports.v -- ULAplus v1.1 port decoding ($BF3B / $FF3B)
// ----------------------------------------------------------------------------
//  A15 must be 1 and A13..A0 must be $3F3B; A14 selects the port:
//     A14 = 0 -> $BF3B, register select: {group[1:0], sub[5:0]}
//     A14 = 1 -> $FF3B, data for the selected group
//  This is the partial decode the OpenCores/mistang ULA+ uses (the two ports
//  differ only in A14), so both $BF3B/$FF3B and their A14-less aliases work.
//
//  The group register lives here, in the video clock domain: io_wr is a level
//  that lasts several video clocks and repeated writes are idempotent, so no
//  edge detector is needed (same scheme as the ULA border register).
//
//  $FF3B is read/write in the spec: reading it returns the selected palette
//  entry, or {6'b0, mono, en} in the mode group.  That is what software uses
//  to detect a ULAplus (a plain ULA returns $FF).
// ============================================================================

module ulp_ports (
    input  wire        clk,        // video_clk
    input  wire        rst_n,      // rst_n_sync
    input  wire        io_wr,      // M1-gated I/O write
    input  wire [15:0] addr,
    input  wire [7:0]  din,

    output wire        pal_wr,     // palette entry write
    output wire [5:0]  pal_addr,   // selected entry
    output wire [7:0]  pal_data,
    output wire        mode_wr,    // mode register write
    output wire        mode_data,  // din[0]: palette on

    input  wire [7:0]  pal_q,      // palette entry selected by pal_addr
    input  wire        mode_en,    // current palette-on bit
    output wire [7:0]  dout        // $FF3B read data
);

    wire acc    = addr[15] & (addr[13:0] == 14'h3F3B);
    wire reg_wr = io_wr & acc & ~addr[14];
    wire dat_wr = io_wr & acc &  addr[14];

    reg [7:0] grp = 8'h00;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)     grp <= 8'h00;
        else if (reg_wr) grp <= din;

    assign pal_wr   = dat_wr & (grp[7:6] == 2'b00);
    assign pal_addr = grp[5:0];
    assign pal_data = din;
    assign mode_wr  = dat_wr & (grp[7:6] == 2'b01);
    assign mode_data = din[0];

    // Read-back of $FF3B (dat_wr's address, but with io_rd).
    assign dout = (grp[7:6] == 2'b00) ? pal_q : {6'd0, 1'b0, mode_en};

endmodule
