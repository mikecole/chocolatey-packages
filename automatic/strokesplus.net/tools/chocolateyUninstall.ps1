$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'StrokesPlus.net*'
if ($keys.Count -eq 0) {
  Write-Warning 'StrokesPlus.net is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$packageArgs = @{
  packageName    = 'strokesplus.net'
  fileType       = 'exe'
  file           = $keys[0].UninstallString.Trim('"')
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
  validExitCodes = @(0)
}

Uninstall-ChocolateyPackage @packageArgs

# The app's installer starts a WebView2 setup from the program folder, which can still be running. It keeps
# the uninstaller from removing that folder, so wait for both to finish, and then remove what's left of it.
$uninstaller = $packageArgs.file
$folder = Split-Path -Parent $uninstaller
$setup = Join-Path $folder 'MicrosoftEdgeWebview2Setup.exe'
function Get-Setup { Get-Process 'MicrosoftEdgeWebview2Setup' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $setup } }
for ($i = 0; $i -lt 90 -and ((Test-Path -LiteralPath $uninstaller) -or (Get-Setup)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $setup) {
  Get-Setup | Stop-Process -Force
  Start-Sleep -Seconds 1
  Remove-Item -LiteralPath $setup -Force -ErrorAction SilentlyContinue
}
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Recurse -File -Force)) {
  Remove-Item -LiteralPath $folder -Recurse -Force
}
