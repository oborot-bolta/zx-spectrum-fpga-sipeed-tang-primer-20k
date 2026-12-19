[Русский — README_RU.md](README_RU.md)

[User guide](doc/HOWTO_EN.md) · [Hardware](doc/HARDWARE_EN.md) · [UART](doc/COM22_EN.md) · [Release files](releases/m9-g23/README_EN.md)

# ZX Spectrum FPGA for Sipeed Tang Primer 20K

A ZX Spectrum-compatible FPGA core for the **Sipeed Tang Primer 20K SOM and Dock**
(Gowin **GW2A-LV18PG256**). This repository includes the Verilog RTL, Gowin
project and constraints, simulation testbenches, and ready-to-use release files.

## What works

- **ZX Spectrum 48K and 128K, and Pentagon 1024** with 1 MiB of ZX RAM.
- **HDMI video and audio** at 640×480, 60 Hz.
- **USB keyboard, Kempston mouse, and Kempston joystick** through one USB hub.
  All three were tested together on the board, including mouse reconnection.
- **DivMMC and esxDOS 0.9.0** for SD storage; **TR-DOS/VG93** for reading `.TRD`
  disk images. Writing and formatting TR-DOS disks are not supported.
- **TurboSound 2×AY, SAA1099, and General Sound**. The ready-made G2.3 image
  has the FM part of TSFM disabled; TurboSound and General Sound remain enabled.

## Download and start

1. Download the [G2.3 SRAM bitstream](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/download/m9-g2.3/zx_primer20k.fs)
   and the [SD-card ZIP](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/download/m9-g2.3/sd-card.zip).
   See the [release notes and SHA-256 values](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/tag/m9-g2.3).
2. Back up your card or use a spare FAT16/FAT32 card. Extract the **contents**
   of the ZIP into the root of the card, so `SYS/` and `BIN/` are at the top
   level. Insert or remove the card only when the board is off.
3. Connect HDMI, the USB keyboard (directly or through a hub), and USB-JTAG.
   In Gowin Programmer, load `zx_primer20k.fs` into **SRAM**, not Flash. This
   does not require Flash programming; after power-off, load the SRAM image again.

### Keyboard shortcuts

| Key | Action |
|---|---|
| F1 | Switch to Sinclair ZX Spectrum 128K |
| F2 | Switch to Pentagon 1024 |
| F3 | Switch to ZX Spectrum 48K |
| F12 | Request NMI; from BASIC, open the esxDOS file browser |

Switching models restarts the emulated machine. Do not use F12 as a pause
while TR-DOS is active: its own NMI handler may not return to the program.

## Quick tests

| Feature | How to test |
|---|---|
| USB keyboard | Enter `123` in BASIC. |
| Kempston joystick | Run `PRINT IN 31`. Expect `0` idle, `1` right, `2` left, `4` down, `8` up, `16` fire. Select **Kempston** in games. |
| Kempston mouse | Compare `PRINT IN 64479` (X) and `PRINT IN 65503` (Y) before and after moving the mouse. Reconnect only the mouse and check that the keyboard and joystick still work. |
| SD and TAP | From the root directory, run `.tapein SDCHECK.TAP`, then `LOAD ""` in BASIC. Expect `SD TAP OK`. |
| TR-DOS | From 48 BASIC, press F12 and select `DISK.TRD`. In TR-DOS, run `CAT` and `RUN "TEST"`. Expect `TR-DOS READ OK`. |
| General Sound | From the SD root, run `.gsload`, then `.gsc BELLS.MOD`. |

In **48 BASIC**, press **P** at the `K` cursor to insert `PRINT`. Press and
release **Ctrl+Shift** together to get the `E` cursor, then press **Ctrl+I**
to insert the `IN` keyword. Do not type `I` and `N` separately.

The board was tested with a PlayStation controller through a **Twin USB Joystick**
adapter. Other controllers may use different HID report layouts. If the
controller offers a choice, try **DirectInput** before XInput.

## Build from source

The ready-made release does not require Gowin EDA. To rebuild, install
**Gowin EDA 1.9.12**, Python with `pyz80`, and prepare the local ROM and
esxDOS inputs described in the [build notes](releases/m9-g23/README.md).
From the repository root, use a fresh output directory:

```powershell
python board/prepare_models.py out_review/m9-g23-rebuild --gs --trd-nmi --pack-install --fs-usb --no-tsfm --place 1
if ($LASTEXITCODE -ne 0) { throw 'Build preparation failed' }
Push-Location out_review/m9-g23-rebuild/board
try {
    & 'C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe' build.tcl
    if ($LASTEXITCODE -ne 0) { throw 'Gowin build failed' }
} finally {
    Pop-Location
}
```

The rebuilt `.fs` and reports are under `out_review/m9-g23-rebuild/board/impl/pnr/`.
Check timing and pin assignments before loading a new build.

- [`rtl/`](rtl/) — FPGA source code
- [`board/`](board/) and [`constraints/`](constraints/) — build and board files
- [`sim/`](sim/) — testbenches
- [Detailed user guide (Russian)](doc/HOWTO.md)
- [Hardware and pinout (Russian)](doc/HARDWARE.md)
