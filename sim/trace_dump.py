"""Decode a ZX bus-trace dump captured from the FPGA UART (M3 trace ring).

The FPGA side (rtl/dbg/trace_buf.v) sends, at 115200 8N1:

    AA 5A 54 01  n_lo n_hi  first_lo first_hi  lost_lo lost_hi
    n x 16 bytes, oldest line first
    AA 5A 54 02

`n` counts 16-byte lines, `first` is the ring line index of the oldest one.
Every line holds two 8-byte records (byte 0..7 = older):

    byte 0..1  PC of the M1 fetch, little-endian
    byte 2     opcode byte the CPU sampled
    byte 3     context flags (see CTX below)
    byte 4     page_rb, the $7FFD latch readback
    byte 5     {sys_sel, div_mapram, div_bank[5:0]}
    byte 6..7  free-running count of accepted M1, low 16 bits

Usage:
    python sim/trace_dump.py capture.bin          # table
    python sim/trace_dump.py capture.bin --hex    # raw records as hex
    python sim/trace_dump.py capture.bin --no-ctx # PC/op only

Capture: any serial terminal that can write raw bytes to a file
(e.g. `python -m serial.tools.miniterm COMx 115200 > cap.bin` on Linux,
or PuTTY's "All session output" logging on Windows -- disable the line
discipline, the stream is binary).
"""
import sys
from pathlib import Path

MAGIC_HDR = b'\xAA\x5A\x54\x01'
MAGIC_END = b'\xAA\x5A\x54\x02'
CTX = ('map', 'trdos', 'automap', 'conmem', 'nmi', 'int', 'wait', 'lost')
# RING_LINES in rtl/dbg/trace_buf.v: the dump wraps there, so `first + k` must
# wrap too (a dump that crosses the end otherwise prints index 32768 onwards).
RING = 32768


def find_magic(data):
    i = data.find(MAGIC_HDR)
    return i


def parse(data):
    """Yield (n, first, lost, lines) for every complete frame in the capture."""
    pos = 0
    frames = 0
    while True:
        i = data.find(MAGIC_HDR, pos)
        if i < 0 or i + 10 > len(data):
            break
        n = data[i + 4] | (data[i + 5] << 8)
        first = data[i + 6] | (data[i + 7] << 8)
        lost = data[i + 8] | (data[i + 9] << 8)
        body = i + 10
        end = body + n * 16
        if end + 4 > len(data):
            print(f'frame at {i}: truncated (need {n * 16 + 14} bytes, '
                  f'have {len(data) - i})', file=sys.stderr)
            pos = i + 1
            continue
        if data[end:end + 4] != MAGIC_END:
            print(f'frame at {i}: bad trailer at {end}, resyncing', file=sys.stderr)
            pos = i + 1
            continue
        lines = [data[body + k * 16:body + k * 16 + 16] for k in range(n)]
        yield first, lost, lines
        frames += 1
        pos = end + 4
    if frames == 0:
        sys.exit(f'no complete trace frame in {len(data)} bytes '
                 f'(header magic {MAGIC_HDR.hex(" ")})')


def rec(line, half):
    b = line[half * 8:half * 8 + 8]
    return {
        'pc': b[0] | (b[1] << 8),
        'op': b[2],
        'ctx': b[3],
        'page': b[4],
        'bank': b[5],
        'cnt': b[6] | (b[7] << 8),
    }


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    path = Path(argv[1])
    show_hex = '--hex' in argv
    show_ctx = '--no-ctx' not in argv
    data = path.read_bytes()

    first, lost, lines = next(parse(data))
    total = len(lines) * 2
    print(f'{path}: {len(data)} bytes, {len(lines)} lines '
          f'({total} records), first line {first}, dropped {lost}')
    if lost:
        print(f'  WARNING: {lost} record(s) were dropped before storage '
              '(write queue overflow or incomplete line at STOP/DUMP)')

    prev = None
    gaps = 0
    for k, line in enumerate(lines):
        idx = (first + k) % RING
        for half in (0, 1):
            r = rec(line, half)
            if show_hex:
                print(f'{idx:5d}.{half}  '
                      f'{line[half * 8:half * 8 + 8].hex(" ")}')
            else:
                flag = ''.join(CTX[i][0].upper() if r['ctx'] >> i & 1 else '.'
                               for i in range(8))
                delta = '' if prev is None else f'+{(r["cnt"] - prev) & 0xFFFF:5d}'
                print(f'{idx:5d}.{half}  {r["pc"]:04X}  {r["op"]:02X}  '
                      f'{r["cnt"]:5d} {delta:>6}  '
                      f'pg{r["page"]:02X} sys{r["bank"] >> 7}'
                      f' mr{r["bank"] >> 6 & 1} b{r["bank"] & 0x3F:02d}'
                      + (f'  {flag}' if show_ctx else ''))
            if prev is not None and (r['cnt'] - prev) & 0xFFFF not in (1, 0):
                gaps += 1
            prev = r['cnt']

    print(f'  counter gaps (records not stored): {gaps}')
    if show_ctx:
        print('  flags: ' + ' '.join(f'{i}={CTX[i]}' for i in range(8)))


if __name__ == '__main__':
    main(sys.argv)
