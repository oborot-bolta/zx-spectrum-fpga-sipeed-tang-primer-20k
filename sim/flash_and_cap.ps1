# ============================================================================
# flash_and_cap.ps1 -- autonomous bring-up loop for the Tang Primer 20K board
#
#   powershell -ExecutionPolicy Bypass -File sim\flash_and_cap.ps1 -Fs <file.fs>
#                                               [-CapSeconds 6] [-Attempts 5]
#                                               [-Out sim\auto_cap.bin]
#
# One attempt:
#   1) program the SRAM  (operation 2)
#   2) read COM22 for CapSeconds
#   3) require at least 20 frames of the requested format: default $8x,
#      or -Format 9 for the AUTO_NMI diagnostic. This is not a bitstream ID.
#      The port is drained for 300 ms after
#      opening, so bytes buffered during programming cannot leak into the
#      capture.
#   4) otherwise wait 60 s and flash again (up to Attempts times)
#
# Exit codes: 0 = matching format captured, 2 = no valid frames.
# ============================================================================
param(
    [Parameter(Mandatory=$true)][string]$Fs,
    [string]$Port    = "COM22",
    [int]   $CapSeconds = 6,
    [int]   $Attempts = 5,
    [ValidateSet(8,9)][int]$Format = 8,
    [string]$Out     = "sim\auto_cap.bin"
)

$prog  = 'C:\Gowin\Gowin_V1.9.10.03_x64\Programmer\bin\programmer_cli.exe'
$cable = 'Gowin USB Cable(FT2CH)'
$fsAbs = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Fs)
if (-not (Test-Path -LiteralPath $fsAbs)) { Write-Host "no such bitstream: $fsAbs"; exit 3 }
$outAbs = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
$hash = (Get-FileHash -LiteralPath $fsAbs -Algorithm SHA256).Hash
Write-Host ("bitstream {0}  sha256={1}  size={2}" -f $fsAbs, $hash, (Get-Item -LiteralPath $fsAbs).Length)

function Get-Frames([byte[]]$b) {
    $n = 0; $i = 0
    while ($i -le $b.Length - 14) {
        if ($b[$i] -eq 0xAA -and $b[$i+1] -eq 0x55 -and $b[$i+5] -eq 0x0D -and ($b[$i+13] -shr 4) -eq $Format) { $n++; $i += 14 }
        else { $i++ }
    }
    return $n
}

function Read-Com([int]$sec) {
    $sp = New-Object System.IO.Ports.SerialPort($Port, 115200, [System.IO.Ports.Parity]::None, 8, [System.IO.Ports.StopBits]::One)
    $sp.ReadTimeout = 1000
    $sp.Encoding = [System.Text.Encoding]::GetEncoding(28591)
    try { $sp.Open() } catch { Write-Host "COM open failed: $($_.Exception.Message)"; return $null }
    # Drain whatever the driver buffered while the port was closed (programming).
    $drainEnd = (Get-Date).AddMilliseconds(300)
    while ((Get-Date) -lt $drainEnd) { [void]$sp.ReadExisting(); Start-Sleep -Milliseconds 20 }
    [void]$sp.ReadExisting()
    $raw = New-Object System.Collections.Generic.List[byte]
    $end = (Get-Date).AddSeconds($sec)
    while ((Get-Date) -lt $end) {
        $c = $sp.ReadExisting()
        foreach ($ch in $c.ToCharArray()) { $raw.Add([byte][char]$ch) }
        Start-Sleep -Milliseconds 30
    }
    $sp.Close()
    return $raw.ToArray()
}

for ($k = 1; $k -le $Attempts; $k++) {
    Write-Host ("--- attempt {0}/{1} at {2}" -f $k, $Attempts, (Get-Date -Format 'HH:mm:ss'))
    & $prog --device GW2A-18C --fsFile $fsAbs --cable $cable -r 2 2>&1 |
        Select-String -Pattern 'Operation|User Code|Finished|Error|Fail' | ForEach-Object { '    ' + $_.Line.Trim() }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "programmer failed: $LASTEXITCODE"
        if ($k -lt $Attempts) { Start-Sleep -Seconds 60 }
        continue
    }
    Start-Sleep -Milliseconds 800
    $b = Read-Com $CapSeconds
    if ($null -eq $b) { Start-Sleep -Seconds 60; continue }
    $nf = Get-Frames $b
    Write-Host ("    {0} bytes, {1} valid frames" -f $b.Length, $nf)
    if ($nf -ge 20) {
        [System.IO.File]::WriteAllBytes($outAbs, $b)
        Write-Host ("OK: matching telemetry format captured -> {0}" -f $outAbs)
        exit 0
    }
    if ($k -lt $Attempts) { Write-Host "    stale/no image, retrying in 60 s"; Start-Sleep -Seconds 60 }
}
Write-Host "FAILED: no valid frames after $Attempts attempts"
exit 2
