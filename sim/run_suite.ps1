# Runs every Icarus testbench and prints one PASS/FAIL line each.
# tb_esx_boot / tb_zx_top are excluded: they pull the behavioural DDR3 model and
# take tens of minutes, run them by hand when needed.
param([switch]$CatOnly, [switch]$DiskOnly)
if ($CatOnly -and $DiskOnly) { throw 'Choose one diagnostic' }
$ErrorActionPreference = 'Continue'
$root = Join-Path $PSScriptRoot '..'
Push-Location $root
New-Item -ItemType Directory -Force out_review/suite | Out-Null
# Structural check: every zx_models INSTANCE in rtl/zx_top.v must take
# `.trdos(trdos_eff)`.  The window must be selected by the LEVEL (`on |
# arming`); a register selector reads one fetch late on the entry
# (doc/TRDOS.md).
#
# Analysis only -- the file is not modified.  `//` to end of line and
# `/* ... */` comments are removed first, so a commented-out instance cannot
# satisfy the check and a comment holding `.trdos(...)` cannot break it either.
# Then EVERY `zx_models #(...) <name> (...);` is located and its port map must
# hold exactly one `.trdos(...)` whose argument is exactly `trdos_eff`
# (whitelist, not a blacklist: a renamed register select such as trdos_sel or
# trdos_on_r fails).
#
# What this check does NOT cover, by construction: it is textual, so it cannot
# see where `trdos_eff` comes from -- a wire assigned from a register copy (or
# any other signal) passes -- and it says nothing about the divmmc `.trdos`
# port or about the NMI gate in the top. See tb_trdos_mux for first-fetch
# selection and tb_nmi_trdos for NMI delivery (without the esxDOS overlay).
# Fail fast -- a reverted selector makes
# every TR-DOS result below meaningless.
$topTxt = Get-Content 'rtl/zx_top.v' -Raw
$code = [regex]::Replace($topTxt, '(?s)/\*.*?\*/|//[^\r\n]*', ' ')
$insts = [regex]::Matches($code,
    '\bzx_models\b\s*(?:#\s*\([^;]*?\)\s*)?\w+\s*\((?<ports>[^;]*?)\)\s*;')
$bad = @()
$n = 0
foreach ($m in $insts) {
    $n++
    $sel = [regex]::Matches($m.Groups['ports'].Value,
        '\.trdos\s*\(\s*([^)]*?)\s*\)')
    if ($sel.Count -ne 1) {
        $bad += "instance $n has $($sel.Count) .trdos(...) ports"
    } else {
        $arg = $sel[0].Groups[1].Value.Trim()
        if ($arg -cne 'trdos_eff') { $bad += "instance $n selects .trdos($arg)" }
    }
}
if ($n -eq 0) { $bad += 'no zx_models instantiation found' }
if ($bad.Count -eq 0) {
    'structural: PASS  all zx_models instances connect .trdos(trdos_eff)'
} else {
    "structural: FAIL  $($bad -join '; ') (each zx_models instance needs exactly one .trdos(trdos_eff))"
    Pop-Location
    exit 1
}
# Stereo General Sound wiring.  tb_audio_gs exercises rtl/audio_mix.v itself,
# so it cannot see a swapped or missing connection in the top: every mixer
# instance in rtl/zx_top.v must take `.gs_l(gs_l)` and `.gs_r(gs_r)`, and the
# gs_cpu instance must publish `.left(gs_left)` and `.right(gs_right)`.  Both
# ends matter: swapping gs_l/gs_r at either place puts the GS channels on the
# wrong sides without changing any unit-test result.
$mixBad = @()
$mixn = 0
foreach ($name in @('audio_mix', 'tsfm_mix')) {
    $mi = [regex]::Matches($code,
        "\b$name\b\s*(?:#\s*\([^;]*?\)\s*)?\w+\s*\((?<ports>[^;]*?)\)\s*;")
    foreach ($m in $mi) {
        $mixn++
        foreach ($p in @(@('gs_l', 'gs_l'), @('gs_r', 'gs_r'))) {
            $hit = [regex]::Matches($m.Groups['ports'].Value,
                "\.$($p[0])\s*\(\s*([^)]*?)\s*\)")
            if ($hit.Count -ne 1) {
                $mixBad += "$name has $($hit.Count) .$($p[0])(...) ports"
            } else {
                $arg = $hit[0].Groups[1].Value.Trim()
                if ($arg -cne $p[1]) { $mixBad += "$name connects .$($p[0])($arg)" }
            }
        }
    }
}
if ($mixn -eq 0) { $mixBad += 'no audio_mix/tsfm_mix instantiation found' }
$gsc = [regex]::Matches($code, '\bgs_cpu\b\s*\w+\s*\((?<ports>[^;]*?)\)\s*;')
if ($gsc.Count -eq 0) {
    $mixBad += 'no gs_cpu instantiation found'
} else {
    foreach ($m in $gsc) {
        foreach ($p in @(@('left', 'gs_left'), @('right', 'gs_right'))) {
            $hit = [regex]::Matches($m.Groups['ports'].Value,
                "\.$($p[0])\s*\(\s*([^)]*?)\s*\)")
            if ($hit.Count -ne 1) {
                $mixBad += "gs_cpu has $($hit.Count) .$($p[0])(...) ports"
            } else {
                $arg = $hit[0].Groups[1].Value.Trim()
                if ($arg -cne $p[1]) { $mixBad += "gs_cpu publishes .$($p[0])($arg)" }
            }
        }
    }
}
# The port check above cannot see which source each side is built from:
# swapping `gs_left`/`gs_right` inside the `gs_l`/`gs_r` declarations keeps both
# port maps intact and passes.  Pin the assignment direction too.
foreach ($side in @(@('gs_l', 'gs_left', 'gs_right'),
                    @('gs_r', 'gs_right', 'gs_left'))) {
    $m = [regex]::Match($code, "\b$($side[0])\s*=\s*(?<expr>[^;]+);")
    if (-not $m.Success) {
        $mixBad += "no $($side[0]) assignment found"
    } else {
        $e = $m.Groups['expr'].Value
        if ($e -notmatch "\b$($side[1])\b") {
            $mixBad += "$($side[0]) is not built from $($side[1])"
        }
        if ($e -match "\b$($side[2])\b") {
            $mixBad += "$($side[0]) is built from $($side[2])"
        }
    }
}
if ($mixBad.Count -eq 0) {
    'structural: PASS  GS stereo pairs connect gs_cpu(left,right) -> gs_l/gs_r'
} else {
    "structural: FAIL  $($mixBad -join '; ')"
    Pop-Location
    exit 1
}
$jt = @(Get-ChildItem rtl/jt03/*.v | ForEach-Object { "rtl/jt03/$($_.Name)" }) +
      @(Get-ChildItem rtl/jt03/jt49/*.v | ForEach-Object { "rtl/jt03/jt49/$($_.Name)" })
# tb_models reads the ROM hex files from the cwd and needs the generated
# Pentagon, 48K and TR-DOS images, so it runs from a prepared build tree
# (out_review is ignored).  Rebuild it when it is missing or older than ANY
# input: the patches and the reference hex both come from those files, so a
# stale tree would silently let tb_models pass on an old patch or an old
# zx48.hex / trdos.hex.
# CAT can run for minutes with its working directory inside prep. A normal
# suite refresh must never remove the tree under that running simulator.
$prep = if ($CatOnly) { 'out_review/suite/prep' } elseif ($DiskOnly) { 'out_review/suite/prep-disk' } else { 'out_review/suite/prep-regression' }
# ref/tang20k-speccy/.../trdos.rom is not read by the generator's main path, it
# is the CROSS-CHECK read_trdos() compares against: editing only that copy must
# also rebuild prep, otherwise the mismatch would go unnoticed.
$inputs = @('board/prepare_models.py', 'board/prepare_tsfm.py',
            'board/zx48.hex', 'board/esxdos090.hex',
            'ref/tang20k-speccy/rom/src/trdos.rom',
            'rtl/zx_models.v', 'rtl/zx_top.v', 'rtl/model_select.v') +
          @(Get-ChildItem 'ref/tang9k-speccy/rom/src/*.rom' | ForEach-Object { $_.FullName })
$expected = @("$prep/board/pentagon_rom_patch.v", "$prep/board/zx48_rom_patch.v",
              "$prep/board/s128_1.hex", "$prep/board/trdos.hex")
$outputs = @($expected | ForEach-Object {
    if (Test-Path $_) { (Get-Item $_).LastWriteTimeUtc }
})
# copy2 preserves the input timestamp. Only generated files date the cache.
$stale = ($outputs.Count -ne $expected.Count) -or
         (-not (Test-Path -LiteralPath "$prep/board/zx48.hex" -PathType Leaf))
if (-not $stale) {
    $oldest = ($outputs | Sort-Object | Select-Object -First 1)
    $stale = [bool](Get-Item $inputs -ErrorAction SilentlyContinue |
                    Where-Object { $_.LastWriteTimeUtc -gt $oldest })
}
if ($stale) {
    if (Test-Path $prep) { Remove-Item -Recurse -Force $prep }
    # A failed generator (corrupted/pinned-out zx48.hex, wrong ROM SHA) must not
    # surface as an unexplained tb_models COMPILE FAIL.
    $prepLog = & python board/prepare_models.py $prep 2>&1
    if ($LASTEXITCODE -ne 0) {
        "PREP FAILED (rc=$LASTEXITCODE): board/prepare_models.py did not build $prep"
        $prepLog | Select-Object -Last 20 | ForEach-Object { "  $_" }
        Pop-Location
        exit 1
    }
}
# Whole-design source list, used by the tb_nmi_trdos full-top bench (C1/C2).
# Same set as the README "Симуляция" command plus the generated ROM patches,
# which tb_models needs too.
$top_src = @('sim/blackbox.v', 'rtl/zx_top.v', 'rtl/clkgen.v', 'rtl/zx_rom.v',
             'rtl/zx_mem.v', 'rtl/zx_models.v', 'rtl/model_select.v', 'rtl/ula.v',
             'rtl/render.v', 'rtl/ula_plus.v', 'rtl/ulp_ports.v', 'rtl/saa1099.v',
             'rtl/divmmc.v', 'rtl/trdos_ovl.v', 'rtl/div_ram.v', 'rtl/ddr3_mem.v',
             'rtl/vg93.v', 'rtl/trd_reader.v', 'rtl/sd_host.v', 'rtl/trd_boot.v', 'rtl/trd_mount.v',
             'rtl/dbg/stat_log.v', 'rtl/dbg/trace_buf.v', 'rtl/keyboard.v', 'rtl/ay38910.v',
             'rtl/turbosound.v', 'rtl/audio_mix.v', 'rtl/i2s_pt8211.v',
             'rtl/tsfm.v', 'rtl/tsfm_mix.v', 'rtl/hdmi_packets.v',
             'rtl/hdmi_tmds_enc.v', 'rtl/hdmi_tx.v',
             'rtl/usb/usb3317_ser.v', 'rtl/usb/hid_bridge.v', 'rtl/usb/hid_kbd.v',
             'rtl/usb/usb_sie.v', 'rtl/usb/ser_fs_link.v', 'rtl/usb/usb_host_ser.v', 'rtl/usb/usb_host_hub.v',
             'rtl/usb/usb_hid_host/usb_hid_host.v',
             'rtl/usb/usb_hid_host/usb_hid_host_rom.v', 'rtl/usb/cdc_mask.v',
             'rtl/usb/uart_tx.v', 'rtl/usb/ser_log.v', 'rtl/usb/kbd_probe.v',
             'rtl/cpu/tv80n_sync.v') +
            @(Get-ChildItem rtl/cpu/tv80/*.v | ForEach-Object { "rtl/cpu/tv80/$($_.Name)" }) +
            @("$prep/board/pentagon_rom_patch.v", "$prep/board/zx48_rom_patch.v") + $jt
$tests = @(
    @{ n='tb_hid_rom'; src=@('sim/tb_hid_rom.v','rtl/usb/usb_hid_host/usb_hid_host_rom.v'); cwd='board' },
    @{ n='tb_cdc_mask';   src=@('sim/tb_cdc_mask.v','rtl/usb/cdc_mask.v'); cwd='' },
    # M9 serial-mode FS/LS link: bit-level link + SIE, LS/PRE.  The long hub
    # integration bench (sim/tb_usb_host_hub.v, ~15 min) is run by hand.
    @{ n='tb_ser_fs_link'; src=@('sim/tb_ser_fs_link.v','sim/ser_fs_phy_model.v','rtl/usb/ser_fs_link.v'); cwd='' },
    @{ n='tb_ser_fs_ls'; src=@('sim/tb_ser_fs_ls.v','sim/ser_fs_phy_model.v','sim/ser_fs_dev_model.v','rtl/usb/ser_fs_link.v','rtl/usb/usb_sie.v'); cwd='' },
    @{ n='tb_usb_host_ser'; src=@('sim/tb_usb_host_ser.v','sim/ser_fs_dev_model.v','rtl/usb/usb_host_ser.v','rtl/usb/ser_fs_link.v','rtl/usb/usb_sie.v'); cwd='' },
    @{ n='tb_usb3317_ser'; src=@('sim/tb_usb3317_ser.v','rtl/usb/usb3317_ser.v'); cwd='' },
    @{ n='tb_divmmc';     src=@('sim/tb_divmmc.v','rtl/divmmc.v');        cwd='' },
    @{ n='tb_divmmc_sd';  src=@('sim/tb_divmmc_sd.v','rtl/divmmc.v');     cwd='' },
    @{ n='tb_vg93';       src=@('sim/tb_vg93.v','rtl/vg93.v');           cwd='' },
    @{ n='tb_sd_host';    src=@('sim/tb_sd_host.v','rtl/sd_host.v');     cwd='' },
    @{ n='tb_sd_park';    src=@('sim/tb_sd_park.v','rtl/sd_host.v','rtl/trd_boot.v'); cwd='' },
    @{ n='tb_trd_boot';   src=@('sim/tb_trd_boot.v','rtl/trd_boot.v');   cwd='' },
    @{ n='tb_trd_mount'; src=@('sim/tb_trd_mount.v','rtl/trd_mount.v'); cwd='' },
    @{ n='tb_trd_reader'; src=@('sim/tb_trd_reader.v','rtl/vg93.v','rtl/trd_reader.v'); cwd='' },
    @{ n='tb_ddr_trd';    src=@('sim/tb_ddr_trd.v','sim/ddr3_mem_model.v'); cwd='' },
    @{ n='tb_div_service'; src=@('sim/tb_div_service.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    @{ n='tb_gs_service'; src=@('sim/tb_gs_service.v','rtl/gs_service.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    # The preload client and the bridge it talks to, on the real DDR model:
    # stream 32 KiB into GS banks 416..419 and read them back.
    @{ n='tb_gs_load'; src=@('sim/tb_gs_load.v','rtl/gs_load.v','rtl/gs_service.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    @{ n='tb_trd_path'; src=@('sim/tb_trd_path.v','rtl/vg93.v','rtl/trd_reader.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    @{ n='tb_trdos_ovl';  src=@('sim/tb_trdos_ovl.v','rtl/trdos_ovl.v');  cwd='' },
    # tb_trdos_mux is an integration test on the real rtl/zx_models.v: it needs
    # both ROM images (zx48.hex + trdos.hex) in the cwd and the generated
    # patches, exactly like tb_models.
    @{ n='tb_trdos_mux';  src=@('sim/tb_trdos_mux.v','rtl/trdos_ovl.v','rtl/zx_models.v','rtl/zx_rom.v',"$prep/board/pentagon_rom_patch.v","$prep/board/zx48_rom_patch.v"); cwd="$prep/board" },
    @{ n='tb_div_ram';    src=@('sim/tb_div_ram.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    # Arbitration stress on the one DDR3 port: CPU read/write traffic on the
    # overlay window runs concurrently with service (256..415) and trace
    # (192..255) line writes.  Checks the data round-trip per DivMMC bank, the
    # owner-separated svc_done/tr_done pulses, the DDR3 write masks, no
    # starvation of the two line clients and the /WAIT bound.
    @{ n='tb_ddr_stress'; src=@('sim/tb_ddr_stress.v','rtl/div_ram.v','sim/ddr3_mem_model.v'); cwd='' },
    # tb_models reads the ROM hex files from the cwd and needs the generated
    # Pentagon patch, so it runs from the prepared build tree.
    @{ n='tb_models';     src=@('sim/tb_models.v','rtl/zx_models.v','rtl/model_select.v','rtl/zx_rom.v',"$prep/board/pentagon_rom_patch.v","$prep/board/zx48_rom_patch.v"); cwd="$prep/board" },
    @{ n='tb_ula_models'; src=@('sim/tb_ula_models.v','rtl/ula.v');       cwd='' },
    @{ n='tb_ula_plus';   src=@('sim/tb_ula_plus.v','rtl/ula_plus.v');    cwd='' },
    @{ n='tb_ulp_ports';  src=@('sim/tb_ulp_ports.v','rtl/ulp_ports.v');  cwd='' },
    @{ n='tb_render_ulp'; src=@('sim/tb_render_ulp.v','rtl/render.v','rtl/ula_plus.v','rtl/ulp_ports.v'); cwd='' },
    @{ n='tb_audio';      src=@('sim/tb_audio.v','rtl/audio_mix.v');      cwd='' },
    @{ n='tb_audio_dc';   src=@('sim/tb_audio_dc.v','rtl/audio_mix.v');   cwd='' },
    @{ n='tb_audio_gs';   src=@('sim/tb_audio_gs.v','rtl/audio_mix.v');   cwd='' },
    @{ n='tb_saa1099';    src=@('sim/tb_saa1099.v','rtl/saa1099.v');     cwd='' },
    @{ n='tb_audio_math'; src=@('sim/tb_audio_math.v','rtl/saa1099.v','rtl/tsfm_mix.v'); cwd=''; defs='-stb_audio_math' },
    @{ n='tb_aytest';     src=@('sim/tb_aytest.v','rtl/ay38910.v','rtl/ay_test.v','rtl/audio_mix.v'); cwd='' },
    @{ n='tb_tsfm_mix';   src=@('sim/tb_tsfm_mix.v','rtl/tsfm_mix.v');    cwd='' },
    @{ n='tb_tv80_spi';   src=@('sim/tb_tv80_divmmc_spi.v','rtl/divmmc.v','rtl/cpu/tv80n_sync.v') + @(Get-ChildItem rtl/cpu/tv80/*.v | ForEach-Object { "rtl/cpu/tv80/$($_.Name)" }); cwd='' },
    # I/O /WAIT coverage on the real adapter: a peripheral that reacts to
    # /IORQ|/RD one clk7 after the strobe is still honoured, two clocks late is
    # not, the /IORQ|/WR strobe cannot stretch the cycle at all, and an
    # address-driven /WAIT works for both.  Measured, not assumed.
    @{ n='tb_iowait';     src=@('sim/tb_iowait.v','rtl/cpu/tv80n_sync.v') + @(Get-ChildItem rtl/cpu/tv80/*.v | ForEach-Object { "rtl/cpu/tv80/$($_.Name)" }); cwd='' },
    # M3 trace ring: filter, full mode, context byte, wrap, loss accounting,
    # dump framing and the ddr_fault abort.  Unit test, no div_ram.
    @{ n='tb_trace';      src=@('sim/tb_trace.v','rtl/dbg/trace_buf.v','rtl/usb/uart_tx.v'); cwd='' },
    @{ n='tb_tsfm_bus';   src=(@('sim/tb_tsfm_bus.v','rtl/tsfm.v') + $jt); cwd=''; defs='-DSIMULATION' },
    # Full-top bench: F12/C7 during TR-DOS is DELIVERED to the CPU and answered
    # by the TR-DOS ROM's own NMI handler ($0066 = C3 56 2A), plus the
    # TRDOS && MULTI gate (C1).  Compiles the whole design, but the DDR side is
    # the behavioural model (ddr3_mem_model.v): the bench needs real RAM content
    # (stack, the handler's NOP slide, the cold wipe), which the MIG wrapper
    # stub does not provide.  `-DFASTROM` is not used -- the real zx48.hex.
    @{ n='tb_nmi_trdos';  src=((@('sim/tb_nmi_trdos.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs='-DSIMULATION' }
    @{ n='tb_f12_io'; src=((@('sim/tb_f12_io.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs='-DSIMULATION' }
    @{ n='tb_gs_f12'; src=((@('sim/tb_f12_io.v','rtl/gs_service.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DGS_SERVICE_SIM','-stb_f12_io') }
    @{ n='tb_f12_fault'; src=((@('sim/tb_f12_io.v','rtl/gs_service.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DGS_SERVICE_SIM','-DF12_FAULT_SIM','-stb_f12_io') }
    @{ n='tb_f12_nogs_fault'; src=((@('sim/tb_f12_io.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DF12_FAULT_SIM','-stb_f12_io') }
    # End-to-end loader/GS-CPU arbitration on the hardware branch: streams the
    # whole 32 KiB through the loader, commits, then resets the running GS CPU
    # ($51) in the middle of a read miss and sends one byte.  ~55 s of vvp.
    @{ n='tb_gs_hw_owner'; src=((@('sim/tb_gs_hw_owner.v','rtl/gs_service.v','rtl/gs_cpu.v','rtl/gs_load.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DGS_HW_SIM') }
    # Port decode on the CPU side of the bus: the loader ports ($B7/$BF), the
    # `!trdos_eff` gate and the $BB/$B3 host ports, read back through the real
    # `cpu_din` mux.  ~1 min of vvp.
    @{ n='tb_gs_ports_top'; src=((@('sim/tb_gs_ports_top.v','rtl/gs_service.v','rtl/gs_cpu.v','rtl/gs_load.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DGS_HW_SIM') }
    @{ n='tb_trd_absent'; src=((@('sim/tb_trd_system.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs='-DSIMULATION' }
    @{ n='tb_trdos_boot'; src=((@('sim/tb_trdos_boot.v') + $top_src |
                                Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                               @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs='-DSIMULATION' }
)
if ($DiskOnly) {
    $tests = @(@{ n='tb_trd_system'; src=((@('sim/tb_trd_system.v') + $top_src |
                         Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                         @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DCARD_PRESENT') })
}
if ($CatOnly) {
    # Slow keyboard/ROM diagnostic. Share the normal ROM preparation and RTL list.
    $tests = @(@{ n='tb_trdos_cat'; src=((@('sim/tb_trdos_cat.v') + $top_src |
                         Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) +
                         @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs='-DSIMULATION' })
}
$prim = if ($env:GOWIN_GW2A_PRIM) { $env:GOWIN_GW2A_PRIM } else { 'C:\Gowin\Gowin_V1.9.12_x64\IDE\simlib\gw2a\prim_sim.v' }
$failed = $false
if (-not ($DiskOnly -or $CatOnly)) {
    & python sim/gs_rom.py "$prep/board/gs_rom.hex"
    if ($LASTEXITCODE) { $failed=$true; 'GS BIOS: PREP FAIL' }
    else {
        $gsCpu = @('rtl/gs_cpu.v') + @(Get-ChildItem rtl/cpu/tv80/*.v | ForEach-Object { "rtl/cpu/tv80/$($_.Name)" })
        $tests += @{ n='tb_gs_cpu'; src=@('sim/tb_gs_cpu.v','rtl/gs_service.v') + $gsCpu; cwd="$prep/board"; defs='-stb_gs_cpu' }
        $tests += @{ n='tb_gs_ports'; src=@('sim/tb_gs_ports.v') + $gsCpu; cwd=''; defs='-stb_gs_ports' }
        $tests += @{ n='tb_gs_bios_f12'; src=((@('sim/tb_f12_io.v','rtl/gs_service.v','rtl/gs_cpu.v') + $top_src |
            Where-Object { $_ -ne 'rtl/ddr3_mem.v' }) + @('sim/ddr3_mem_model.v')); cwd="$prep/board"; defs=@('-DSIMULATION','-DGS_SERVICE_SIM','-DGS_CPU_SIM','-stb_f12_io') }
    }
    if (Test-Path -LiteralPath $prim -PathType Leaf) {
        # Regenerate from the current installer, ASM and ROMs on every run.
        $packPrep = 'out_review/suite/prep-pack'
        if (Test-Path $packPrep) { Remove-Item -Recurse -Force $packPrep -ErrorAction Stop }
        & python board/prepare_models.py $packPrep --trd-nmi --pack-install *> out_review/suite/prep-pack.log
        if ($LASTEXITCODE) { $failed = $true; 'tb_packed_rom: PREP FAIL (see out_review/suite/prep-pack.log)' }
        else { $tests += @{ n='tb_packed_rom'; src=@('sim/tb_packed_rom.v',"$packPrep/board/packed_rom.v",$prim); cwd="$packPrep/board"; defs='-stb_packed_rom' } }
    } elseif ($env:GOWIN_GW2A_PRIM) { Pop-Location; throw 'Invalid GOWIN_GW2A_PRIM' }
    else { 'tb_packed_rom: SKIP (set GOWIN_GW2A_PRIM to GW2A prim_sim.v)' }
}
foreach ($t in $tests) {
    $vvp = Join-Path $root "out_review/suite/$($t.n).vvp"
    $out = "out_review/suite/$($t.n).log"
    & iverilog -g2005 -o $vvp $t.defs @($t.src) *> $out
    if ($LASTEXITCODE) { $failed = $true; "$($t.n): COMPILE FAIL"; continue }
    if ($t.cwd) { Push-Location (Join-Path $root $t.cwd) }
    $run = & vvp $vvp *>&1
    if ($t.cwd) { Pop-Location }
    $run | Out-File -Encoding utf8 $out -Append
    $line = ($run | Select-String 'PASS|FAIL' | Select-Object -Last 1).Line
    if ($LASTEXITCODE -eq 0 -and $line -match 'PASS') { "$($t.n): PASS  ($line)" }
    else { $failed = $true; "$($t.n): FAIL rc=$LASTEXITCODE  ($line)" }
}
if (-not ($DiskOnly -or $CatOnly)) {
    # ZX side of the same protocol: the real assembled dot command
    # (board/gs_load.asm) against a model of $B7/$BF and of the esxDOS calls
    # it makes.  tb_gs_load cannot see this file and sim/gs_load_cmd.py cannot
    # see the Verilog, so both are needed.  pyz80 lives in out_review/ztools.
    $env:PYTHONPATH = (Join-Path $root 'out_review/ztools') + ';' + $env:PYTHONPATH
    $cmdLog = & python sim/gs_load_cmd.py 2>&1
    $cmdLine = ($cmdLog | Select-String 'PASS|FAIL' | Select-Object -Last 1).Line
    if ($LASTEXITCODE -eq 0 -and $cmdLine -match 'PASS') { "gs_load_cmd: PASS  ($cmdLine)" }
    else { $failed = $true; "gs_load_cmd: FAIL  ($cmdLine)"; $cmdLog | Select-Object -Last 5 | ForEach-Object { "  $_" } }
}
Pop-Location
if ($failed) { exit 1 }
