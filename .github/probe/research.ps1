# Test only: update iperf3 from a stand-in for the old package (no BeforeModify script) while its server runs
$ErrorActionPreference='Continue'; $ProgressPreference='SilentlyContinue'
Set-Location $env:TEMP; New-Item pk, old -ItemType Directory -Force | Out-Null
Copy-Item "$env:GITHUB_WORKSPACE\automatic\iperf3\*" old -Recurse; Remove-Item old\tools\chocolateyBeforeModify.ps1
(Get-Content old\iperf3.nuspec -Raw -Encoding UTF8) -replace '<version>3.22.2<', '<version>3.20.0<' | Set-Content old\iperf3.nuspec -Encoding UTF8
choco pack old\iperf3.nuspec --outputdirectory pk | Out-Null; choco pack "$env:GITHUB_WORKSPACE\automatic\iperf3\iperf3.nuspec" --outputdirectory pk | Out-Null
choco install iperf3 --version 3.20.0 -y --no-progress --source "$pwd\pk" | Select-Object -Last 3 | Write-Host
Start-Process iperf3 '-s' -WindowStyle Hidden; Start-Sleep 3
Write-Host "== running: $((Get-Process iperf3).Path)"
choco upgrade iperf3 -y --no-progress --source "$pwd\pk" | Write-Host; Write-Host "upgrade exit $LASTEXITCODE"
Get-Process iperf3 -ErrorAction SilentlyContinue | Format-Table Id, Path | Out-String | Write-Host
choco list iperf3 | Write-Host; Get-ChildItem "$env:ChocolateyInstall\lib\iperf3" -Recurse -File | ForEach-Object { "$($_.Length) $($_.FullName)" } | Write-Host
exit 0
