function Redis([string[]] $lines, $port) {
  $c = New-Object Net.Sockets.TcpClient '127.0.0.1', $port; $c.ReceiveTimeout = 5000; $s = $c.GetStream()
  foreach ($l in $lines) { $w = $l -split " "; $m = "*$($w.Count)`r`n" + (-join ($w | ForEach-Object { "`$$($_.Length)`r`n$_`r`n" })); $b = [Text.Encoding]::ASCII.GetBytes($m); $s.Write($b, 0, $b.Length); Start-Sleep -Milliseconds 400; $r = New-Object byte[] 4096; $n = $s.Read($r, 0, 4096); "$l -> " + ([Text.Encoding]::ASCII.GetString($r, 0, $n) -replace "`r`n", ' ') }
  $c.Close()
}
Run 'help' { cmd /c 'GarnetServer --help >help.txt 2>&1 <nul'; Get-Content help.txt -TotalCount 40; Select-String -Path help.txt -Pattern '--(bind|port|auth|protected|checkpointdir|recover) ' }
$p = Background GarnetServer @('--bind','127.0.0.1','--port','7000')
Start-Sleep 8
Run 'commands' { Redis @('PING','SET greeting hello','GET greeting','LPUSH list a b c','LLEN list','DBSIZE') 7000 }
Check 'value back' { (Redis @('GET greeting') 7000) -match 'hello' }
Get-NetTCPConnection -State Listen -LocalPort 7000 | Format-Table LocalAddress | Out-String | Write-Host
Check 'no worker command' { -not (Test-Path "$env:ChocolateyInstall\bin\Garnet.worker.exe") }
