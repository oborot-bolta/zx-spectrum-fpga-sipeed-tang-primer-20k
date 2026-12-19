# ============================================================================
# build.tcl -- Gowin EDA command-line build for the Tang Primer 20K ZX core
#
#   cd board
#   gw_sh build.tcl            (Gowin 1.9.12: IDE/bin/gw_sh.exe)
#
# Output: board/impl/pnr/zx_primer20k.fs
#
# NOTE: $readmemh inside zx_rom.v resolves relative to the working directory,
#       so this directory must contain zx48.hex (it does).
# ============================================================================
# ---------------------------------------------------------------------------
# PINOUT GUARD: Gowin applies exactly ONE .cst per project (the last one listed
# wins, and pnr/cmd.do keeps a single " -cst " argument).  Listing a second
# physical constraint file therefore DROPS the board pinout: on 11.12.2026 that
# produced an image with clk_27 on M7 instead of H11 (no clock at all), TMDS on
# switchable I/O instead of G16/H15, dbg_txd on G15 and kbd_row_n[7] DRIVEN onto
# H11 -- the oscillator output.  All pins (board + DDR3) now live in
# constraints/zx_primer20k.cst.
# After any change to that file, check that the new
# impl/pnr/zx_primer20k.rpt.txt still assigns:
#   clk_27 = H11 (in), rst_n = T10 (in), tmds_clk_p = G16/H15, dbg_txd = M11,
#   sd_cs = N11, ddr_ck = J1/J3, ddr_dqs[0] = G2/G3.
# ---------------------------------------------------------------------------
open_project ./zx_primer20k.gprj
set_option -top_module zx_top
# rst_n is on T10, the configuration SSPI data pin -> free it as a normal IO.
# Programming is done over JTAG, so SSPI is not needed.
set_option -use_sspi_as_gpio 1
run all
