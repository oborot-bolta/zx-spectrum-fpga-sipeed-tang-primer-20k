import sys, collections
raw = open(sys.argv[1], 'rb').read()
frames = []
i = 0
while i <= len(raw) - 14:
    if raw[i] == 0xAA and raw[i+1] == 0x55 and raw[i+5] == 0x0D and (raw[i+13] & 0xF0) == 0x80:
        frames.append(raw[i:i+14]); i += 14
    else:
        i += 1

def key(f):
    return (f[2] & 0x20, f[12], (f[11] >> 5) & 1)

segs = []
for k, f in enumerate(frames):
    kk = key(f)
    if not segs or segs[-1][2] != kk:
        segs.append([k, k + 1, kk])
    else:
        segs[-1][1] = k + 1

print("segments:", len(segs))
for a, z, kk in segs:
    pcs = collections.Counter('%04X' % ((f[3] << 8) | f[4]) for f in frames[a:z])
    print("%5d..%5d (%4d) map=%d f2=%02X crdy=%d  PC: %s" % (
        a, z - 1, z - a, kk[0], kk[1], kk[2],
        " ".join("%s x%d" % (p, n) for p, n in pcs.most_common(6))))
