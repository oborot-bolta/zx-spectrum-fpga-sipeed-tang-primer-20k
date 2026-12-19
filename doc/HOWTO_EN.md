[Русский](HOWTO.md) · **English** · [README](../README.md) · [Hardware](HARDWARE_EN.md) · [UART](COM22_EN.md) · [Release](../releases/m9-g23/README_EN.md)

# User guide — Tang Primer 20K

## Load the FPGA image

1. Download the [G2.3 release](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/tag/m9-g2.3). Verify the `.fs` file against the SHA-256 shown in the release notes (`Get-FileHash .\zx_primer20k.fs -Algorithm SHA256` in PowerShell).
2. Connect HDMI, a USB keyboard, and USB-JTAG. Select the matching Gowin device and **SRAM programming** in Gowin Programmer. Load `zx_primer20k.fs`. Do not select a Flash operation for this procedure. The SRAM image is lost on power-off.
3. Wait for BASIC. **F1** selects Sinclair 128K, **F2** Pentagon 1024, and **F3** 48K. Switching models restarts the emulated machine. In 128K/Pentagon, select **48 BASIC** from the machine menu for the tests below.

## Set up the SD card

Back up the card first. Extract the **contents** of `sd-card.zip` into the root of a FAT16/FAT32 card. Check that `SYS/NMI.SYS`, `SYS/ESXDOS.SYS`, `BIN/`, and `GS105B.ROM` are in their expected locations. Use matching esxDOS 0.9.0 system files. Insert or remove the card only with board power off; reload the SRAM image after powering back on.

| Test | Procedure |
|---|---|
| esxDOS | Press **F12** from BASIC and check the directory. |
| TAP | From the SD root, run `.tapein SDCHECK.TAP`, then `LOAD ""` in BASIC. Expect `SD TAP OK`. |
| TR-DOS | From 48 BASIC, press **F12** and choose `DISK.TRD`. If the browser mounts it but returns to BASIC, enter `RANDOMIZE USR 15616`. In TR-DOS run `CAT` and `RUN "TEST"`. Expect `TR-DOS READ OK`. Disk writes and formatting are not supported. |
| General Sound | From the SD root, run `.gsload` and wait for `GS BIOS 1.05b loaded`, then run `.gsc BELLS.MOD`. Reload the BIOS after power-off. |

Do not use F12 as a pause while TR-DOS is active. Its own NMI handler may not return to the interrupted program.

## Test keyboard, mouse, and joystick through one hub

Connect the three devices to separate ports on one USB hub. Enter `123` in BASIC to check the keyboard. In 48 BASIC, press **P** at the `K` cursor to insert `PRINT`; press and release **Ctrl+Shift** together to get the `E` cursor, then press **Ctrl+I** to insert `IN` as one keyword.

| Check | Expected result |
|---|---|
| `PRINT IN 31` | Idle `0`, right `1`, left `2`, down `4`, up `8`, fire `16`. Select **Kempston** in games. |
| `PRINT IN 64479` / `PRINT IN 65503` | X/Y values change after moving the mouse. Both wrap at 256. |
| `PRINT IN 64223` | Idle `255`, right button `254`, left `253`, middle `251`. |
| Disconnect and reconnect only the mouse | Keyboard and joystick continue working; the mouse resumes after reconnection. |

A PlayStation controller through a **Twin USB Joystick** adapter was tested. If your controller can switch modes, try **DirectInput** first. Support is limited to one device per HID type and does not cover arbitrary gamepad report layouts.

For rebuilding the project, see [Build from source](../README.md#build-from-source).
