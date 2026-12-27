$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Folo'
if ($keys.Count -eq 0) {
  Write-Warning 'Folo is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$folder = Split-Path $uninstaller
$running = Get-Process Folo -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'folo' -FileType 'exe' -SilentArgs '--uninstall --silent' -ValidExitCodes @(0) -File $uninstaller

# The uninstaller leaves its own files there
if ((Split-Path $folder -Leaf) -eq 'Folo') {
  for ($i = 0; (Test-Path -LiteralPath $folder) -and $i -lt 10; $i++) {
    if ($i) { Start-Sleep -Seconds 1 }
    Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue
  }
}

# The app opens these links, and the uninstaller leaves them pointing to it
foreach ($scheme in 'folo', 'follow') {
  $key = "HKCU:\Software\Classes\$scheme"
  $command = Get-Item -LiteralPath "$key\shell\open\command" -ErrorAction SilentlyContinue
  if ($command -and $command.GetValue('') -like "*$folder\*") { Remove-Item -LiteralPath $key -Recurse -Force }
}
