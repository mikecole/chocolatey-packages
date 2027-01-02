$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Samsung USB Driver for Mobile Phones'
if ($keys.Count -eq 0) {
  Write-Warning 'The Samsung USB driver is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
Uninstall-ChocolateyPackage -PackageName 'samsung-usb-driver' -FileType 'exe' -SilentArgs '-s' -File $uninstaller -ValidExitCodes @(0, 3010)

# The uninstaller leaves itself and a DLL behind
$folder = Split-Path $uninstaller
if ($folder -like '*\Samsung\USB Drivers' -and -not (Get-UninstallRegistryKey -SoftwareName 'Samsung USB Driver for Mobile Phones')) {
  foreach ($name in 'Uninstall.exe', 'dgderapi.dll') {
    $file = Join-Path $folder $name
    for ($i = 0; $i -lt 10 -and (Test-Path $file); $i++) {
      Remove-Item $file -Force -ErrorAction SilentlyContinue
      if (Test-Path $file) { Start-Sleep -Seconds 1 }
    }
  }
  foreach ($path in $folder, (Split-Path $folder)) {
    if ((Test-Path $path) -and -not (Get-ChildItem $path -Force)) { Remove-Item $path -Force }
  }
}
