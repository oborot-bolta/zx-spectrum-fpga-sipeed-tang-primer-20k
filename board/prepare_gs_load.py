"""Assemble board/gs_load.asm into the esxDOS dot command file (pyz80 1.3.0).

    python board/prepare_gs_load.py out_review/gs/gsload

The result is the file that goes to /BIN on the SD card as `gsload`; it is run
from BASIC as `.gsload [file]` and streams GS105B.ROM into the General Sound
BIOS window (see doc/HOWTO.md and rtl/gs_load.v).

Checks kept here on purpose: the command must fit the dot area esxDOS 0.9.0
actually reads ($2000..$3CFF, the loader reads $1D00 bytes), must stay clear
of its own 512-byte block buffer, and must carry the built-in "GS105B.ROM"
default name.  All three are easy to lose while editing the source and none of
them shows up in any testbench.
"""
from pathlib import Path
import os
import subprocess
import sys

DOT_SIZE = 0x1d00          # esxDOS reads $2000..$3CFF into the dot bank
CODE_MAX = 0x1000          # BUF is at $3000 (board/gs_load.asm)
START = b'\x7c\xb5'        # ld a,h : or l -- the tail test at $2000


def pyz80_env():
    # pyz80 is not installed globally: it lives in the unpacked tool tree
    # (out_review/ztools), which the suite puts on PYTHONPATH.  Add it here too
    # so prepare_models.py --gs works from a plain shell.
    tools = Path(__file__).resolve().parents[1] / 'out_review/ztools'
    if not tools.is_dir():
        return None
    env = dict(os.environ)
    old = env.get('PYTHONPATH')
    env['PYTHONPATH'] = str(tools) + (os.pathsep + old if old else '')
    return env


def main():
    output = Path(sys.argv[1])
    source = Path(__file__).with_name('gs_load.asm')
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, '-m', 'pyz80.pyz80', '--obj=' + str(output),
                    str(source)], check=True, env=pyz80_env())
    image = output.read_bytes()
    if len(image) > DOT_SIZE:
        raise ValueError(f'{source.name} is {len(image)} bytes, the dot area is {DOT_SIZE}')
    if len(image) > CODE_MAX:
        raise ValueError(f'{source.name} reaches the block buffer at $3000')
    if not image.startswith(START):
        raise ValueError(f'{source.name} does not start at the command entry')
    if b'GS105B.ROM\x00' not in image:
        raise ValueError(f'{source.name} lost the default file name')
    if b'\xf3\xc3\x48\x01' not in image:
        raise ValueError(f'{source.name} lost the BIOS signature check')
    print(output, len(image))


if __name__ == '__main__':
    main()
