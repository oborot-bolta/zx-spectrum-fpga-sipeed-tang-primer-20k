#!/usr/bin/env python3
"""make_fastrom.py -- derive the fast-boot test ROM used by the bench.

The real 48K ROM spends ~100 sim frames in the RAM-test loop (it fills and
re-reads all 48K before starting BASIC).  For bench iteration this script
patches the *first* instruction that loads DE with the RAM-top value:

    0000: F3          DI
    0001: AF          XOR A
    0002: 11 FF FF    LD DE,$FFFF     ->  11 7F 7F  LD DE,$7FFF

With DE=$7FFF the RAM test covers only the 16K above the screen and boots in
~30 frames.  Nothing else is changed, so the KSCAN/INT/CLS paths still run.

Usage (from sim/):  python make_fastrom.py
"""
import pathlib

here = pathlib.Path(__file__).resolve().parent
src = here / "zx48.hex"
dst = here / "zx48_fast.hex"

words = src.read_text().split()
assert len(words) == 16384, f"unexpected ROM size: {len(words)} bytes"
assert words[0] == "f3" and words[1] == "af" and words[2] == "11", "ROM patch point moved"
assert words[3] == "ff" and words[4] == "ff", "expected LD DE,$FFFF at 0x0002"

words[3] = "7f"      # DE low  = $FF -> $7F
words[4] = "7f"      # DE high = $FF -> $7F

dst.write_text("\n".join(words) + "\n")
print(f"wrote {dst} ({len(words)} bytes)")
