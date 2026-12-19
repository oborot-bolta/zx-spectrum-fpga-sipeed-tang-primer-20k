// ============================================================================
// zx_primer20k.sdc -- timing constraints, Sipeed Tang Primer 20K / zx_top
//
// clkgen: 27 MHz -> rPLL 504 MHz VCO /4 = 126 MHz serial_clk
//                     -> CLKDIV /5    = 25.2 MHz video_clk
//         ce_7mn = 7.005 MHz ULA tick (17-bit phase accumulator)
//         clk7   = 3.5025 MHz Z80 clock (registered hc_next[0] in ula.v)
//                  -> not a clock root, so no create_clock: TV80 and the ULA
//                     are timed as logic off video_clk.
//
// The DDR3/VFB video frame buffer is NOT used: the ZX stream is generated
// directly in the 25.2 MHz display domain.  The DDR3 chip does carry the
// DivMMC RAM since M1 (div_ram.v), so memory_clk / ddr_clk are defined below.
//
// Template: ref/mistang/clocks.sdc (create_clock on input port + on the
// derived clock nets; the rPLL/CLKDIV hard macros propagate internally).
// ============================================================================

create_clock -name clk_27     -period 37.037  [get_ports {clk_27}]
create_clock -name serial_clk -period 7.937   [get_nets  {serial_clk}]
create_clock -name video_clk  -period 39.683  [get_nets  {video_clk}]

// ULPI PHY CLKOUT (USB3317, 60 MHz +-500 ppm) drives usb_host.  It is
// asynchronous to the 27 MHz oscillator, so everything crossing between the
// two domains is a handshake (cdc_mask, reset synchronisers, 2FF on dbg):
create_clock -name ulpi_clk   -period 16.667  [get_ports {ulpi_clk}]

// usb_hid_host is a 12 MHz core: CLKOUT / 5 through a CLKDIV hard macro.  The
// HID key mask reaches the 25.2 MHz video domain through cdc_mask, so that
// crossing is a handshake, not a timed path:
create_clock -name usb_clk12   -period 83.333  [get_nets  {usb_clk12}]

// DDR3 (M1): DivMMC RAM.  The rPLL in zx_top runs the memory side at
// 398.25 MHz; the MIG's user interface (app_*, used by div_ram.v) is
// clk_out = memory_clk/4 = 99.56 MHz, produced inside DDR3MI by a CLKDIV.
// Declaring it as a *generated* clock (and not as an independent one) makes the
// tool time the app_* interface properly and tells it how the two halves of
// the PHY relate.  The PHY's own ddr_clk <-> memory_clk crossings are inside
// the vendor's post-PnR netlist (ISERDES CALIB/HOLD pins, toggled only during
// init_calib_complete), so the two groups are kept asynchronous: analysing
// them as unrelated clocks reports -2.4 ns on fixed silicon and cannot be
// influenced by our RTL.
create_clock -name memory_clk  -period 2.511   [get_nets  {memory_clk}]
create_generated_clock -name ddr_clk -source [get_nets {memory_clk}] -divide_by 4 [get_nets {ddr_clk}]
set_false_path -from [get_clocks {memory_clk}] -to [get_clocks {ddr_clk}]
set_false_path -from [get_clocks {ddr_clk}] -to [get_clocks {memory_clk}]

// div_ram.v crosses video_clk <-> clk_out with a toggling mailbox: the request
// word is held stable for >=2 destination clocks before the toggle moves and
// is sampled only after the synchronised toggle, so nothing on that boundary
// is a timed path.
set_false_path -from [get_clocks {video_clk}] -to [get_clocks {ddr_clk}]
set_false_path -from [get_clocks {ddr_clk}]   -to [get_clocks {video_clk}]
set_false_path -from [get_clocks {clk_27}]    -to [get_clocks {ddr_clk}]
set_false_path -from [get_clocks {ddr_clk}]   -to [get_clocks {clk_27}]

set_false_path -from [get_clocks {usb_clk12}] -to [get_clocks {video_clk}]
set_false_path -from [get_clocks {video_clk}] -to [get_clocks {usb_clk12}]

// usb_beat (the ~0.35 s heartbeat from the usb_clk12 domain) is sampled by the
// 27 MHz stat_log watchdog through a 2FF.  Without this false path the tool
// reported a -3.0 ns hold on beat_div -> u_stat/ub_ff, which is a plain
// asynchronous crossing, not a violation:
set_false_path -from [get_clocks {usb_clk12}] -to [get_clocks {clk_27}]
set_false_path -from [get_clocks {clk_27}]    -to [get_clocks {usb_clk12}]

set_false_path -from [get_clocks {ulpi_clk}] -to [get_clocks {video_clk}]
set_false_path -from [get_clocks {video_clk}] -to [get_clocks {ulpi_clk}]
set_false_path -from [get_clocks {ulpi_clk}] -to [get_clocks {clk_27}]
set_false_path -from [get_clocks {clk_27}] -to [get_clocks {ulpi_clk}]

// FS_USB=1: f12_usb (ulpi_clk) crosses to the clk7 register f12_ff; the tool
// times clk7 as an auto-discovered clock and reports the first 2FF stage
// (f12_usb_s0/Q -> f12_ff_0_s0/D) against it.  That crossing is a slow,
// 2FF-synchronised level (same as usb_clk12 <-> video_clk above), so exclude
// just these pins; the f12_ff_0 -> f12_ff_1 stage stays timed:
set_false_path -from [get_pins {f12_usb_s0/Q}] -to [get_pins {f12_ff_0_s0/D}]
set_false_path -from [get_pins {f12_ff_0_s0/Q}] -to [get_pins {f12_usb_s0/D}]
