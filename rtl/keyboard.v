`default_nettype none
//============================================================================
// keyboard.v -- ZX Spectrum 48K keyboard matrix scan (floating-bus protocol)
//
// ROM protocol (KSCAN @ $028E, see ref/rom/ROM_NOTES.md):
//   C = $FE fixed; B rotated through $FE $FD $FB $F7 $EF $DF $BF $7F (RLC).
//   IN r,(C) decodes aBC, so addr[15:8] = B -- the row mask itself.  Row n is
//   selected when addr[8+n] == 0 (i.e. B[n] == 0); rotating B walks the rows.
//   Port decode: IORQ & addr[7:0]==$FE.
//
// Matrix (13 GPIO: 8 outputs + 5 inputs):
//   rows   row_n[7:0]  FPGA outputs, active-low.  The selected row is driven
//                      low; all others high.  B=$FF (no zero bit) -> no row
//                      selected -> "no keys" read.
//   columns col[4:0]   FPGA inputs, EXTERNAL PULL-UPS (set PULL_MODE=PULLUP
//                      in .cst), active-low.  A pressed key connects its low
//                      row to its column -> col bit reads 0.
//   key code (ROM side) = ($2F - row) - 8*(col+1) after CPL; AND $1F.
//
// Layout (row 0 = CAPS .. row 7 = SPACE/SYMBOL, col 0..4 = D0..D4):
//   r0 CAPS Z    X    C    V    -      r4 0    9    8    7    6
//   r1 A    S    D    F    G            r5 P    O    I    U    Y
//   r2 Q    W    E    R    T            r6 ENTER L   K    J    H
//   r3 1    2    3    4    5            r7 SPACE SYM  M   N    B
//
// No steering diodes: crossing 2-key combos can ghost (same trade-off as
// MiSTer GPIO keyboards).  Accepted.
//
// Timing: row_n is combinational off addr; cols are registered twice
// (col -> key_data -> kbd_dout).  The row drive settles the same clk7 edge
// that updates addr, and the Z80 latches DI at T2 (>= 7 sys clk later), so
// two register stages are ample.  No debouncing -- the ROM's auto-repeat
// loop tolerates contact bounce (as on the real machine).
//
// Joystick overlay (mistang ZX-Spectrum.sv:1100-1116, verbatim): jsel picks
//   0      Kempston only  -> mask all-ones, kbd_dout == raw matrix
//   1/2    Sinclair 1/2   -> buttons appear on rows 4/5 (addr[12]/[11] low)
//   4      Cursor          -> same rows, different mapping
// jsel=0 on this board (no PS/2); Kempston buttons are read from port $1F
// via kemp_dout, generated in zx_top from the same joy0/joy1/jsel inputs.
//============================================================================
module keyboard (
    input  wire        clk,       // video_clk 25.2 MHz
    input  wire [15:0] addr,      // CPU address bus
    input  wire        nIORQ,     // IORQ, active low
    input  wire [4:0]  col,       // column sense inputs (ext. pull-ups, 0=pressed)
    input  wire [2:0]  jsel,      // joystick mapping select (0 = Kempston only)
    input  wire [5:0]  joy0,      // joystick 0 buttons
    input  wire [5:0]  joy1,      // joystick 1 buttons
    output wire [7:0]  row_n,     // matrix row drives, active low
    output wire [4:0]  kbd_dout   // registered merged columns, 0 = pressed
);

    //------------------------------------------------------------------
    // Row scan
    //------------------------------------------------------------------
    // $FE port active: IORQ low, A7..A1 = 1111110, A0 = 0 (A15..A8 free).
    // INTA with PC = $xxFE would also select rows for a cycle -- harmless,
    // M1 data comes from the memory path, not the columns.
    wire fe_sel = ~nIORQ & (addr[7:0] == 8'hFE);

    // row_n[n] = 0  iff  fe_sel & ~addr[8+n]
    assign row_n = addr[15:8] | {8{~fe_sel}};

    //------------------------------------------------------------------
    // Joystick overlay (mistang verbatim)
    //------------------------------------------------------------------
    // Sinclair 1: 1 67890
    wire [4:0] joys1 = ({5{jsel[0]}} & {joy0[1:0], joy0[2], joy0[3], joy0[4]}) |
                       ({5{jsel[1:0] == 2'd1}} & {joy1[1:0], joy1[2], joy1[3], joy1[4]});
    // Sinclair 2: 12345
    wire [4:0] joys2 = ({5{jsel[1]}} & {joy1[4:2], joy1[0], joy1[1]}) |
                       ({5{jsel[1:0] == 2'd2}} & {joy0[4:2], joy0[0], joy0[1]});
    // Cursor: 56780
    wire [4:0] joyc1 = {5{jsel[2]}} & ({joy0[2], joy0[3], joy0[0], 1'b0, joy0[4]} |
                                       {joy1[2], joy1[3], joy1[0], 1'b0, joy1[4]});
    wire [4:0] joyc2 = {5{jsel[2]}} & {joy0[1] | joy1[1], 4'b0000};

    // Joystick buttons ride on rows 4/5 (addr[12]=addr[8+4], addr[11]=addr[8+3]):
    // while those rows are scanned the mask passes the buttons through,
    // on every other row it masks them off (all-ones).
    wire [4:0] joy_kbd = ({5{addr[12]}} | ~(joys1 | joyc1)) &
                         ({5{addr[11]}} | ~(joys2 | joyc2));

    //------------------------------------------------------------------
    // Column capture (2-stage register, no reset needed)
    //------------------------------------------------------------------
    reg [4:0] key_data;
    reg [4:0] kbd_r;

    always @(posedge clk) begin
        key_data <= col;
        kbd_r    <= key_data & joy_kbd;
    end

    assign kbd_dout = kbd_r;

endmodule

`default_nettype wire