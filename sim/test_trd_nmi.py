"""Run the patched Z80 dispatch and transfer with mocked RST 8 and slot ports."""
from pathlib import Path
import sys
import z80

image = Path(sys.argv[1]).read_bytes()
try:
    disk = Path('board/DISK.TRD').read_bytes()
except FileNotFoundError:
    sys.exit('board/DISK.TRD is missing: put a 640 KiB TRD image there (see '
             'the HOWTO section "Выбор TRD через F12 в экспериментальной сборке '
             'с trd_mount")')


def check(key, content, expected, model=1):
    cpu = z80.Z80Machine()
    m = cpu.memory
    m[0x2000:0x2000+len(image)] = image
    m[0x3e01:0x3e07] = b'X.TRD\0'
    m[0x3aaa] = model
    m[0x3aa6:0x3aa8] = (0xff00+2*(model==2)).to_bytes(2, 'little')
    m[0xff00:0xff02] = b'\x34\x81'
    m[0x3dc0:0x3dc2] = b'\x23\x20'
    m[0x3aad] = 16
    cpu.sp = 0x3dc0
    cpu.hl = 0x3e00
    cpu.pc = 0x254f
    cpu.a = {'SCL': 2, 'DSK': 3}.get(key, 1)
    if key in ('A', 'B'):
        cpu.pc, cpu.a, cpu.hl, cpu.de = 0x25f0, 6, 0x3e01, (4 if key == 'A' else 5) << 8
    for stop in (8, 0x2023, 0x200e, 0x25ae, 0x265b, 0x25f5):
        cpu.set_breakpoint(stop)
    m[0x2aaf] = 0xc9  # directory close
    state, pos, closed = 0xa0, 0, False
    sent = bytearray()

    def out(port, value):
        nonlocal state
        if port & 255 == 0xf7:
            sent.append(value)
            if len(sent) == 655360:
                state = 0xa6
        else:
            assert port & 255 == 0xf3
            if value == 0xac:
                assert state == 0xa6 and closed
            state = {0x51: 0xa4, 0xac: 0xaa, 0: 0xa0}[value]

    cpu.set_input_callback(lambda port: state)
    cpu.set_output_callback(out)
    for _ in range(5000):
        cpu.run()
        if cpu.pc == expected:
            break
        if cpu.pc != 8:
            continue
        ret = m[cpu.sp] + 256*m[cpu.sp+1]
        cpu.pc, cpu.sp = ret+1, cpu.sp+2
        op = m[ret]
        cpu.af = 0
        if op == 0x9a:
            assert cpu.hl == 0x3e01
            cpu.a = 3
        elif op == 0x9d:
            chunk = content[pos:pos+cpu.bc]
            m[cpu.hl:cpu.hl+len(chunk)] = chunk
            pos += len(chunk)
            cpu.bc = len(chunk)
        else:
            assert op == 0x9b
            closed = True
    assert cpu.pc == expected, (key, hex(cpu.pc), pos)
    if expected == 0x2023:
        assert sent == content and state == 0xaa
        assert cpu.sp == 0x3dc2
        cpu.sp = int.from_bytes(m[0x3aa6:0x3aa8], 'little')-2*(model==2)
        m[0x1ffa] = m[0x52] = m[0x3d00] = 0xc9
        cpu.pc = 0x1ffa
        cpu.set_breakpoint(0x3d00)
        cpu.set_breakpoint(0x8134)
        cpu.run()
        if key == 'Enter':
            assert cpu.pc == 0x3d00 and cpu.sp == 0xff00
            cpu.clear_breakpoint(0x3d00)
            cpu.run()
        assert cpu.pc == 0x8134 and cpu.sp == 0xff02
    else:
        assert state == 0xa0
        if expected == 0x200e:
            assert cpu.sp == 0x3dc2
    print(key, len(content), 'PASS')


check('Enter', disk, 0x2023)
check('Enter', disk, 0x2023, 2)
check('A', disk[::-1], 0x2023)
check('A', disk[:1000], 0x200e)
check('Enter', disk+b'x', 0x200e)
check('SCL', b'', 0x25ae)
check('DSK', b'', 0x265b)
check('B', b'', 0x25f5)
