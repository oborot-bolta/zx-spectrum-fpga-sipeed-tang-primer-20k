# Builds SRAM test images whose reset model is 1 (Sinclair 128) and 2
# (Pentagon 128), captures COM22 telemetry for each, then restores the
# verified MULTI image.  Nothing is written to Flash (SRAM only).
$ErrorActionPreference = 'Continue'
$root = Join-Path $PSScriptRoot '..'
Push-Location $root
$log = 'out_review/model_hw.log'
function Say($m) { $m | Tee-Object -FilePath $log -Append }

foreach ($m in 1, 2) {
    $dir = "out_review/m$m"
    Say "=== model ${m}: prepare $dir"
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
    python board/prepare_models.py $dir *> out_review/prep_m$m.log
    if ($LASTEXITCODE) { Say "prepare failed for model $m"; exit 1 }
    $ms = "$dir/rtl/model_select.v"
    $t = Get-Content $ms -Raw
    $t = $t.Replace('            model<=0; pending<=0; count<=0; restart<=0;',
                    "            model<=2'd$m; pending<=0; count<=0; restart<=0;")
    Set-Content -Path $ms -Value $t -Encoding ascii
    if (-not (Select-String -Path $ms -Pattern "model<=2'd$m;")) { Say "patch failed for model $m"; exit 1 }

    Say "=== model ${m}: build"
    Push-Location "$dir/board"
    & 'C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe' build.tcl *> ../build.log
    $rc = $LASTEXITCODE
    Pop-Location
    $err = Select-String -Path "$dir/build.log" -Pattern 'ERROR|CRITICAL'
    if ($rc -or $err) { Say "build failed for model $m (rc=$rc)"; $err | Select-Object -First 5 | ForEach-Object { Say $_.Line }; exit 1 }
    $fs = "$dir/board/impl/pnr/zx_primer20k.fs"
    $h = (Get-FileHash $fs).Hash
    $uc = (Get-Content $fs -TotalCount 14 | Select-String 'UserCode').Line
    Say "model ${m} fs sha=$h $uc"

    Say "=== model ${m}: SRAM program + capture"
    powershell -ExecutionPolicy Bypass -File sim/flash_and_cap.ps1 -Fs $fs -CapSeconds 12 -Attempts 2 -Format 8 -Out "sim/auto_cap_model$m.bin" *>&1 |
        ForEach-Object { Say $_ }
    if ($LASTEXITCODE) { Say "capture failed for model $m" }
}

Say "=== restore verified MULTI image"
powershell -ExecutionPolicy Bypass -File sim/flash_and_cap.ps1 -Fs board/zx_multi_gadgets_v3.fs -CapSeconds 8 -Attempts 2 -Format 8 -Out sim/auto_cap_restore.bin *>&1 |
    ForEach-Object { Say $_ }
Say "done"
Pop-Location



