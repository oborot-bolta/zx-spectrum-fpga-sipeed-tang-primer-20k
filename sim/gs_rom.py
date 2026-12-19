"""Validate GS 1.05b MIF and emit little-endian 128-bit DDR lines.

    python sim/gs_rom.py <out.hex> [out.rom]

The optional second argument writes the same bytes as a plain 32 KiB image,
which is the file the ZX-side loader (.gsload) streams from the SD card.
"""
import hashlib
import re
import sys
from pathlib import Path

rom = bytearray()
for line in (Path(__file__).resolve().parents[1] / 'rtl/gs105b.mif').read_text().splitlines():
    match = re.fullmatch(r'([0-9A-F]+): (.*);', line.strip())
    if match:
        if int(match[1], 16) != len(rom):
            raise ValueError('Non-contiguous GS ROM')
        rom.extend(bytes.fromhex(match[2]))
if hashlib.sha256(rom).hexdigest() != '9948ec9617365fb1913b0c56e00d5f6b6a36084875cca16debae270a4c6e6adf':
    raise ValueError('Unexpected GS ROM')
if len(rom) != 32768:
    raise ValueError(f'Unexpected GS ROM size {len(rom)}')
Path(sys.argv[1]).write_text(''.join(rom[i:i+16][::-1].hex()+'\n' for i in range(0,len(rom),16)), encoding='ascii')
if len(sys.argv) > 2:
    Path(sys.argv[2]).write_bytes(rom)
