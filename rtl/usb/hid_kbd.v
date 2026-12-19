`default_nettype none
//============================================================================
// hid_kbd.v -- USB HID boot keyboard report -> ZX Spectrum 5x8 matrix mask.
//
// Input : 8-byte boot report {mods, reserved, k0..k5} (HID Usage Page 0x07).
// Output: 40-bit mask, bit (row*5 + col) = key pressed.  Row/col numbering is
//         the one in keyboard.v:
//           r0 CAPS Z    X    C    V       r4 0    9    8    7    6
//           r1 A    S    D    F    G       r5 P    O    I    U    Y
//           r2 Q    W    E    R    T       r6 ENTER L   K    J    H
//           r3 1    2    3    4    5       r7 SPACE SYM  M   N    B
//
// Modifiers are folded into the ZX modifier keys so the ROM sees the usual
// chords:
//   LShift/RShift      -> CAPS SHIFT            (r0c0)
//   LCtrl/RCtrl        -> SYMBOL SHIFT          (r7c1)
//   CapsLock           -> CAPS SHIFT, sticky    (ZX has no lock key)
//   Backspace/Delete   -> CAPS SHIFT + 0        (ZX DELETE)
//   Esc                -> CAPS SHIFT + SPACE    (ZX BREAK)
//   arrows             -> CAPS SHIFT + 5/6/7/8  (ZX cursor keys)
// Punctuation is translated to the ZX SYMBOL SHIFT chord for the same
// character ( , . ; ' - = [ ] # / ), including the shifted variants.
//
// Output is combinational; usb_host latches it on rep_valid and does the
// 60 MHz -> 25 MHz transfer (see cdc_mask.v).
//============================================================================

module hid_kbd (
    input  wire        clk,
    input  wire        rst,
    input  wire        rep_valid,      // one-cycle pulse per new report
    input  wire [63:0] rep,            // byte 0 = modifiers, bytes 2..7 = keys
    input  wire        shift,          // any Shift modifier
    input  wire        ctrl,           // any Ctrl modifier
    input  wire        caps_lock,      // sticky CAPS SHIFT from usb_host
    output wire [39:0] key_mask
);

    // ---------------------------------------------------------------- bits
    function [39:0] mk;
        input [2:0] r;
        input [2:0] c;
        begin
            mk = 40'd1 << ({3'd0, r} * 5 + {3'd0, c});
        end
    endfunction

    localparam [39:0] CAPS = mk(0,0),        // CAPS SHIFT
                      SYM  = mk(7,1),        // SYMBOL SHIFT
                      SPACE= mk(7,0);

    // ------------------------------------------------- unshifted mapping
    function [39:0] hid2zx;
        input [7:0] u;
        begin
            case (u)
            // ---- letters: a..z = 0x04..0x1D ----
            8'h04: hid2zx = mk(1,0);            // a
            8'h05: hid2zx = mk(7,4);            // b
            8'h06: hid2zx = mk(0,3);            // c
            8'h07: hid2zx = mk(1,2);            // d
            8'h08: hid2zx = mk(2,2);            // e
            8'h09: hid2zx = mk(1,3);            // f
            8'h0A: hid2zx = mk(1,4);            // g
            8'h0B: hid2zx = mk(6,4);            // h
            8'h0C: hid2zx = mk(5,2);            // i
            8'h0D: hid2zx = mk(6,3);            // j
            8'h0E: hid2zx = mk(6,2);            // k
            8'h0F: hid2zx = mk(6,1);            // l
            8'h10: hid2zx = mk(7,2);            // m
            8'h11: hid2zx = mk(7,3);            // n
            8'h12: hid2zx = mk(5,1);            // o
            8'h13: hid2zx = mk(5,0);            // p
            8'h14: hid2zx = mk(2,0);            // q
            8'h15: hid2zx = mk(2,3);            // r
            8'h16: hid2zx = mk(1,1);            // s
            8'h17: hid2zx = mk(2,4);            // t
            8'h18: hid2zx = mk(5,3);            // u
            8'h19: hid2zx = mk(0,4);            // v
            8'h1A: hid2zx = mk(2,1);            // w
            8'h1B: hid2zx = mk(0,2);            // x
            8'h1C: hid2zx = mk(5,4);            // y
            8'h1D: hid2zx = mk(0,1);            // z
            // ---- digits: 1..9 = 0x1E..0x26, 0 = 0x27 ----
            8'h1E: hid2zx = mk(3,0);            // 1
            8'h1F: hid2zx = mk(3,1);            // 2
            8'h20: hid2zx = mk(3,2);            // 3
            8'h21: hid2zx = mk(3,3);            // 4
            8'h22: hid2zx = mk(3,4);            // 5
            8'h23: hid2zx = mk(4,4);            // 6
            8'h24: hid2zx = mk(4,3);            // 7
            8'h25: hid2zx = mk(4,2);            // 8
            8'h26: hid2zx = mk(4,1);            // 9
            8'h27: hid2zx = mk(4,0);            // 0
            // ---- control keys ----
            8'h28: hid2zx = mk(6,0);            // Enter
            8'h2C: hid2zx = SPACE;              // Space
            8'h29: hid2zx = CAPS | SPACE;       // Esc -> BREAK
            8'h2A: hid2zx = CAPS | mk(4,0);     // Backspace -> CAPS+0
            8'h4C: hid2zx = CAPS | mk(4,0);     // Delete  -> CAPS+0
            8'h4F: hid2zx = CAPS | mk(3,4);     // Right -> CAPS+8
            8'h50: hid2zx = CAPS | mk(3,0);     // Left  -> CAPS+5
            8'h51: hid2zx = CAPS | mk(4,4);     // Down  -> CAPS+6
            8'h52: hid2zx = CAPS | mk(4,3);     // Up    -> CAPS+7
            // ---- punctuation on the ZX SYMBOL SHIFT layer ----
            8'h2D: hid2zx = SYM | mk(6,3);      // - : SYM+J
            8'h2E: hid2zx = SYM | mk(6,1);      // = : SYM+L
            8'h2F: hid2zx = SYM | mk(4,2);      // [ : SYM+8 = (
            8'h30: hid2zx = SYM | mk(4,1);      // ] : SYM+9 = )
            8'h32: hid2zx = SYM | mk(3,2);      // # : SYM+3
            8'h33: hid2zx = SYM | mk(5,1);      // ; : SYM+O
            8'h34: hid2zx = SYM | mk(4,3);      // ' : SYM+7
            8'h35: hid2zx = SYM | mk(0,1);      // ` : SYM+Z (')
            8'h36: hid2zx = SYM | mk(7,3);      // , : SYM+N
            8'h37: hid2zx = SYM | mk(7,2);      // . : SYM+M
            8'h38: hid2zx = SYM | mk(0,4);      // / : SYM+V
            default: hid2zx = 40'd0;
            endcase
        end
    endfunction

    // ------------------------------------------- shifted variants
    // Only keys whose shifted character is a different ZX symbol need an
    // entry; everything else falls back to the unshifted table (letters and
    // digits then get CAPS SHIFT added by the caller).
    function [39:0] hid2zx_s;
        input [7:0] u;
        begin
            case (u)
            8'h2D: hid2zx_s = SYM | mk(4,0);    // _ : SYM+0
            8'h2E: hid2zx_s = SYM | mk(6,2);    // + : SYM+K
            8'h33: hid2zx_s = SYM | mk(0,1);    // : : SYM+Z
            8'h34: hid2zx_s = SYM | mk(5,0);    // " : SYM+P
            8'h38: hid2zx_s = SYM | mk(0,3);    // ? : SYM+C
            8'h1F: hid2zx_s = CAPS | mk(3,1);   // @ : CAPS+2
            default: hid2zx_s = hid2zx(u);
            endcase
        end
    endfunction

    // keys that carry their own shifted meaning -> never OR CAPS SHIFT in
    function punct;
        input [7:0] u;
        begin
            case (u)
            8'h2D, 8'h2E, 8'h2F, 8'h30, 8'h31, 8'h32, 8'h33,
            8'h34, 8'h35, 8'h36, 8'h37, 8'h38: punct = 1'b1;
            default:                             punct = 1'b0;
            endcase
        end
    endfunction

    // ---------------------------------------------------------------- keys
    wire [39:0] km [0:5];
    // Shift means CAPS SHIFT for letters/digits, but a punctuation key already
    // carries its own shifted ZX symbol, so it must not drag CAPS SHIFT in.
    wire        has_punct = punct(rep[23:16]) | punct(rep[31:24]) |
                            punct(rep[39:32]) | punct(rep[47:40]) |
                            punct(rep[55:48]) | punct(rep[63:56]);
    wire [39:0] kcaps = (shift & ~has_punct) ? CAPS : 40'd0;

    genvar gi;
    generate
        for (gi = 0; gi < 6; gi = gi + 1) begin : g_key
            assign km[gi] = shift ? hid2zx_s(rep[16 + 8*gi +: 8])
                                  : hid2zx(rep[16 + 8*gi +: 8]);
        end
    endgenerate

    assign key_mask = km[0] | km[1] | km[2] | km[3] | km[4] | km[5] |
                      (caps_lock ? CAPS : 40'd0) |
                      (ctrl      ? SYM  : 40'd0) |
                      kcaps;

endmodule

`default_nettype wire
