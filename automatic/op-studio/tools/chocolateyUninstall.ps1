$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'OP Studio'
if ($keys.Count -eq 0) {
  Write-Warning 'OP Studio is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The uninstaller can't remove files that are in use
$folder = Split-Path $uninstaller
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing OP Studio.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'op-studio' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
# It can carry on in the background, so wait until it has removed itself and its registry key
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The OP Studio uninstaller did not finish: $uninstaller is still there" }

# The uninstaller leaves these files behind
foreach ($name in 'libEGL.dll', 'libGLESv2.dll', 'd3dcompiler_47.dll') { Remove-Item -LiteralPath (Join-Path $folder $name) -Force -ErrorAction SilentlyContinue }
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder -Force }
