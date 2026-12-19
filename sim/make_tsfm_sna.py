"""Generate a standalone ZX48/SNA FM sound check for two TSFM YM2203s."""

import argparse
from pathlib import Path


def make_sna():
    code = bytearray()

    def out(port, value):
        # LD BC,port; LD A,value; OUT (C),A
        code.extend((0x01, port & 255, port >> 8, 0x3E, value, 0xED, 0x79))

    def select(chip):
        out(0xFFFD, 0xFF - chip)

    def write(reg, value):
        out(0xFFFD, reg)
        out(0xBFFD, value)
        # LD B,16; DJNZ $: 7 + 15*13 + 8 = 210 T before the next OUT.
        code.extend((0x06, 16, 0x10, 0xFE))

    def init(chip, fnum):
        select(chip)
        write(0x07, 0x3F)  # Disable SSG tone and noise.
        for reg in (8, 9, 10):
            write(reg, 0)
        write(0x27, 0)  # Normal FM mode, timers off.
        for channel in range(3):
            write(0x28, channel)  # Key off all operators.

        # Channel 0, algorithm 4: OP1 -> OP2 and OP3 -> OP4.
        # Use only the second pair, with a 2:1 modulator/carrier ratio.
        write(0xB0, 4)
        for offset, multiple, level in ((4, 2, 24), (12, 1, 8)):
            write(0x30 + offset, multiple)
            write(0x40 + offset, level)
            write(0x50 + offset, 0x1F)  # Fast attack
            write(0x60 + offset, 0)     # Hold level until key off
            write(0x70 + offset, 0)
            write(0x80 + offset, 0x0F)  # Fast release
            write(0x90 + offset, 0)     # SSG-EG off
        # Write block and F-number high bits first; low byte commits pitch.
        write(0xA4, (4 << 3) | (fnum >> 8))
        write(0xA0, fnum & 255)

    def key(chip, on):
        select(chip)
        write(0x28, 0xC0 if on else 0)  # OP3 and OP4 on channel 0

    def border(color):
        out(0x00FE, color)  # Beeper low throughout.

    def pause():
        # Two 65,535-iteration loops, about one second at 3.5 MHz.
        for _ in range(2):
            code.extend(bytes.fromhex("11 FF FF 1B 7A B3 20 FB"))

    start = 0x8000
    code.append(0xF3)  # DI: no BASIC/ROM state is required.
    init(0, 600)
    init(1, 900)  # A perfect fifth above chip 0.
    loop = start + len(code)
    border(4)  # Green: #FF alone
    key(0, True)
    pause()
    border(1)  # Blue: #FE alone
    key(0, False)
    key(1, True)
    pause()
    border(5)  # Cyan: both
    key(0, True)
    pause()
    border(0)  # Black: silence
    key(0, False)
    key(1, False)
    pause()
    code.append(0xC3)  # JP loop
    code.extend(loop.to_bytes(2, "little"))

    ram = bytearray(48 * 1024)
    ram[start - 0x4000:start - 0x4000 + len(code)] = code
    # 48K SNA resumes by popping PC from the stored Z80 stack.
    sp = 0xFFFC
    ram[sp - 0x4000:sp - 0x4000 + 2] = start.to_bytes(2, "little")
    header = bytearray(27)
    header[23:25] = sp.to_bytes(2, "little")
    header[25] = 1  # IM1; maskable interrupts are disabled.
    return header + ram


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.write_bytes(make_sna())
