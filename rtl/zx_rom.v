// ============================================================================
// zx_rom.v -- 16 KB ZX Spectrum 48K ROM (48_original.rom, see ROM_NOTES.md)
// Zero-wait synchronous BSRAM: q follows addr with one video_clk of latency.
// For synthesis the hex file is read at elaboration time ($readmemh); keep
// sim/rom/zx48.hex reachable from the project directory (see README.md).
// ============================================================================

module zx_rom #(parameter ROMFILE = "zx48.hex") (
    input  wire        clk,
    input  wire [13:0] addr,
    output reg  [7:0]  q
);

    reg [7:0] mem [0:16383];

    initial $readmemh(ROMFILE, mem);

    always @(posedge clk) q <= mem[addr];

endmodule