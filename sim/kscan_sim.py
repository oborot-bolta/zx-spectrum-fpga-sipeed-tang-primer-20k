#!/usr/bin/env python3
#=============================================================================
# kscan_sim.py -- mini-Z80 running ROM KSCAN @ $028E against a keyboard
# matrix model.  Arbitrates the key-code formula + KSCAN return convention
# (see ref/rom/ROM_NOTES.md "KSCAN protocol").
#
#   python kscan_sim.py                  full sweep: no-key, 40 singles, 9 multi
#   python kscan_sim.py --trace 0-0,0-1  step trace for one scenario
#
# Keyboard model (matches rtl/keyboard.v):
#   IN A,(C) with addr={B,C}: port $FE selected when addr[7:0]==$FE;
#   row n active when B[n]==0 (B rotates FE FD FB F7 EF DF BF 7F via RLC);
#   column c reads 0 when key (row n, col c) is pressed.
#   Data bus = {1, ear=0, 1, cols[4:0]}  ->  0xA0 | kbd (0=pressed).
#
# Contract under test (hand-derived from tv80 semantics):
#   code(r,k) = ($2F - r) - 8*(k+1) = $27 - r - 8k   (mod 256)
#   0 keys      -> RET Z  @02B2 : D=$FF E=$FF A=$00
#   1 key (r,k) -> RET Z  @02B2 : D=$FF E=code(r,k)
#   2 keys      -> code1 = first key in scan order (row asc, col asc):
#       code1=$27 (CAPS)   -> RET Z @02B5 : D=$27 E=code2 A=$28
#       code1=$18 (SYMBOL) -> RET Z @02B8 : D=$18 E=code2 A=$19
#       otherwise          -> RET   @02BE : D=code2 E=code1 A=code2 Z=(code2=$18)
#   3+ keys     -> RET NZ @02A0 : D=code1+1 E=code2  (3rd+ key ignored)
#=============================================================================
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOKENS = open(os.path.join(HERE, "..", "ref", "rom", "zx48.hex")).read().split()
ROM = bytearray(int(t, 16) for t in TOKENS)
assert len(ROM) == 16384, "ROM size %d" % len(ROM)

ROWS = [
    ("CAPS", "Z", "X", "C", "V"),
    ("A",    "S", "D", "F", "G"),
    ("Q",    "W", "E", "R", "T"),
    ("1",    "2", "3", "4", "5"),
    ("0",    "9", "8", "7", "6"),
    ("P",    "O", "I", "U", "Y"),
    ("ENTER","L", "K", "J", "H"),
    ("SPACE","SYM","M", "N", "B"),
]

Zf, Hf, Nf, Cf = 0x40, 0x10, 0x02, 0x01

def kn(r, k):
    return ROWS[r][k]

def exp_code(r, k):
    return (0x27 - r - 8 * k) & 0xFF

class Z80:
    """Tiny Z80 subset -- just enough to execute KSCAN @ $028E."""

    def __init__(self):
        self.A = self.F = 0
        self.B = self.C = self.D = self.E = self.H = self.L = 0
        self.PC = 0
        self.SP = 0x8000
        self.ram = bytearray(0x10000)
        self.pressed = set()
        self.trace = False

    # ---- register file: 0=B 1=C 2=D 3=E 4=H 5=L 7=A ----
    def rget(self, i):
        return (self.B, self.C, self.D, self.E, self.H, self.L, None, self.A)[i]

    def rset(self, i, v):
        v &= 0xFF
        if   i == 0: self.B = v
        elif i == 1: self.C = v
        elif i == 2: self.D = v
        elif i == 3: self.E = v
        elif i == 4: self.H = v
        elif i == 5: self.L = v
        else:        self.A = v

    # ---- flags ----
    def f_base(self, res):
        """S Y X straight from result bits, Z = (res==0)."""
        f = res & 0xA8
        if res == 0:
            f |= Zf
        return f

    def inc_r(self, i):
        r = self.rget(i)
        res = (r + 1) & 0xFF
        f = self.f_base(res)
        if (r & 0x0F) == 0x0F:
            f |= Hf
        self.rset(i, res)
        self.F = (f & ~Nf & ~Cf) | (self.F & Cf)          # N=0, C preserved

    def dec_r(self, i):
        r = self.rget(i)
        res = (r - 1) & 0xFF
        f = self.f_base(res)
        if (r & 0x0F) == 0:
            f |= Hf
        self.rset(i, res)
        self.F = ((f | Nf) & ~Cf) | (self.F & Cf)         # N=1, C preserved

    def and_n(self, n):
        res = self.A & n
        self.A = res
        self.F = (res & 0xA8) | (Zf if res == 0 else 0) | Hf   # N=0 C=0

    def sub_n(self, n, cp=False):
        a = self.A
        res = (a - n) & 0xFF
        f = res & 0xA8
        if res == 0:
            f |= Zf
        if a < n:
            f |= Cf
        if (a & 0x0F) < (n & 0x0F):
            f |= Hf
        self.F = f | Nf
        if not cp:
            self.A = res

    def cpl(self):
        res = (~self.A) & 0xFF
        self.A = res
        self.F = (res & 0xA8) | (Zf if res == 0 else 0) | Hf | Nf | (self.F & Cf)

    def cb_shift(self, op):
        grp, i = (op >> 3) & 7, op & 7
        v = self.rget(i)
        if   grp == 0: res = ((v << 1) | (v >> 7)) & 0xFF; c = v >> 7       # RLC
        elif grp == 2: res = ((v << 1) | (self.F & Cf)) & 0xFF; c = v >> 7  # RL
        elif grp == 3: res = (v >> 1) | ((v << 7) & 0xFF); c = v & 1        # RR
        elif grp == 4: res = (v << 1) & 0xFF; c = v >> 7                    # SLA
        elif grp == 5: res = (v >> 1) | (v & 0x80); c = v & 1               # SRA
        elif grp == 6: res = ((v << 4) | (v >> 4)) & 0xFF; c = v >> 7       # SLL
        else:          res = v >> 1; c = v & 1                              # SRL
        self.rset(i, res)
        self.F = (res & 0xA8) | (Zf if res == 0 else 0) | (Cf if c else 0)  # H=N=0

    # ---- I/O: port $FE keyboard ----
    def port_fe(self):
        addr = (self.B << 8) | self.C
        fe_sel = (addr & 0xFF) == 0xFE
        row_n = self.B if fe_sel else 0xFF
        rsel = None
        for r in range(8):
            if not (row_n >> r) & 1:
                rsel = r
                break
        kbd = 0x1F
        if rsel is not None:
            for c in range(5):
                if (rsel, c) in self.pressed:
                    kbd &= ~(1 << c)
        return 0xA0 | kbd

    # ---- execution ----
    def step(self):
        pc0 = self.PC
        op = ROM[self.PC]
        self.PC += 1
        ret = None
        if op == 0xED:
            op2 = ROM[self.PC]
            self.PC += 1
            assert op2 == 0x78, "ED %02X @ %04X" % (op2, pc0)
            self.A = self.port_fe()
        elif op == 0xCB:
            self.cb_shift(ROM[self.PC])
            self.PC += 1
        elif op == 0x01:                                        # LD BC,nn
            self.C = ROM[self.PC]; self.B = ROM[self.PC + 1]; self.PC += 2
        elif op == 0x11:                                        # LD DE,nn
            self.E = ROM[self.PC]; self.D = ROM[self.PC + 1]; self.PC += 2
        elif op == 0x2E: self.L = ROM[self.PC]; self.PC += 1   # LD L,n
        elif op == 0x2F: self.cpl()                             # CPL
        elif op == 0x2D: self.dec_r(5)                          # DEC L
        elif op == 0x14: self.inc_r(2)                          # INC D
        elif op == 0x3C: self.inc_r(7)                          # INC A
        elif op == 0x7A: self.A = self.D
        elif op == 0x7B: self.A = self.E
        elif op == 0x7D: self.A = self.L
        elif op == 0x53: self.D = self.E    # LD D,E
        elif op == 0x57: self.D = self.A    # LD D,A
        elif op == 0x5A: self.E = self.D
        elif op == 0x5F: self.E = self.A
        elif op == 0x67: self.H = self.A
        elif op == 0xD6: self.sub_n(ROM[self.PC]); self.PC += 1        # SUB n
        elif op == 0xE6: self.and_n(ROM[self.PC]); self.PC += 1        # AND n
        elif op == 0xFE: self.sub_n(ROM[self.PC], cp=True); self.PC += 1  # CP n
        elif op in (0x20, 0x28, 0x30, 0x38):                           # JR cc,e
            e = ROM[self.PC]
            self.PC += 1
            if e & 0x80:
                e -= 0x100
            hit = {0x20: not self.F & Zf, 0x28: bool(self.F & Zf),
                   0x30: not self.F & Cf, 0x38: bool(self.F & Cf)}[op]
            if hit:
                self.PC = (self.PC + e) & 0xFFFF
        elif op in (0xC0, 0xC8, 0xC9):                                 # RET cc
            hit = {0xC0: not self.F & Zf, 0xC8: bool(self.F & Zf), 0xC9: True}[op]
            if hit:
                lo = self.ram[self.SP]
                hi = self.ram[self.SP + 1]
                self.SP += 2
                ret = (pc0, (hi << 8) | lo)
        else:
            raise ValueError("unhandled op %02X @ %04X" % (op, pc0))
        if self.trace:
            print("  %04X %02X  A=%02X F=%02X B=%02X C=%02X D=%02X E=%02X H=%02X L=%02X"
                  % (pc0, op, self.A, self.F, self.B, self.C, self.D,
                     self.E, self.H, self.L))
        return ret

def run(z80, trace=False, max_steps=100000):
    z80.ram[0x8000] = 0xEF
    z80.ram[0x8001] = 0x02          # sentinel return address $02EF
    z80.PC = 0x028E
    z80.trace = trace
    for _ in range(max_steps):
        r = z80.step()
        if r:
            return r
    raise RuntimeError("KSCAN did not RET in %d steps" % max_steps)

def expected(pressed):
    keys = sorted(pressed)
    n = len(keys)
    if n == 0:
        return dict(ret=0x02B2, A=0x00, D=0xFF, E=0xFF)
    c1 = exp_code(*keys[0])
    if n == 1:
        return dict(ret=0x02B2, A=0x00, D=0xFF, E=c1)
    c2 = exp_code(*keys[1])
    if n == 2:
        if c1 == 0x27:
            return dict(ret=0x02B5, A=0x28, D=0x27, E=c2)
        if c1 == 0x18:
            return dict(ret=0x02B8, A=0x19, D=0x18, E=c2)
        return dict(ret=0x02BE, A=c2, D=c2, E=c1)   # swap: D=key2 E=key1
    return dict(ret=0x02A0, D=(c1 + 1) & 0xFF, E=c2)   # 3+ keys: RET NZ

def main():
    argv = sys.argv[1:]
    trace_keys = None
    if "--trace" in argv:
        spec = argv[argv.index("--trace") + 1]
        trace_keys = {tuple(int(x) for x in t.split("-")) for t in spec.split(",")}

    sc = [(frozenset(), "no key")]
    for r in range(8):
        for k in range(5):
            sc.append((frozenset([(r, k)]), kn(r, k)))
    sc += [
        (frozenset([(0, 0), (0, 1)]),       "CAPS+Z (same row)"),
        (frozenset([(0, 0), (2, 0)]),       "CAPS+Q (diff row)"),
        (frozenset([(7, 1), (0, 0)]),       "SYM+CAPS"),
        (frozenset([(7, 1), (7, 0)]),       "SYM+SPACE"),
        (frozenset([(0, 2), (7, 1)]),       "X+SYM"),
        (frozenset([(0, 1), (0, 3)]),       "Z+C (swap path)"),
        (frozenset([(2, 3), (6, 1)]),       "R+L"),
        (frozenset([(0, 0), (0, 1), (0, 2)]),   "CAPS+Z+X (3 cols)"),
        (frozenset([(0, 0), (1, 0), (2, 0)]),   "CAPS+A+Q (3 rows)"),
        (frozenset([(3, 0), (3, 1), (5, 2)]),   "1+2+I (mixed)"),
    ]

    fails = 0
    ran = 0
    for pressed, label in sc:
        if trace_keys is not None and pressed != trace_keys:
            continue
        z = Z80()
        z.pressed = pressed
        raddr, retpc = run(z)
        exp = expected(pressed)
        ok = (raddr == exp["ret"]) and all(
            getattr(z, reg) == val for reg, val in exp.items() if reg != "ret")
        want_z = None
        if exp["ret"] != 0x02A0:
            if exp["ret"] == 0x02BE:
                c2 = exp_code(*sorted(pressed)[1])
                want_z = (c2 == 0x18)
            else:
                want_z = True
        ok = ok and (want_z is None or bool(z.F & Zf) == want_z)
        ran += 1
        if not ok:
            fails += 1
        names = "+".join(kn(r, k) for r, k in sorted(pressed)) or "-"
        print("%-20s ret=%04X  A=%02X D=%02X E=%02X F=%02X  [%s]  %s"
              % (label, raddr, z.A, z.D, z.E, z.F, names, "ok" if ok else "FAIL"))
    print("\n%d scenarios, %d fail" % (ran, fails))

if __name__ == "__main__":
    main()