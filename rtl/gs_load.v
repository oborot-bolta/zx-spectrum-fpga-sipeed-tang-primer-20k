`default_nettype none
// GS BIOS preload.  The ZX side streams the 32 KiB image (rtl/gs105b.mif,
// gs105b.rom on the SD card) through two I/O ports; every byte becomes one
// write to GS page 0 ($0000..$7FFF = DDR banks 416..419) through the
// gs_service bridge.  Page 0 is the BIOS: the GS CPU can never write it
// (rtl/gs_cpu.v gates `wr` with the page number), so this is the only path.
//
// bios_ok releases the GS CPU and is set by the commit command only after the
// whole image has been accepted.  A short file, an aborted load or a DDR fault
// leaves it clear, so the GS stays in reset and never runs half a BIOS.
// bios_ok deliberately survives rst_n: the DDR copy is still there after a ZX
// reset, so the GS keeps working without a reload.
//
// Host protocol (ports decoded in rtl/zx_top.v):
//   write $BF, $51 : start  (count=0, err=0, bios_ok=0, accepts bytes again)
//   write $B7, b   : next image byte, only while !busy and only after $51
//   write $BF, $AC : commit (bios_ok=1 when count==32768 and !busy)
//   read  $B7      : status {4'ha, bios_ok, err, full, busy}
// The host must poll bit 0 (busy) before the next byte, like trd_nmi polls
// $F3 between rows.
//
// `armed` is set by $51 and cleared by commit: a stray write to $B7 after a
// successful load (or after a ZX reset, when bios_ok and the DDR copy are
// still valid but count is 0) must not overwrite byte 0 of the running BIOS.
module gs_load #(
    parameter integer BIOS_AT_RESET = 0   // 1 only for the GS_CPU_SIM bench
)(
    input wire clk, rst_n,
    input wire cmd_sel,        // host write to the control port (level)
    input wire [7:0] cmd,
    input wire data_sel,       // host write to the data port (level)
    input wire [7:0] din,
    input wire gs_wait,        // bridge: the request is not served yet
    input wire gs_error,       // bridge: request rejected (fault / range)
    output reg  req,           // gs_service.gs_req; the payload holds
    output wire [20:0] addr,   // page 0 byte offset
    output reg  [7:0] wdata,
    output wire [7:0] status,
    output reg  bios_ok
);
    localparam [15:0] LAST = 16'd32768;
    reg [15:0] count;
    reg err, armed, cmd_d, dat_d;
    wire full = count == LAST;
    wire busy = req;
    wire cmd_stb = cmd_sel && !cmd_d;
    wire dat_stb = data_sel && !dat_d;
    assign addr   = {5'b0, count};
    assign status = {4'ha, bios_ok, err, full, busy};

    initial bios_ok = (BIOS_AT_RESET != 0);

    // bios_ok has no reset on purpose: the DDR copy survives a ZX reset, so a
    // warm reset must not force a reload.  Its power-up value comes from this
    // initialiser (register initial value in the bitstream); on the board that
    // shows up as status $A0 before the first .gsload.  A host that writes
    // $B7 before $51 is ignored (see `armed`), and only $51 clears the bit.

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 16'd0;
            err <= 1'b0;
            armed <= 1'b0;
            req <= 1'b0;
            wdata <= 8'd0;
            cmd_d <= 1'b0;
            dat_d <= 1'b0;
        end else begin
            cmd_d <= cmd_sel;
            dat_d <= data_sel;
            if (req) begin
                if (gs_error) begin
                    // The bridge gave up (sticky DDR fault): the byte is lost,
                    // count must not advance or commit would accept a hole.
                    req <= 1'b0;
                    err <= 1'b1;
                end else if (!gs_wait) begin
                    req <= 1'b0;
                    count <= count + 16'd1;
                end
            end
            if (cmd_stb && !busy) begin
                if (cmd == 8'h51) begin
                    count <= 16'd0;
                    err <= 1'b0;
                    armed <= 1'b1;
                    req <= 1'b0;
                    bios_ok <= 1'b0;
                end else if (cmd == 8'hac && full) begin
                    bios_ok <= 1'b1;
                    armed <= 1'b0;
                end
            end
            if (dat_stb && armed && !busy && !full && !err) begin
                wdata <= din;
                req <= 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
