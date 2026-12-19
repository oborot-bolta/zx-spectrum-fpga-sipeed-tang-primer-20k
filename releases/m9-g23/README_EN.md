[Русский](README.md) · **English** · [README](../../README.md) · [User guide](../../doc/HOWTO_EN.md) · [Hardware](../../doc/HARDWARE_EN.md) · [UART](../../doc/COM22_EN.md)

# M9 G2.3 — Tang Primer 20K release

Hardware-tested on the **Sipeed Tang Primer 20K** with a Gowin **GW2A-LV18PG256**. The test covered a keyboard, mouse, and gamepad connected through one USB hub, including mouse reconnection. The image was loaded into **SRAM**, not Flash.

| Download | Use |
|---|---|
| [`zx_primer20k.fs`](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/download/m9-g2.3/zx_primer20k.fs) | FPGA bitstream for SRAM programming over USB-JTAG. |
| [`sd-card.zip`](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/download/m9-g2.3/sd-card.zip) | Extract its contents to the root of a FAT16/FAT32 card. Includes esxDOS 0.9.0, TAP/TRD tests, and General Sound files. |

```text
3c2f2b5f39ff96192e1869698672991d1c3370973df668383298f48651dd110c  zx_primer20k.fs
ac493a42088257332cf8159991d4ead18bdf4262322a56a2dad00574d267274e  sd-card.zip
```

Built with Gowin EDA 1.9.12 using `--gs --trd-nmi --pack-install --fs-usb --no-tsfm --place 1`. TurboSound 2×AY and General Sound are enabled; TSFM FM is disabled in this image.

See [installation and tests](../../doc/HOWTO_EN.md), [hardware and pinout](../../doc/HARDWARE_EN.md), [UART diagnostics](../../doc/COM22_EN.md), and the [GitHub release notes](https://github.com/oborot-bolta/zx-spectrum-fpga-sipeed-tang-primer-20k/releases/tag/m9-g2.3).
