# Builds the MULTI+TSFM image with the ULAplus changes in an isolated tree and
# prints the resource/timing summary.  Does NOT touch SRAM or the real project.
$ErrorActionPreference = 'Continue'
$root = Join-Path $PSScriptRoot '..'
Push-Location $root
$dst = 'out_review/ulp'
if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
python board/prepare_models.py $dst *> out_review/ulp_prep.log
if ($LASTEXITCODE) { Write-Host "prepare failed"; exit 1 }
Select-String -Path "$dst/rtl/zx_top.v" -Pattern 'parameter\s+(MULTI|AUTO_NMI|TSFM_EN)' |
    ForEach-Object { $_.Line.Trim() }
Push-Location "$dst/board"
# cmd.exe redirection: gw_sh writes progress to stderr and PowerShell would
# otherwise turn that into an ErrorRecord.
cmd /c '"C:\Gowin\Gowin_V1.9.12_x64\IDE\bin\gw_sh.exe" build.tcl > ..\build.log 2>&1'
$rc = $LASTEXITCODE
Pop-Location
"build rc=$rc"
$err = Select-String -Path "$dst/build.log" -Pattern 'ERROR|CRITICAL'
if ($err) { $err | Select-Object -First 8 | ForEach-Object { $_.Line } }
"=== resources ==="
Select-String -Path "$dst/build.log" -Pattern 'Logic|Register|BSRAM|SSRAM|LUT|ALU|Timing|UserCode|setup|hold' |
    Select-Object -Last 25 | ForEach-Object { $_.Line }
"=== fs ==="
$fs = "$dst/board/impl/pnr/zx_primer20k.fs"
if (Test-Path $fs) {
    "sha256=" + (Get-FileHash $fs).Hash
    (Get-Content $fs -TotalCount 14 | Select-String 'UserCode').Line
}
Pop-Location
