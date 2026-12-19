"""Build a separate NMI.SYS for the hardware TRD slots (pyz80 1.3.0)."""
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
import tempfile


def installer(source, board):
    """Generate the two private ROM images for --trd-nmi in a prepared tree."""
    rom = bytearray.fromhex((board / 'esxdos090.hex').read_text())
    if sha256(rom).hexdigest() != '9e7e72a5504531c712fdcde069318199cd17dcbc318e061ac61a541afec9eb77':
        raise ValueError('Unsupported DivMMC ROM')
    with tempfile.TemporaryDirectory(dir=board) as tmp:
        patched = Path(tmp) / 'reference.bin'
        build(source, patched)
        image = patched.read_bytes()
        obj = Path(tmp) / 'install.bin'
        subprocess.run([sys.executable, '-m', 'pyz80.pyz80', '--obj=' + str(obj),
                        str(Path(__file__).with_name('trd_install.asm'))], check=True)
        stub = obj.read_bytes()
    stock = (source / 'nmi.sys').read_bytes()
    handler = image[0xda8:]
    if len(stub) > 128 or len(handler) != 246 or len(stock) != 0xd74:
        raise ValueError('Installer layout mismatch')
    jumps = image[0x54f:0x555] + image[0x5f0:0x5f5]
    ext = stub.ljust(128, b'\0') + handler.ljust(256, b'\0') + jumps
    ext = ext.ljust(512, b'\0') + stock
    rom[0x2db:0x2de] = bytes.fromhex('c3 00 10')
    for name, data in [('install.hex', ext.ljust(4096, b'\0')), ('esxdos_trd.hex', rom)]:
        (board / name).write_text(''.join(f'{x:02X}\n' for x in data), encoding='ascii')


def build(source, output):
    for name, digest in [
        ('esxdos.sys', '6438a97fa69869925e13a0c0fd4297091401a6561d3e238472094a66fec64f96'),
        ('nmi.sys', '6771762cb97b1852ac484856defa914a096c19a4e9020cf280f2d73b582739fe'),
    ]:
        original = (source / name).read_bytes()
        if sha256(original).hexdigest() != digest:
            raise ValueError(f'Unsupported {name}')
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
        obj = Path(tmp) / 'handler.bin'
        subprocess.run([sys.executable, '-m', 'pyz80.pyz80', '--obj=' + str(obj),
                        str(Path(__file__).with_name('trd_nmi.asm'))], check=True)
        image = bytearray(original.ljust(0xda8, b'\0') + obj.read_bytes())
    if not 0xdae < len(image) <= 0xf00:
        raise ValueError('Handler does not fit NMI load area')
    # Move both DEC/JR pairs to the handler, preserving SCL and DSK paths.
    image[0x54f:0x555] = bytes.fromhex('c3 a8 2d 00 00 00')
    image[0x5f0:0x5f5] = bytes.fromhex('c3 ab 2d 00 00')
    with output.open('xb') as f:
        f.write(image)
    print(output, len(image), sha256(image).hexdigest())


if __name__ == '__main__':
    build(Path(sys.argv[1]), Path(sys.argv[2]))
