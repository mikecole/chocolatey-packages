$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Copilot'
if ($keys.Count -eq 0) {
  Write-Warning 'Microsoft Copilot is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# A running app keeps its files in use
$folder = Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Copilot\Application'
if ($folder) {
  $running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Microsoft Copilot.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}

Uninstall-ChocolateyPackage -PackageName 'microsoft-copilot' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010)

# The uninstaller leaves the app's link types behind. Keep any that another program has taken over
foreach ($name in 'ms-copilot', 'ms-getoffice', 'ms-officeapp') {
  $key = "HKCU:\Software\Classes\$name"
  if (-not (Test-Path $key)) { continue }
  $command = (Get-ItemProperty "$key\shell\open\command" -ErrorAction SilentlyContinue).'(default)'
  if (-not $command -or $command -like "*$folder\*") { Remove-Item $key -Recurse -Force }
}
