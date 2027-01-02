$ErrorActionPreference = 'Stop'
$w = "$env:RUNNER_TEMP\old"; Copy-Item automatic\aws-vpn-client $w -Recurse; New-Item "$env:RUNNER_TEMP\pk" -ItemType Directory -Force | Out-Null
$i = "$w\tools\chocolateyInstall.ps1"; $c = Get-Content $i -Raw
$c = $c.Replace('5d728683468dbd3c858f352910bfd528953d50d02b4a4ff749cf214f7ebce382', '98154ce67f73aacc4076b86643473270fe3092efb60ab3d13d81195e33fbb4ca').Replace('269b5f3def0409efd4bc0659df85eb6e6e15d387c786b068c53149a0413c9b6a', '1d1fa9106966e3b837e68ae6e891dca6ca5ac286ca5bb5281d3ee4af13df37de').Replace('6.4.1', '6.4.0')
Set-Content $i $c; (Get-Content "$w\aws-vpn-client.nuspec" -Raw -Encoding UTF8).Replace('<version>6.4.1<', '<version>6.4.0<') | Set-Content "$w\aws-vpn-client.nuspec" -Encoding UTF8
choco pack "$w\aws-vpn-client.nuspec" --outputdirectory "$env:RUNNER_TEMP\pk"; choco pack automatic\aws-vpn-client\aws-vpn-client.nuspec --outputdirectory "$env:RUNNER_TEMP\pk"
function Show($what) { $k = Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object { $_.DisplayName -eq 'AWS VPN Client' }; Write-Host "TEMP $what : exit $LASTEXITCODE, installed $($k.DisplayVersion -join ', '), service $((Get-Service 'AWS VPN Client Service' -ErrorAction SilentlyContinue).Status)" }
$src = "--source=$env:RUNNER_TEMP\pk"
choco install aws-vpn-client --version 6.4.0 $src -y --no-progress; Show 'install 6.4.0'
Start-Process "$env:ProgramFiles\Amazon\AWS VPN Client\AWS VPN Client.exe"; Start-Sleep 10
Write-Host "TEMP app running: $(@(Get-Process 'AWS VPN Client' -ErrorAction SilentlyContinue).Count)"
choco upgrade aws-vpn-client --version 6.4.1 $src -y --no-progress; Show 'upgrade to 6.4.1 with the app open'
choco upgrade aws-vpn-client --version 6.4.0 --allow-downgrade $src -y --no-progress; Show '6.4.0 package over 6.4.1'
Start-Process "$env:ProgramFiles\Amazon\AWS VPN Client\AWS VPN Client.exe"; Start-Sleep 10
Get-ChildItem C:\ProgramData\Amazon, "$env:APPDATA\AWSVPNClient", "$env:APPDATA\AWS VPN Client" -Recurse -Depth 2 -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "TEMP before: $($_.FullName)" }
choco uninstall aws-vpn-client -y --no-progress; Show 'uninstall with the app open'
Get-ChildItem C:\ProgramData\Amazon -Recurse -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "TEMP left: $($_.FullName)" }
Write-Host "TEMP program folder left: $(Test-Path "$env:ProgramFiles\Amazon\AWS VPN Client"); still running: $(@(Get-Process 'AWS VPN Client', 'aws-*' -ErrorAction SilentlyContinue).Count)"
Write-Host "TEMP drivers: $((pnputil /enum-drivers | Select-String 'tap|oemvista') -join '; ')"
exit 0
