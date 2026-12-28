# Test only: the icon, and an upgrade from the version on the gallery
$ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[Text.Encoding]::UTF8
Set-Location $env:TEMP
Write-Host '== current gallery package'
choco install XnView --version 2.52.2 -y --no-progress | Select-Object -Last 12 | Write-Host; Write-Host "exit $LASTEXITCODE"
choco install XnView --version 2.52.2 -y --no-progress --force --ignore-checksums | Select-Object -Last 5 | Write-Host; Write-Host "exit $LASTEXITCODE"
$exe='C:\Program Files (x86)\XnView\xnview.exe'
7z x $exe -oico '.rsrc\*' -r -y | Out-Null
$n=0; foreach ($u in 'https://www.xnview.com/assets/img/app-xnview-512.png','http://www.xnview.com/assets/img/app-xnview-512.png','https://img.chocolatey.org/packages/XnView.2.52.2.png','https://community.chocolatey.org/content/packageimages/XnView.2.52.2.png') {
  $n++; Write-Host (curl.exe -sL -A 'Mozilla/5.0' -m 30 -o "c$n" -w '%{http_code} %{content_type} %{size_download}' $u) $u
  if ((Get-Item "c$n").Length -gt 2000 -and [IO.File]::ReadAllBytes("$pwd\c$n")[1] -eq 0x50) { Copy-Item "c$n" best } }
Copy-Item ico\.rsrc\BITMAP\ABOUTICON.bmp about -ErrorAction SilentlyContinue
foreach ($f in 'best','about') { if (Test-Path $f) { Write-Host "BEGIN $f"; [Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\$f")) -split '(.{4000})' | Where-Object { $_ } | Write-Host; Write-Host "END $f" } }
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
