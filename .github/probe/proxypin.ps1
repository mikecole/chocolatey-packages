$p = Start-Process (Get-ChildItem "$env:ChocolateyInstall\lib\proxypin" -Recurse -Filter ProxyPin.exe).FullName -PassThru
Start-Sleep 15
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' | Select-Object ProxyEnable, ProxyServer | Out-String | Write-Host
Get-NetTCPConnection -State Listen -OwningProcess $p.Id -ErrorAction SilentlyContinue | Format-Table LocalAddress, LocalPort | Out-String | Write-Host
Run 'request through proxy' { curl.exe -s -o NUL -w '%{http_code}' -x http://127.0.0.1:9099 http://example.com }
Get-ChildItem "$env:APPDATA" | Select-Object -ExpandProperty Name | Write-Host
$script:After = { Check 'proxy of Windows is off after the upgrade' { (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings').ProxyEnable -eq 0 }; Check 'closed' { -not (Get-Process ProxyPin -ErrorAction SilentlyContinue) } }
