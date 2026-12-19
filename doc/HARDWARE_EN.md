[Русский](HARDWARE.md) · **English** · [README](../README.md) · [User guide](HOWTO_EN.md) · [UART](COM22_EN.md) · [Release](../releases/m9-g23/README_EN.md)

# Hardware — Sipeed Tang Primer 20K

The release targets the **Tang Primer 20K SOM and Dock**, with a Gowin **GW2A-LV18PG256** FPGA. Use the actual [physical constraints](../constraints/zx_primer20k.cst), [timing constraints](../constraints/zx_primer20k.sdc), and generated Gowin pin report when rebuilding; the table below is a quick reference.

| Interface | FPGA pins |
|---|---|
| 27 MHz oscillator | `clk_27`: H11 |
| Board reset | `rst_n`: T10, active low |
| HDMI TMDS | Clock G16/H15; data 0 H14/H16; data 1 J15/K16; data 2 K14/K15 |
| SD SPI | Clock N10; MOSI R14; MISO M8; CS N11; card detect D15 |
| Debug UART TX | M11, 115200 baud, 8N1 |
| USB3317 | PHY clock T15; RESETB F10; remaining pins in `zx_primer20k.cst` |

The HDMI output is **640×480 at 60 Hz**, with a 25.2 MHz pixel clock and a 126 MHz serializer clock. No DDR3 framebuffer is used. DDR3 provides ZX RAM, DivMMC RAM, mounted TRD image storage, and General Sound memory; the main ROM images are built into the FPGA bitstream.

The USB pins retain their `ulpi_*` names, but G2.3 drives the USB3317 in **6-pin serial mode**. The FPGA controls the PHY's active-low RESETB; it is not permanently tied high.

The published G2.3 bitstream was tested with **SRAM** programming. Do not select Flash programming when following the [quick-start procedure](HOWTO_EN.md#load-the-fpga-image).
