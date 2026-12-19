import sys, collections

# stat_log frame (14 bytes), image zx_auto17 (signature nibble $8x):
#   AA 55 st ahi alo 0D cnt b6 b5 b4 b3 b2 b1 b0
#   addr = {ahi,alo} address of the LAST M1 fetch (the Z80 PC)
#   st   = {usb_alive, tmds_lock, div_map, rst_sync, flags_lo}
#          flags_lo = high nibble of the byte the CPU sampled at the FIRST
#          $0038 fetch: $F = 48K ROM vector (good lag), $1 = overlay stub
#   b6 = {ddr_fault, tag_v, bank[5:0]}          div_ram line cache
#   b5 = {cold_done, pres, calib, dstate[2:0], cmd_rdy, wrdy}
#   b4 = mt_addr[15:8]   first entry-point fetch served with the overlay closed
#   b3 = mt_addr[7:0]    ($FFFF = none after the cold-init exit)
#   b2 = {ddr_ok, cal_v1, cold_ready, st_wr_req[4:0]}
#   b1 = flags2 = {mapOff, 012A, first38v, mt_seen, 0101, 1FF8exit, mapram, calib}
#   b0 = {$8, nmi[3:0]}                         frame signature ($80..$8F)

SIG_MASK = 0x80
if sys.argv[1:2] == ['--nmi']:
    SIG_MASK = 0x90
    del sys.argv[1]

path = sys.argv[1]
raw = open(path, 'rb').read()
frames = []
i = 0
while i <= len(raw) - 14:
    if raw[i] == 0xAA and raw[i + 1] == 0x55 and raw[i + 5] == 0x0D and (raw[i + 13] & 0xF0) == SIG_MASK:
        frames.append(raw[i:i + 14])
        i += 14
    else:
        i += 1

print("frames=%d" % len(frames))
if not frames:
    sys.exit(0)

cnt = [f[6] for f in frames]
wraps = [k for k in range(1, len(frames)) if cnt[k] == 0 and cnt[k - 1] != 0]
gaps = [k for k in range(1, len(frames)) if cnt[k] != ((cnt[k - 1] + 1) & 0xFF)]
print("cnt wraps at %s, discontinuities at %s" % (wraps[:12], gaps[:12]))


def cold_a(b4, b3):
    return ((b4 << 7) | (b3 >> 1)) & 0x7FFF


def flags2_txt(v):
    return "mapOff=%d 012A=%d f38v=%d mt=%d 0101=%d 1FF8=%d mapram=%d calib=%d" % (
        (v >> 7) & 1, (v >> 6) & 1, (v >> 5) & 1, (v >> 4) & 1,
        (v >> 3) & 1, (v >> 2) & 1, (v >> 1) & 1, v & 1)


def row(k, f):
    pc = (f[3] << 8) | f[4]
    b6, b5, b4, b3, b2, b1 = f[7], f[8], f[9], f[10], f[11], f[12]
    st = f[2]
    cold_ready = (b2 >> 5) & 1
    if SIG_MASK == 0x90:
        second = 'NMI=%d 0066=%02X flags=%02X' % (f[13] & 15, b4, b3)
    else:
        second = ("mt_addr=%04X" % ((b4 << 8) | b3)) if cold_ready else ("a=%5d" % cold_a(b4, b3))
    print("%4d cnt=%02X st=%02X %s%s%s%s f38hi=%X PC=%04X | fault=%d tag=%d bank=%2d | "
          "done=%d pres=%d calib=%d dst=%d crdy=%d wrdy=%d | %s | "
          "ddr_ok=%d calv1=%d cold=%d wq=%2d | f2=%02X %s" % (
              k, f[6], st,
              'usb' if st & 0x80 else '---', 'lock' if st & 0x40 else 'NOLK',
              'DIV' if st & 0x20 else 'ram', 'rst' if st & 0x10 else 'RST',
              st & 0x0F, pc,
              b6 >> 7, (b6 >> 6) & 1, b6 & 0x3F,
              b5 >> 7, (b5 >> 6) & 1, (b5 >> 5) & 1, (b5 >> 2) & 7,
              (b5 >> 1) & 1, b5 & 1, second,
              b2 >> 7, (b2 >> 6) & 1, cold_ready, b2 & 0x1F,
              b1, flags2_txt(b1)))


print("st:", collections.Counter('%02X' % f[2] for f in frames))
print("f38 hi nibble:", collections.Counter('%X' % (f[2] & 0x0F) for f in frames))
print("flags2:", collections.Counter('%02X %s' % (f[12], flags2_txt(f[12])) for f in frames))
print("b2:", collections.Counter('%02X' % f[11] for f in frames))
print("b5:", collections.Counter('%02X' % f[8] for f in frames))
print("b6:", collections.Counter('%02X' % f[7] for f in frames))
print("sig:", collections.Counter('%02X' % f[13] for f in frames))
print("PC top:", " ".join("%04X" % a for a, _ in
                          collections.Counter((f[3] << 8) | f[4] for f in frames).most_common(12)))
mt = collections.Counter((f[9] << 8) | f[10] for f in frames if (f[11] >> 5) & 1)
if SIG_MASK == 0x90:
    print('NMI flags b7..b0: ZX66 OV66 OV68 RD3DF9 M13415 SPIboot SPIafter RXnonFF')
    print('0066:flags:', collections.Counter('%02X:%02X' % (f[9],f[10]) for f in frames))
elif mt:
    print("mt_addr:", " ".join("%04X x%d" % (a, n) for a, n in mt.most_common(6)))

if len(sys.argv) > 2:
    a = int(sys.argv[2])
    z = min(int(sys.argv[3]), len(frames)) if len(sys.argv)>3 else len(frames)
    for k in range(a, z):
        row(k, frames[k])
else:
    for k in range(0, min(10, len(frames))):
        row(k, frames[k])
