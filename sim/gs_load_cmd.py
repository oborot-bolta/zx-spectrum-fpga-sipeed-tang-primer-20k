"""End-to-end run of the .gsload dot command on a Z80 model.

board/gs_load.asm is the ZX half of the General Sound BIOS preload; the FPGA
half is rtl/gs_load.v and is covered by sim/tb_gs_load.v.  Neither test can see
the other side, so this file pins the byte protocol they share by running the
real assembled command against a model of the port behaviour:

  * one data byte per poll of the busy flag (a write while busy is a protocol
    error and is counted as `dropped`),
  * start/commit order and the status bits the ZX code reads,
  * the file handling: 64 F_READs of 512 bytes and the F_CLOSE before commit,
  * the error paths: missing file, short file, wrong signature, DDR fault and
    a bridge that never releases busy.

The esxDOS calls are faked with the 0.9.0 dot-command conventions: RST 8 with
the call number in the byte after it, HL (not IX) for the file name, F_READ
returns the count in BC.  RST $10 collects the printed characters.

    python sim/gs_load_cmd.py            (needs pyz80 on PYTHONPATH)
"""
import subprocess
import sys
from pathlib import Path

import z80

ROOT = Path(__file__).resolve().parents[1]
OBJ = ROOT / 'out_review/suite/gsload.bin'
SRC = ROOT / 'board/gs_load.asm'
RST8, RST10, DONE = 0x0008, 0x0010, 0xFFFE
ENTRY, BUF, TAIL, STACK = 0x2000, 0x3000, 0x3800, 0xA000
SIZE = 32768
SIG = b'\xf3\xc3\x48\x01'
FA_READ = 0x01


def assemble():
    OBJ.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, '-m', 'pyz80.pyz80', '--obj=' + str(OBJ), str(SRC)],
                   check=True, stdout=subprocess.DEVNULL)
    return OBJ.read_bytes()


class Ports:
    """rtl/gs_load.v plus the gs_service bridge behind it."""

    def __init__(self, data, latency=2, fault_at=None):
        self.image = bytearray(len(data))
        self.data = data
        self.latency = latency
        self.fault_at = fault_at
        self.count = 0
        self.busy = 0
        self.err = False
        self.ok = False
        self.armed = False          # rtl/gs_load.v: only $51 enables data
        self.dropped = 0
        self.stray = 0
        self.starts = 0
        self.commits = 0

    def status(self):
        # rtl/gs_load.v: {4'ha, bios_ok, err, full, busy}
        return (0xA0 | (self.ok << 3) | (self.err << 2)
                | ((self.count == SIZE) << 1) | (self.busy > 0))

    def out(self, port, value):
        port &= 0xFF
        if port == 0xBF:
            if value == 0x51:
                self.starts += 1
                self.count = 0
                self.err = False
                self.ok = False
                self.armed = True
                self.busy = 0
            elif value == 0xAC:
                if self.count == SIZE and not self.err:
                    self.commits += 1
                    self.ok = True
                    self.armed = False
            else:
                raise AssertionError(f'unknown control {value:02x}')
        elif port == 0xB7:
            if self.busy:
                self.dropped += 1          # the RTL drops it and does not count
                return
            if not self.armed:
                self.stray += 1            # no $51 yet (or already committed)
                return
            if self.ok or self.err or self.count == SIZE:
                return
            if self.fault_at is not None and self.count == self.fault_at:
                self.err = True            # sticky: the byte is lost
                return
            self.image[self.count] = value
            self.count += 1
            self.busy = self.latency
        else:
            raise AssertionError(f'unexpected output port {port:02x}')

    def inp(self, port):
        port &= 0xFF
        if port != 0xB7:
            raise AssertionError(f'unexpected input port {port:02x}')
        if self.busy:
            self.busy -= 1
        return self.status()


def read_cstr(m, addr):
    out = bytearray()
    while True:
        byte = m.memory[addr]
        if byte in (0, 13):
            return bytes(out)
        out.append(byte)
        addr += 1


def run(code, tail, file_data, wanted=b'GS105B.ROM', exists=True,
        latency=2, fault_at=None, close_fail=False):
    m = z80.Z80Machine()
    mem = bytearray(0x10000)
    mem[ENTRY:ENTRY + len(code)] = code
    if tail:
        mem[TAIL:TAIL + len(tail) + 1] = tail + b'\r'
    m.set_memory_block(0, bytes(mem))
    m.set_memory_block(STACK, bytes([DONE & 0xFF, DONE >> 8]))
    m.pc = ENTRY
    m.sp = STACK
    m.hl = TAIL if tail else 0

    ports = Ports(file_data, latency, fault_at)
    state = {'pos': 0, 'handle': 1, 'opened': [], 'closed': 0,
             'close_commits': [], 'printed': '', 'exists': exists,
             'wanted': wanted, 'close_fail': close_fail}
    m.set_input_callback(ports.inp)
    m.set_output_callback(ports.out)

    def set_a_carry(value, carry):
        m.a = value & 0xFF
        m.f = (m.f | 0x01) if carry else (m.f & 0xFE)

    def pop16():
        addr = m.memory[m.sp] | (m.memory[m.sp + 1] << 8)
        m.sp += 2
        return addr

    def rst8():
        ret = pop16()
        call = m.memory[ret]
        m.pc = ret + 1
        if call == 0x9A:                   # F_OPEN
            name = read_cstr(m, m.hl)
            state['opened'].append(name)
            if not state['exists'] or name != state['wanted']:
                set_a_carry(5, True)       # no such FILE or DIR
            else:
                state['pos'] = 0
                set_a_carry(state['handle'], False)
        elif call == 0x9D:                 # F_READ: A = handle, HL, BC
            length = m.bc
            left = len(file_data) - state['pos']
            count = max(0, min(length, left))
            m.memory[m.hl:m.hl + count] = file_data[state['pos']:state['pos'] + count]
            state['pos'] += count
            m.bc = count
            set_a_carry(m.a, False)
        elif call == 0x9B:                 # F_CLOSE
            state['closed'] += 1
            # Record when the close happened relative to the commit: the
            # success path closes only after $AC.
            state['close_commits'].append(ports.commits)
            # A close error after a committed image cannot undo the commit
            # (board/gs_load.asm does not report it).
            set_a_carry(7, state['close_fail'])
        else:
            raise AssertionError(f'unknown esxDOS call {call:02x}')

    def rst10():
        ret = pop16()
        state['printed'] += chr(m.a) if 32 <= m.a < 127 or m.a == 13 else '?'
        m.pc = ret

    for addr in (RST8, RST10, DONE):
        m.set_breakpoint(addr)
    # run() also stops on its own events (end of frame), so only the RST
    # addresses are serviced; any other stop simply resumes the command.
    stops = 0
    while m.pc != DONE:
        m.run()
        stops += 1
        if stops > 1000000:
            raise AssertionError(f'command did not return (pc={m.pc:04x})')
        if m.pc == DONE:
            break
        if m.pc == RST8:
            rst8()
        elif m.pc == RST10:
            rst10()
    state.update(carry=bool(m.f & 1), a=m.a, ports=ports, stops=stops)
    return state


def image(tag=0x11):
    body = bytes((i * 37 + (i >> 5) + tag) & 0xFF for i in range(SIZE - len(SIG)))
    return SIG + body


def main():
    code = assemble()
    full = image()
    checked = 0

    def check(name, ok, why=''):
        nonlocal checked
        checked += 1
        if not ok:
            raise AssertionError(f'{name}: {why}')

    # 1. No tail: the built-in name, a full image, the whole protocol.
    r = run(code, b'', full)
    p = r['ports']
    check('default', r['opened'] == [b'GS105B.ROM'], r['opened'])
    check('default', not r['carry'] and r['a'] == 0, (r['carry'], r['a']))
    check('default', bytes(p.image) == full, f'{p.count} bytes')
    check('default', p.ok and p.starts == 1 and p.commits == 1, r['a'])
    check('default', p.dropped == 0 and r['closed'] == 1, p.dropped)
    check('default', p.stray == 0, p.stray)
    check('default', 'GS BIOS 1.05b loaded' in r['printed'], r['printed'])
    check('default', r['stops'] < 200000, r['stops'])

    # 2. An explicit name after leading spaces; spaces are separator, not name.
    r = run(code, b'   other.rom', full, wanted=b'other.rom')
    check('named', r['opened'] == [b'other.rom'], r['opened'])
    check('named', not r['carry'] and bytes(r['ports'].image) == full, r['a'])

    # 3. A tail of spaces only falls back to the built-in name.
    r = run(code, b'     ', full)
    check('spaces', r['opened'] == [b'GS105B.ROM'], r['opened'])
    check('spaces', not r['carry'], r['a'])

    # 4. Short file: the last F_READ returns 511 bytes, the block check rejects
    #    it before the partial block is streamed, so the count never reaches
    #    32768, commit cannot succeed, and nothing of the 64th block is sent.
    short = full[:-1]
    r = run(code, b'', short)
    check('short', r['carry'] and r['a'] == 3, r['a'])
    check('short', not r['ports'].ok and r['ports'].commits == 0, 'committed')
    check('short', r['ports'].count == (64 - 1) * 512, r['ports'].count)
    check('short', r['ports'].count % 512 == 0, r['ports'].count)
    check('short', r['ports'].dropped == 0 and r['closed'] == 1, r['closed'])
    check('short', 'failed' in r['printed'], r['printed'])

    # 5. Wrong image: the signature check runs before the first byte is sent.
    bad = b'\x00' + full[1:]
    r = run(code, b'', bad)
    check('signature', r['carry'] and r['a'] == 4, r['a'])
    check('signature', r['ports'].count == 0 and not r['ports'].ok, r['ports'].count)
    check('signature', r['ports'].starts == 1, r['ports'].starts)

    # 6. DDR fault: the bridge rejects the byte, the loader stops and reports.
    r = run(code, b'', full, fault_at=1000)
    check('fault', r['carry'] and r['a'] == 6, r['a'])
    check('fault', r['ports'].err and r['ports'].count == 1000, r['ports'].count)
    check('fault', not r['ports'].ok and r['ports'].commits == 0, 'committed')
    check('fault', r['ports'].dropped == 0, r['ports'].dropped)

    # 7. Bridge never releases busy: the bounded poll gives up with an error.
    r = run(code, b'', full, latency=300)
    check('stuck', r['carry'] and r['a'] == 6, r['a'])
    check('stuck', not r['ports'].ok, 'committed')

    # 8. Missing file: the esxDOS code is passed straight through, and no
    #    F_CLOSE follows a failed F_OPEN.
    r = run(code, b'', full, exists=False)
    check('missing', r['carry'] and r['a'] == 5, r['a'])
    check('missing', r['closed'] == 0 and r['ports'].starts == 0, r['closed'])

    # 9. F_CLOSE failing after the commit: the image is already in the DDR, so
    #    the command must still report success (board/gs_load.asm:158).
    r = run(code, b'', full, close_fail=True)
    check('closeerr', not r['carry'] and r['a'] == 0, (r['carry'], r['a']))
    check('closeerr', r['ports'].ok and r['ports'].commits == 1,
          r['ports'].commits)
    # The close must come after the commit, otherwise this scenario would not
    # exercise the "close error after $AC" path at all.
    check('closeerr', r['close_commits'] == [1], r['close_commits'])
    check('closeerr', 'GS BIOS 1.05b loaded' in r['printed'], r['printed'])

    # 10. Model fidelity, checked on Ports directly: rtl/gs_load.v accepts a
    #     byte only after $51 (`armed`), so a stray write before the start (or
    #     after the commit) must not reach the image.
    unit = Ports(full)
    unit.out(0xB7, 0x5a)
    check('armed', unit.count == 0 and unit.stray == 1, unit.count)
    check('armed', unit.image[0] == 0, unit.image[0])

    print(f'PASS gs_load_cmd checks={checked} bytes={len(code)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
