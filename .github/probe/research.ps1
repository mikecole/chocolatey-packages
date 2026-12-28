# Test only: the icon, and an upgrade from the version on the gallery
$ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[Text.Encoding]::UTF8
Set-Location $env:TEMP
Write-Host '== current gallery package'
choco install XnView --version 2.52.2 -y --no-progress | Select-Object -Last 12 | Write-Host; Write-Host "exit $LASTEXITCODE"
choco install XnView --version 2.52.2 -y --no-progress --force --ignore-checksums | Select-Object -Last 5 | Write-Host; Write-Host "exit $LASTEXITCODE"
$exe='C:\Program Files (x86)\XnView\xnview.exe'
7z x $exe -oico '.rsrc\*' -r -y | Out-Null
Get-ChildItem ico -Recurse -File | Where-Object FullName -match 'ICON' | Sort-Object Length -Descending | Select-Object -First 8 | ForEach-Object { Write-Host "$($_.FullName) $($_.Length)" }
$i=Get-ChildItem ico -Recurse -File | Where-Object FullName -match '\\ICON\\' | Sort-Object Length -Descending | Select-Object -First 1
Write-Host 'BEGIN ICON'; [Convert]::ToBase64String([IO.File]::ReadAllBytes($i.FullName)) -split '(.{4000})' | Where-Object { $_ } | Write-Host; Write-Host 'END ICON'
Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs","$env:PUBLIC\Desktop","$env:USERPROFILE\Desktop","$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter *.lnk | Where-Object FullName -like '*xn*' | Select-Object -Expand FullName | Write-Host
$root="$env:GITHUB_WORKSPACE\automatic\XnView"
if (Test-Path "$root\XnView.nuspec") {
  New-Item pk -ItemType Directory -Force | Out-Null; choco pack "$root\XnView.nuspec" --outputdirectory pk | Write-Host
  $src="$pwd\pk;https://community.chocolatey.org/api/v2/"
  function V { Write-Host "installed: $((Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\XnView_is1' -ErrorAction SilentlyContinue).DisplayVersion)" }
  curl.exe -sL -o old.exe https://download.xnview.com/versions/XnView_Classic/XnView_Classic-2.52.2-win-full.exe
  $p=Start-Process .\old.exe '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-' -PassThru -Wait; V
  $r=Start-Process $exe -PassThru; Start-Sleep 6; Write-Host "running: $(-not $r.HasExited)"
  Write-Host '== upgrade while running'
  choco upgrade XnView -y --no-progress --source $src | Select-Object -Last 14 | Write-Host; Write-Host "exit $LASTEXITCODE"; V
  Write-Host "still running: $([bool](Get-Process xnview -ErrorAction SilentlyContinue))"
  Write-Host '== uninstall next to XnView MP, while running'
  if (-not (Get-Process xnview -ErrorAction SilentlyContinue)) { Start-Process $exe; Start-Sleep 6 }
  $f='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\XnViewMP_is1'; New-Item $f -Force | Out-Null; Set-ItemProperty $f DisplayName 'XnViewMP 1.9.0'; Set-ItemProperty $f UninstallString '"C:\none.exe"'
  choco uninstall XnView -y | Select-Object -Last 10 | Write-Host; Write-Host "exit $LASTEXITCODE"; V
  Write-Host "MP entry kept: $(Test-Path $f)"
  Write-Host "still running: $([bool](Get-Process xnview -ErrorAction SilentlyContinue)); folder left: $(Test-Path 'C:\Program Files (x86)\XnView')"
  Get-ChildItem 'C:\Program Files (x86)\XnView' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 10 -Expand FullName | Write-Host
  Get-ChildItem $env:APPDATA\XnView -ErrorAction SilentlyContinue | Select-Object -Expand FullName | Write-Host
}
exit 0
