# Builds a MULTI image with AUTO_NMI=1 so the board enters esxDOS by itself,
# captures COM22 telemetry (auto19 $9x signature; b4:b3 stay model/page in a
# MULTI build), then restores the verified v3 image.  SRAM only.
$ErrorActionPreference = 'Continue'
$root = Join-Path $PSScriptRoot '..'
Push-Location $root
$log = 'out_review/nmi_hw.log'
function Say($m) { $m | Tee-Object -FilePath $log -Append }

$dir = 'out_review/nmi'
Say "=== prepare $dir"
if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
python board/prepare_models.py $dir *> out_review/prep_nmi.log
if ($LASTEXITCODE) { Say "prepare failed"; exit 1 }

$top = "$dir/rtl/zx_top.v"
$t = Get-Content $top -Raw
$t2 = $t -replace "(parameter\s+AUTO_NMI\s*=\s*1'b)0", '${1}1'
if ($t2 -eq $t) { Say "AUTO_NMI patch failed"; exit 1 }
Set-Content -Path $top -Value $t2 -Encoding utf8
Select-String -Path $top -Pattern 'parameter\s+AUTO_NMI' | ForEach-Object { Say $_.Line }

Say "=== build"
Push-Location "$dir/board"
& 'C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe' build.tcl *> ../build.log
$rc = $LASTEXITCODE
Pop-Location
$err = Select-String -Path "$dir/build.log" -Pattern 'ERROR|CRITICAL'
if ($rc -or $err) { Say "build failed (rc=$rc)"; $err | Select-Object -First 5 | ForEach-Object { Say $_.Line }; exit 1 }
$fs = "$dir/board/impl/pnr/zx_primer20k.fs"
Say ("fs sha=" + (Get-FileHash $fs).Hash + ' ' + (Get-Content $fs -TotalCount 14 | Select-String 'UserCode').Line)

Say "=== SRAM program + capture"
powershell -ExecutionPolicy Bypass -File sim/flash_and_cap.ps1 -Fs $fs -CapSeconds 15 -Attempts 2 -Format 9 -Out sim/auto_cap_nmi.bin *>&1 |
    ForEach-Object { Say $_ }

Say "=== restore verified MULTI image"
powershell -ExecutionPolicy Bypass -File sim/flash_and_cap.ps1 -Fs board/zx_multi_gadgets_v3.fs -CapSeconds 8 -Attempts 2 -Format 8 -Out sim/auto_cap_restore2.bin *>&1 |
    ForEach-Object { Say $_ }
Say "done"
Pop-Location
