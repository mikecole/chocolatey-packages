# Test only: update both packages from the gallery's versions, while they run
$ErrorActionPreference='Continue'; $ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[Text.Encoding]::UTF8
Set-Location $env:TEMP; New-Item pk -ItemType Directory -Force | Out-Null
$src="$pwd\pk;https://community.chocolatey.org/api/v2/"
foreach ($i in 'iperf3','rclonebrowser') {
  Write-Host "== $i"
  choco pack "$env:GITHUB_WORKSPACE\automatic\$i\$i.nuspec" --outputdirectory pk | Out-Null
  $old = @{iperf3='3.16.0';rclonebrowser='1.2'}[$i]
  choco install $i --version $old -y --no-progress | Select-Object -Last 6 | Write-Host; Write-Host "old exit $LASTEXITCODE"
  Get-Content "$env:ChocolateyInstall\lib\$i\$i.nuspec" | Write-Host
  Get-ChildItem "$env:ChocolateyInstall\lib\$i" -Recurse -Filter *.exe | ForEach-Object FullName | Write-Host
  $p = if ($i -eq 'iperf3') { Start-Process iperf3 '-s' -PassThru -WindowStyle Hidden } else { Start-Process (Get-ChildItem "$env:ChocolateyInstall\lib\$i" -Recurse -Filter RcloneBrowser.exe)[0].FullName -PassThru }
  Start-Sleep 5; Write-Host "running: $((Get-Process $i -ErrorAction SilentlyContinue).Path)"
  choco upgrade $i -y --no-progress --source $src | Select-Object -Last 25 | Write-Host; Write-Host "upgrade while running exit $LASTEXITCODE"
  Write-Host "still running: $([bool](Get-Process $i -ErrorAction SilentlyContinue))"
  Get-Process $i -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
  choco upgrade $i -y --no-progress --source $src | Select-Object -Last 8 | Write-Host; Write-Host "upgrade again exit $LASTEXITCODE"
  choco list $i | Write-Host; Get-ChildItem "$env:ChocolateyInstall\lib\$i" -Recurse -File | ForEach-Object FullName | Write-Host
}
iperf3 -v
Write-Host "command of the old package left: $(Test-Path "$env:ChocolateyInstall\bin\RcloneBrowser.exe")"
exit 0
