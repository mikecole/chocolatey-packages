$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'PlumeImpactor'
if ($keys.Count -eq 0) {
  Write-Warning 'Impactor is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$uninstaller = $keys[0].UninstallString.Trim('"')
$folder = Split-Path $uninstaller
$key = $keys[0].PSPath

$running = Get-Process plumeimpactor -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Impactor.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller carries on in the background, so wait until it has removed its registry key
Uninstall-ChocolateyPackage -PackageName 'impactor' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Impactor uninstaller did not finish: $uninstaller is still there" }
