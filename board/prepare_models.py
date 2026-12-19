"""Prepare an isolated multi-model Gowin project without building it."""
from argparse import ArgumentParser
from hashlib import sha256
from pathlib import Path
import re
import subprocess
import sys


ROM_SHA256 = {
    "128-0.rom": "3ba308f23b9471d13d9ba30c23030059a9ce5d4b317b85b86274b132651d1425",
    "128-1.rom": "8d93c3342321e9d1e51d60afcd7d15f6a7afd978c231b43435a7c0757c60b9a3",
    "128p-0.rom": "633343620691a592c706d18c927fd539b7069a5d0fb7011bcd3bfc94be418681",
    "128p-1.rom": "8d93c3342321e9d1e51d60afcd7d15f6a7afd978c231b43435a7c0757c60b9a3",
}

# The 48K image the compact patch is verified against.  Without this pin a byte
# swapped inside the 20 constants (or inside the forced window) still yields 20
# differences, and the self-check would happily reproduce the corrupted file.
# This is the SHA-256 of the decoded 16384-byte image, not of the text file:
# core.autocrlf=true rewrites board/zx48.hex as CRLF on checkout, so the file's
# own hash (`Get-FileHash` -> 0612194a82ba8c1157d7dea02dc96da7a18129fc7a91
# 3b36933b3893dc94ba61 today) depends on line endings and must not be pinned.
ZX48_SHA256 = "d55daa439b673b0e3f5897f99ac37ecb45f974d1862b4dadb85dec34af99cb42"

# TR-DOS 6.05E / BETA1024, the Beta 128 ROM both references use.  Pinned like
# the ZX images: a swapped byte would still produce a 16384-line hex file.
TRDOS_SHA256 = "0c2491c347c731015aca7d54a8daaf4bb0d00c97e118777f7a22ea0899c1dd43"


def read_roms(folder):
    roms = {}
    for name, expected in ROM_SHA256.items():
        data = (folder / name).read_bytes()
        if len(data) != 16384 or sha256(data).hexdigest() != expected:
            raise ValueError(f"{name}: unexpected length or SHA-256")
        roms[name] = data
    if roms["128-1.rom"] != roms["128p-1.rom"]:
        raise ValueError("Pentagon ROM1 differs from Spectrum 128 ROM1")
    return roms


def read_trdos(root):
    """TR-DOS ROM (stage 2): 16K, pinned; both reference trees must agree."""
    path = root / "ref/tang9k-speccy/rom/src/trdos.rom"
    data = path.read_bytes()
    if len(data) != 16384 or sha256(data).hexdigest() != TRDOS_SHA256:
        raise ValueError(f"{path}: unexpected length or SHA-256")
    other = root / "ref/tang20k-speccy/rom/src/trdos.rom"
    if other.is_file() and other.read_bytes() != data:
        raise ValueError("tang20k trdos.rom differs from the tang9k one")
    return data


def route_trdos_drive_a(data):
    """6.05E BETA1024 treats A and B as RAM disks. Keep only B on RAM."""
    image = bytearray(data)
    # Each dispatcher already handles B before testing for A. Repeat CP 1
    # instead of CP 0, preserving A, instruction lengths and branch targets.
    for pc, branch in ((0x3807, 0x28),   # sector transfer
                       (0x39CB, 0xC2),   # drive select
                       (0x39E1, 0xC0)):  # format dispatch
        if image[pc:pc + 3] != bytes((0xFE, 0, branch)):
            raise ValueError(f"Unexpected TR-DOS dispatch at {pc:04X}")
        image[pc + 1] = 1
    return bytes(image)


def make_patch(base, pentagon):
    cases = [f"            14'h{addr:04X}: q = 8'h{value:02X};\n"
             for addr, value in enumerate(pentagon) if value != base[addr]]
    if len(cases) != 65:
        raise ValueError(f"Expected 65 ROM0 differences, found {len(cases)}")
    # Both stock menus say '128'. Label only the Pentagon ROM0 overlay.
    title = 0x2755
    for image in (base, pentagon):
        if image[title:title + 9] != b'128     \xff':
            raise ValueError('Unexpected ROM0 menu title')
    cases.extend(f"            14'h{addr:04X}: q = 8'h{value:02X};\n"
                 for addr, value in enumerate(b'PENTAGON', title))
    return """module pentagon_rom_patch(
    input wire [13:0] addr,
    input wire [7:0] base,
    output reg [7:0] q
);
    always @* begin
        case (addr)
""" + "".join(cases) + """            default: q = base;
        endcase
    end
endmodule
"""


# The 48K BASIC ROM is $FF across this 1170-byte window, so whatever ROM1
# holds there is irrelevant: one range compare replaces 1157 constants.
FORCED_FF = (0x386E, 0x3CFF)


def read_48k(path):
    values = bytes(int(line, 16) for line in path.read_text(encoding="ascii").split())
    if len(values) != 16384:
        raise ValueError(f"{path}: expected 16384 bytes, found {len(values)}")
    # Pin the image itself: a byte swapped inside the 20 constants (or inside
    # the forced window) keeps the difference count at 20, so the count check
    # below cannot notice it -- the reference and the patch share this file.
    if sha256(values).hexdigest() != ZX48_SHA256:
        raise ValueError(f"{path}: unexpected SHA-256 (48K ROM image is pinned)")
    return values


def make_48_patch(base, basic48):
    """48K BASIC = Spectrum 128 ROM1 + 20 constants + one forced-$FF window.

    The generated model is verified here against board/zx48.hex byte for byte,
    so the 48K image cannot silently drift from the BSRAM it replaces.
    """
    values = [(addr, value) for addr, value in enumerate(basic48)
              if value != base[addr] and not FORCED_FF[0] <= addr <= FORCED_FF[1]]
    if len(values) != 20:
        raise ValueError(f"Expected 20 48K ROM differences, found {len(values)}")
    patch = """module zx48_rom_patch(
    input wire [13:0] addr,             // must be the REGISTERED ROM address
    input wire [7:0] base,              // ROM1 byte for the same address
    output reg [7:0] q
);
    // 48K BASIC is the Spectrum 128 ROM1 image with 20 constants replaced and
    // $386E-$3CFF (all $FF in the 48K ROM) forced blank, so no separate 16K
    // BSRAM copy is needed.  Generated by board/prepare_models.py.
    always @* begin
        case (addr)
""" + "".join(f"            14'h{addr:04X}: q = 8'h{value:02X};\n"
                 for addr, value in values) + """            default: q = base;
        endcase
        if (addr >= 14'h{lo:04X} && addr <= 14'h{hi:04X}) q = 8'hFF;
    end
endmodule
""".format(lo=FORCED_FF[0], hi=FORCED_FF[1])
    got = bytearray(base)
    for addr, value in values:
        got[addr] = value
    for addr in range(FORCED_FF[0], FORCED_FF[1] + 1):
        got[addr] = 0xFF
    for addr, want in enumerate(basic48):
        if got[addr] != want:
            raise ValueError(f"48K patch mismatch at ${addr:04X}: "
                             f"{got[addr]:02X} != {want:02X}")
    return patch


def packed_rom(board):
    """Pair 16K ROMs with the 4K installer using GW2A's 2048x9 mode."""
    def load(name, size):
        data = bytes.fromhex((board / name).read_text(encoding='ascii'))
        if len(data) != size:
            raise ValueError(f'Unexpected {name} length')
        return data

    rom = load('s128_0.hex', 16384) + load('s128_1.hex', 16384)
    extra = load('install.hex', 4096)
    lines = ['module packed_rom(input wire clk, input wire [13:0] addr,',
             '    output wire [7:0] r0, r1, install_q);',
             'reg [2:0] page;', 'always @(posedge clk) page <= addr[13:11];',
             'wire [7:0] data [0:15];', 'wire [15:0] extra;',
             'assign r0 = data[{1\'b0,page}];', 'assign r1 = data[{1\'b1,page}];',
             'assign install_q = page[0] ? extra[15:8] : extra[7:0];']
    for bank in range(16):
        lines += [f'wire [35:0] q{bank};',
                  f'assign {{extra[{bank}],data[{bank}]}} = q{bank}[8:0];',
                  "pROMX9 #(.BIT_WIDTH(9), .READ_MODE(1'b0),"]
        params = []
        for block in range(64):
            init = 0
            for lane in range(32):
                row = 32 * block + lane
                bit = (extra[2048 * (bank // 8) + row] >> (bank % 8)) & 1
                init |= (rom[2048 * bank + row] | (bit << 8)) << (9 * lane)
            params.append(f"    .INIT_RAM_{block:02X}(288'h{init:072X})")
        lines += [',\n'.join(params), f') bank{bank} (.DO(q{bank}), .CLK(clk),',
                  "    .AD({addr[10:0],3'b000}), .CE(1'b1), .OCE(1'b0), .RESET(1'b0));"]
    (board / 'packed_rom.v').write_text('\n'.join(lines + ['endmodule', '']), encoding='ascii')


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="new directory")
    parser.add_argument("--place", type=int, choices=range(5), default=0)
    parser.add_argument("--preload-trd", action="store_true",
                        help="diagnostic: read DISK.TRD before esxDOS (may disrupt SD startup)")
    parser.add_argument("--auto-nmi", action="store_true", help="diagnostic: trigger NMI after BASIC starts")
    parser.add_argument("--trd-nmi", action="store_true", help="install TRD support in DivMMC RAM for stock esxDOS 0.9.0")
    parser.add_argument('--pack-install', action='store_true',
                        help='use GW2A pROMX9 spare bits for --trd-nmi')
    parser.add_argument('--gs', action='store_true',
                        help='build the General Sound CPU and its BIOS loader ports')
    parser.add_argument('--trace', action='store_true',
                        help='build the M3 bus-trace ring (rtl/dbg/trace_buf.v)')
    parser.add_argument('--fs-usb', action='store_true',
                        help='use the Full-Speed USB host (usb_host_ser, 60 MHz)')
    parser.add_argument('--no-tsfm', action='store_true',
                        help='disable the TSFM FM synth (keeps classic TurboSound AY + mixer); frees ~957 CLS and 2 BSRAM')
    args = parser.parse_args()
    if args.pack_install and not args.trd_nmi:
        parser.error('--pack-install requires --trd-nmi')
    root = Path(__file__).resolve().parents[1]
    dst = args.destination.resolve()
    sources = ("rtl/zx_models.v", "rtl/model_select.v", "rtl/vg93.v", "rtl/trd_reader.v",
               "rtl/sd_host.v", "rtl/trd_boot.v", "rtl/trd_mount.v")
    if args.gs:
        # gs_cpu reuses tv80_core, which is already in the base project file.
        sources += ("rtl/gs_cpu.v", "rtl/gs_service.v", "rtl/gs_load.v")
    # trace_buf.v is already listed in the base project file (like stat_log.v),
    # so --trace only flips the TRACE_EN parameter below; adding the source here
    # would put a second identical <File> entry in the generated .gprj.
    for source in sources:
        if not (root / source).is_file():
            parser.error(f"Missing {source}")
    roms = read_roms(root / "ref/tang9k-speccy/rom/src")
    patch = make_patch(roms["128-0.rom"], roms["128p-0.rom"])
    # read_roms already checked the pinned SHA-256 of 128-1.rom (and of 128p-1,
    # which must stay identical); the 48K image is checked byte for byte below.
    patch48 = make_48_patch(roms["128-1.rom"], read_48k(root / "board/zx48.hex"))
    # Stage 2: the TR-DOS ROM fills the BSRAM blocks the compact 48K ROM freed.
    trdos = route_trdos_drive_a(read_trdos(root))

    subprocess.run([sys.executable, str(root / "board/prepare_tsfm.py"), str(dst),
                    "--auto19", "--place", str(args.place)],
                   check=True, stdout=subprocess.DEVNULL)
    top = dst / "rtl/zx_top.v"
    text = top.read_text(encoding="utf-8")
    for param, old, new in (("AUTO_NMI", 1, int(args.auto_nmi)), ("MULTI", 0, 1), ("COMPACT48", 0, 1),
                            ("TRD_PRELOAD", 1, int(args.preload_trd)),
                            ("TRD_NMI", 0, int(args.trd_nmi)),
                            ("PACK_INSTALL", 0, int(args.pack_install)),
                            ("TRDOS", 0, 1), ("TRD_EN", 0, 1),
                            ("TRACE_EN", 0, int(args.trace)),
                            ("FS_USB", 0, int(args.fs_usb)),
                            ("TSFM_EN", 1, int(not args.no_tsfm))):
        text, count = re.subn(rf"(parameter\s+{param}\s*=\s*1'b){old}\b",
                              rf"\g<1>{new}", text)
        if count != 1:
            raise ValueError(f"Expected one {param} = 1'b{old} in {top}")
    if args.gs:
        # GS_EN sits in an `ifdef pair (the simulation branches keep their own
        # values), so it cannot join the parameter loop above.
        text, count = re.subn(r"(localparam\s+GS_EN\s*=\s*1'b)0\b", r"\g<1>1", text)
        if count != 1:
            raise ValueError(f"Expected one localparam GS_EN = 1'b0 in {top}")
    top.write_text(text, encoding="utf-8")

    board = dst / "board"
    if args.trd_nmi:
        from prepare_trd_nmi import installer
        installer(root / 'esxdos/v090/sys', board)
    for bank in range(2):
        data = roms[f"128-{bank}.rom"]
        (board / f"s128_{bank}.hex").write_text(
            "".join(f"{byte:02X}\n" for byte in data), encoding="ascii")
    # zx_rom reads this with $readmemh, one byte per line like s128_*.hex.
    (board / "trdos.hex").write_text(
        "".join(f"{byte:02X}\n" for byte in trdos), encoding="ascii")
    (board / "pentagon_rom_patch.v").write_text(patch, encoding="ascii")
    (board / "zx48_rom_patch.v").write_text(patch48, encoding="ascii")

    if args.gs:
        # SD staging for the hardware BIOS preload: the dot command goes to
        # /BIN as `gsload`, the image next to the other files (doc/HOWTO.md).
        # gs_rom.hex is the DDR-side copy the GS benches read from board/.
        sd = dst / "sd"
        sd.mkdir()
        subprocess.run([sys.executable, str(root / "sim/gs_rom.py"),
                        str(board / "gs_rom.hex"), str(sd / "GS105B.ROM")], check=True)
        subprocess.run([sys.executable, str(root / "board/prepare_gs_load.py"),
                        str(sd / "gsload")], check=True)

    project = board / "zx_primer20k.gprj"
    text = project.read_text(encoding="utf-8")
    if text.count("<FileList>") != 1:
        raise ValueError(f"Expected one FileList in {project}")
    paths = [f"../{source}" for source in sources] + [
        "pentagon_rom_patch.v", "zx48_rom_patch.v"]
    if args.pack_install:
        packed_rom(board)
        paths.append('packed_rom.v')
    entries = "".join(f'        <File path="{path}" type="file.verilog" enable="1"/>\n'
                      for path in paths)
    project.write_text(text.replace("<FileList>", "<FileList>\n" + entries),
                       encoding="utf-8")
    print(board)
    if args.gs:
        print(dst / "sd")


if __name__ == "__main__":
    main()
