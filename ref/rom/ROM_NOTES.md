# ZX Spectrum 48K ROM — provenance & verification

## Files in this directory
- **48_original.rom** — Sinclair ZX Spectrum 48K BASIC ROM, 16384 bytes.
  MD5 `4C42A2F075212361C3117015B107FF68`.
  Source: https://github.com/derekfountain/zx-spectrum-pico-rom → `firmware/ROMs/48_original.rom`.
- **zx48.hex** — same bytes, one per line, for `$readmemh` (sim).
- **Spectrum48.asm** — annotated TASM-style disassembly listing
  (ZXSpectrumVault/rom-disassemblies → `Spectrum 48K/Spectrum48.asm`, 20340 lines, upd. 2004).
- **boot.rom** — MiSTang 256 KB bundle (16 slots × 16K). **Slot 11** (file offset 0x2C000)
  is byte-identical to 48_original.rom — independent second source.
  Slots 3/7/13 hold close variants (~1.2 KB differ — MiSTang patches / other revisions).
- 48_pico.rom, if1.rom, retained_diag_v59.rom — other ROMs from the pico repo (reference).
- ZX-Spectrum_20260823.rbf / ZX-Spectrum_20170615.rbf — MiSTer binaries (dead-end notes below).

## Verification (48_original.rom vs Spectrum48.asm)
- Header @0x0000: `F3 AF 11 FF FF C3 CB 11` = DI; XOR A; LD DE,0FFFF; JP 11CB ✓
- JP target 0x11CB: `47 3E 07 D3 FE 3E 3F ED 47` = LD B,A; LD A,07; OUT (FE),A; LD A,3F; LD I,A (reset) ✓
- RST 10 → JP 15F2 = `D9 E5 2A 51 5C` = EXX; PUSH HL; LD HL,(5C51) ✓ (disasm L15F2)
- RST 18 → JP 335B = `CD BF 35` = CALL 35BF ✓ (disasm L335B)
- KSCAN @ **0x028E** (disasm L028E..L02BF) — byte-exact, see below ✓
- Keyword table @0x0096 ("RN","INK","POIN"...), 8×8 font @0x3EA0+, tape strings ✓
- MiSTang boot.rom slot 11 vs 48_original.rom: **0 / 16384 differing bytes** ✓

## KSCAN protocol (disassembly L028E, byte-exact in ROM)
```
L028E:  LD L,$2F        ; 2E 2F
        LD DE,$FFFF     ; 11 FF FF
        LD BC,$FEFE     ; 01 FE FE   (B = row mask on A15..8, C = port $FE)
L0296:  IN A,(C)        ; ED 78
        CPL             ; 2F
        AND $1F         ; E6 1F
        JR Z,L02AB
        LD H,A
        LD A,L
L029F:  INC D
        RET NZ
L02A1:  SUB $08
        SRL H
        JR NC,L02A1
        LD D,E
        LD E,A
        JR NZ,L029F
L02AB:  DEC L
        RLC B           ; FE->FD->FB->F7->EF->DF->BF->7F
        JR C,L0296
```
- Row n selected when **addr[8+n]==0**; columns D0..D4 active low; D5..D7 masked off.
- Key value = **($2F − row) − 8·(col+1) = $27 − row − 8·col** (mod 256).
  CAPS=(r0,c0)→$27, SYMBOL=(r7,c1)→$18, B=(r7,c4)→$00.  Verified for all 40 keys
  and 10 multi-key scenarios by `sim/kscan_sim.py` (mini-Z80 running the real ROM
  bytes); matches the Spectrum48.asm L02A1 value table (2F>27>1F>17>0F>07 /
  2E>26>1E>16>0E>06 ...) and the tail's CP $28/CP $19 ("was $27/$18") checks.
  (Earlier note "$2F − 8·row − 8·(col+1)" was wrong -- it disagreed with its own
  SYMBOL=$18 example; corrected after sim verification.)
- MiSTer FE read packs `{1'b1, mic, 1'b1, key_data[4:0]}` (AND $1F masks D5..D7 anyway).

## KSCAN return convention (sim/kscan_sim.py -- 51/51 scenarios pass)
Scan order: rows 0..7 (B=$FE..$7F), cols 0..4 within a row.  code1/code2 = first/
second key in that order.  Key codes are 0..39 decimal.

| keys pressed | RET | D | E | A | notes |
|---|---|---|---|---|---|
| 0 | Z @02B2 | $FF | $FF | $00 | |
| 1 | Z @02B2 | $FF | code | $00 | |
| 2, code1=$27 | Z @02B5 | $27 | code2 | $28 | CAPS leads |
| 2, code1=$18 | Z @02B8 | $18 | code2 | $19 | SYMBOL leads |
| 2, otherwise | @02BE | code2 | code1 | code2 | Z=(code2=$18), C=(code2<$18) |
| 3+ | NZ @02A0 | code1+1 | code2 | -- | 3rd+ key ignored |

- 2-key generic path swaps via `LD A,E / LD E,D / LD D,A` (@02B9..02BB): **D gets
  code2** -- "most significant shift first" per Spectrum48.asm L737/L803.
- 3+ keys: RET NZ @02A0 fires when INC D gives D≠$00, i.e. D≠$FF before it -- only
  possible after a key was buffered (D=code1 via the L02A7 `LD D,E`).  Caller
  KEYBOARD @02BF does `RET NZ` ("invalid combinations"); the 2646 caller jumps.
- Verified flag values: no-key/1-key F=$50 (Z|H from INC A), CAPS/SYM-lead F=$42 (Z|N).

## Matrix layout (MiSTer keyboard.sv — proven with the real ROM)
```
row0: CAPS  Z  X  C  V        row4: 0 9 8 7 6
row1: A    S  D  F  G         row5: P O I U Y
row2: Q    W  E  R  T         row6: ENTER L K J H
row3: 1    2  3  4  5         row7: SPACE SYMBOL M N B
```
Row n ↔ addr[8+n]==0 (negative logic); column k ↔ data bit Dk (0 = pressed).

## rbf hunt notes (dead end, for the record)
Both MiSTer ZX rbfs are pure-binary bitstreams — no JSON, no RAM-init runs.
`fpga_load_rbf()` just programs the file. The core receives its ROM via **ioctl during
reset**: `load = (reset | ~nBUSACK) & ~nBUSRQ`; ROM bytes land in SDRAM at
`0xA00000 + page_rom*0x4000` (ZX-Spectrum.sv ram_addr mux, `{3'b101, page_rom, addr[13:0]}`).
So no ROM is extractable from the rbf — it comes from the MiSTer loader side.
(MiSTang ships the same ROM inside boot.rom slot 11.)