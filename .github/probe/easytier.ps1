Run 'version' { easytier-core --version }
$p = Background easytier-core @('--network-name','home','--network-secret','test','-i','10.77.1.1')
Start-Sleep 12
Get-NetAdapter | Format-Table Name, InterfaceDescription, Status | Out-String | Write-Host
Get-NetIPAddress -AddressFamily IPv4 | Format-Table IPAddress, InterfaceAlias | Out-String | Write-Host
Check 'VPN address set' { [bool](Get-NetIPAddress -IPAddress 10.77.1.1 -ErrorAction SilentlyContinue) }
Run 'peer' { easytier-cli peer }
$q = Background easytier-core @('--no-tun','--network-name','home','--network-secret','test','-i','10.77.1.2','--listeners','tcp://127.0.0.1:12010','--rpc-portal','127.0.0.1:15999','-p','tcp://127.0.0.1:11010')
Start-Sleep 10
Run 'peer with two' { easytier-cli peer }
Check 'second computer connected' { (easytier-cli peer | Out-String) -match '10\.77\.1\.2' }
Run 'ping' { ping -n 2 10.77.1.2 }
