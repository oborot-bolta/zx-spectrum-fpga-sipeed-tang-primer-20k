# ============================================================================
# com22_tele.ps1 -- read stat_log frames from the BL702 UART (dock board)
#
#   powershell -ExecutionPolicy Bypass -File sim\com22_tele.ps1 [-Port COM22]
#                                                              [-Seconds 20] [-Raw out.bin]
#
# Frame (DBG_STAT=1 image, 115200 8N1, one frame ~10 ms, 14 bytes):
#
#   AA 55 st ahi alo 0D cnt b6 b5 b4 b3 b2 b1 b0
#
#   st   = {usb_alive, tmds_lock, div_map, rst_sync, first38[7:4]}
#   addr = {ahi, alo}  address of the LAST M1 fetch (the Z80 PC)
#   b6   = {ddr_fault, tag_v, bank[5:0]}   div_ram line-cache state
#   b5..b2 = DDR status, progress/mt_addr, DDR ready flags (doc/COM22.md)
#   b1 = {mapOff,012A,first38_v,mt_seen,0101,1FF8,mapram,calib}
#   b0 = {$8,nmi[3:0]}
# ============================================================================
param(
    [string]$Port    = "COM22",
    [int]   $Seconds = 20,
    [string]$Raw     = ""
)

$sp = New-Object System.IO.Ports.SerialPort($Port, 115200, [System.IO.Ports.Parity]::None, 8, [System.IO.Ports.StopBits]::One)
$sp.ReadTimeout = 2000
$sp.Encoding = [System.Text.Encoding]::GetEncoding(28591)
try { $sp.Open() } catch { Write-Host "cannot open ${Port}: $($_.Exception.Message)"; exit 1 }

Start-Sleep -Milliseconds 300
[void]$sp.ReadExisting()

$buf     = New-Object System.Collections.Generic.List[byte]
$rawList = New-Object System.Collections.Generic.List[byte]
$shown   = 0
$deadline = [DateTime]::Now.AddSeconds($Seconds)

while ([DateTime]::Now -lt $deadline) {
    $chunk = $sp.ReadExisting()
    foreach ($c in $chunk.ToCharArray()) { $b = [byte][char]$c; $buf.Add($b); $rawList.Add($b) }

    while ($buf.Count -ge 14) {
        $i = 0
        while ($i -lt $buf.Count - 1 -and -not ($buf[$i] -eq 0xAA -and $buf[$i + 1] -eq 0x55)) { $i++ }
        if ($i -gt 0) { $buf.RemoveRange(0, $i) }
        if ($buf.Count -lt 14) { break }

        $f = $buf.GetRange(0, 14).ToArray()
        if ($f[5] -ne 0x0D -or ($f[13] -band 0xF0) -ne 0x80) { $buf.RemoveAt(0); continue }
        $buf.RemoveRange(0, 14)

        $st   = $f[2]
        $addr = ([int]$f[3] -shl 8) -bor $f[4]
        $cnt  = $f[6]
        $t6=$f[7]; $rq=$f[8]; $ra=$f[9]; $wq=$f[10]; $wa=$f[11]; $f2=$f[12]; $nmi=$f[13]

        $usb  = if ($st -band 0x80) { "usb1" } else { "usb0" }
        $tmds = if ($st -band 0x40) { "lock" } else { "NOLK" }
        $div  = if ($st -band 0x20) { "DIV"  } else { "---" }
        $rst  = if ($st -band 0x10) { "rst"  } else { "RST" }

        $shown++
        Write-Host ("#{0,4} {1} {2} {3} {4} PC={5:X4} cnt={6,3} nmi={7,2} | ddr={8} tag_v={9} bank={10,2} | b5={11:X2} progress/mt={12:X2}{13:X2} b2={14:X2} | mapOff={15} 012A={16} f38v={17} mt={18} 0101={19} 1FF8={20} mapram={21} calib={22}" -f `
            $shown, $usb, $tmds, $div, $rst, $addr, $cnt, ($nmi -band 0x0F), `
            $(if ($t6 -band 0x80) { "FAULT" } else { "ok" }), $(if ($t6 -band 0x40) { 1 } else { 0 }), ($t6 -band 0x3F), `
            $rq, $ra, $wq, $wa, `
            (($f2 -band 0x80) -shr 7), (($f2 -band 0x40) -shr 6), (($f2 -band 0x20) -shr 5), `
            (($f2 -band 0x10) -shr 4), (($f2 -band 0x08) -shr 3), (($f2 -band 0x04) -shr 2), `
            (($f2 -band 0x02) -shr 1), ($f2 -band 0x01))
    }
    Start-Sleep -Milliseconds 50
}

$sp.Close()
if ($Raw -ne "") {
    [System.IO.File]::WriteAllBytes([System.IO.Path]::GetFullPath($Raw), $rawList.ToArray())
    Write-Host "saved $($rawList.Count) raw bytes to $Raw"
}
if ($shown -eq 0) { Write-Host "no 0x8x frames in $Seconds s: stale image or DBG_STAT=0"; exit 2 }
