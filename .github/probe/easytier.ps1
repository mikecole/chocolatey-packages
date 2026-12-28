$p = Start-Process easytier-core '--hostname server --network-name home --network-secret test -i 10.77.1.1' -PassThru -RedirectStandardOutput c1.log -RedirectStandardError e1.log
Start-Sleep 10
Check 'VPN address set' { [bool](Get-NetIPAddress -IPAddress 10.77.1.1 -ErrorAction SilentlyContinue) }
$ip = (Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | Select-Object -First 1).IPv4Address.IPAddress
$q = Start-Process easytier-core "--no-tun --hostname laptop --network-name home --network-secret test -i 10.77.1.2 -l tcp://0.0.0.0:12010 -r 15999 -p tcp://${ip}:11010" -PassThru -RedirectStandardOutput c2.log -RedirectStandardError e2.log
Start-Sleep 14
Run 'peer' { easytier-cli peer }
Run 'peer of second' { easytier-cli -p 127.0.0.1:15999 peer }
Check 'second computer connected' { (easytier-cli peer | Out-String) -match '10\.77\.1\.2' }
Run 'ping' { ping -n 2 10.77.1.2 }
Write-Host 'LOG 1'; Get-Content c1.log, e1.log | Select-Object -Last 25 | ForEach-Object { "$_".Substring(0, [Math]::Min(200, "$_".Length)) } | Write-Host
Write-Host 'LOG 2'; Get-Content c2.log, e2.log | Select-Object -Last 40 | ForEach-Object { "$_".Substring(0, [Math]::Min(200, "$_".Length)) } | Write-Host
Run 'help' { easytier-core --help | Select-String -Pattern '^  -d|^  -p|^  -l|^  -r|--dhcp' }
