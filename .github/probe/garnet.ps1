function Redis([string[]] $lines, $port) {
  $c = New-Object Net.Sockets.TcpClient '127.0.0.1', $port; $s = $c.GetStream()
  foreach ($l in $lines) { $b = [Text.Encoding]::ASCII.GetBytes("$l`r`n"); $s.Write($b, 0, $b.Length); Start-Sleep -Milliseconds 400; $r = New-Object byte[] 4096; $n = $s.Read($r, 0, 4096); "$l -> " + ([Text.Encoding]::ASCII.GetString($r, 0, $n) -replace "`r`n", ' ') }
  $c.Close()
}
Run 'version' { GarnetServer --version }
Run 'help' { GarnetServer --help | Select-Object -First 30 }
$p = Background GarnetServer @('--bind','127.0.0.1','--port','7000')
Start-Sleep 8
Run 'commands' { Redis @('PING','SET greeting hello','GET greeting','LPUSH list a b c','LLEN list','DBSIZE') 7000 }
Check 'value back' { (Redis @('GET greeting') 7000) -match 'hello' }
Get-NetTCPConnection -State Listen -LocalPort 7000 | Format-Table LocalAddress | Out-String | Write-Host
Check 'no worker command' { -not (Test-Path "$env:ChocolateyInstall\bin\Garnet.worker.exe") }
