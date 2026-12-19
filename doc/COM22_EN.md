[Русский](COM22.md) · **English** · [README](../README.md) · [User guide](HOWTO_EN.md) · [Hardware](HARDWARE_EN.md) · [Release](../releases/m9-g23/README_EN.md)

# UART diagnostics

The Dock exposes a debug UART over USB. Open the serial port that Windows assigns to your board; `COM22` is the development machine's example, not a required port number. Configure **115200 baud, 8 data bits, no parity, 1 stop bit**.

The standard G2.3 release sends **binary telemetry**, not a text console. Capture raw bytes to a file; unreadable characters in a terminal are expected. Use [`sim/capstat.py`](../sim/capstat.py) to decode a capture. Check `python sim/capstat.py --help` for the supported options.

The stream can help confirm CPU activity and identify a reported DDR3 fault. It does **not** by itself prove that SD access, HDMI, or HID devices work. Use the [functional checks](../README.md#quick-tests) or the board tests in the [user guide](HOWTO_EN.md).

Close other serial applications before opening the port. If no data is captured, confirm the COM port, check that the board is powered and the SRAM image is running, and capture again. Diagnostic builds can change the meaning of telemetry fields; the [Russian protocol reference](COM22.md) describes the format variants.
