"""Prepare an isolated Gowin TSFM build. Never program hardware here."""
from argparse import ArgumentParser
from pathlib import Path
from shutil import copytree, copy2
import re


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="new directory")
    parser.add_argument("--auto19", action="store_true", help="binary UART and automatic NMI")
    parser.add_argument("--place", type=int, choices=range(5), default=0)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    dst = args.destination.resolve()
    for folder in ("rtl", "constraints", "ip"):
        if root / folder in dst.parents:
            parser.error("destination inside source")
    dst.mkdir(parents=True, exist_ok=False)
    for folder in ("rtl", "constraints", "ip"):
        copytree(root / folder, dst / folder)
    board = dst / "board"
    board.mkdir()
    for path in (root / "board").glob("*.hex"):
        copy2(path, board)
    top = dst / "rtl/zx_top.v"
    text = top.read_text(encoding="utf-8")
    for param in (["TSFM_EN", "DBG_STAT", "AUTO_NMI"] if args.auto19 else ["TSFM_EN"]):
        text, count = re.subn(rf"(parameter\s+{param}\s*=\s*1'b)0", r"\g<1>1", text)
        if count != 1:
            raise ValueError(param)
    top.write_text(text, encoding="utf-8")
    files = [dst / "rtl/tsfm.v", dst / "rtl/tsfm_mix.v"]
    files += sorted((dst / "rtl/jt03").rglob("*.v"))
    project = "zx_primer20k.gprj"
    template = (root / "board" / project).read_text(encoding="utf-8")
    entries = "".join(f'        <File path="../{p.relative_to(dst).as_posix()}" '
                      'type="file.verilog" enable="1"/>\n' for p in files)
    (board / project).write_text(template.replace("<FileList>", "<FileList>\n" + entries),
                                 encoding="utf-8")
    tcl = (root / "board/build.tcl").read_text(encoding="utf-8")
    (board / "build.tcl").write_text(tcl.replace("\nrun all", f"\nset_option -place_option {args.place}\nrun all"),
                                      encoding="utf-8")
    print(board)


if __name__ == "__main__":
    main()
