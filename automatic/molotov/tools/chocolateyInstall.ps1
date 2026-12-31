$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Molotov is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '8.2.0'
$installed = Get-UninstallRegistryKey -SoftwareName 'Molotov' | Where-Object { $_.PSChildName -eq 'Molotov' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Molotov $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'molotov'
  fileType       = 'exe'
  url64bit       = 'https://desktop-app.molotov.tv/stable/win32/x64/Molotov-8.2.0%20Setup.exe'
  checksum64     = '695d690221a9e3bce9f8e2750249a637abb7123a2bc9569e872a8d11fa786aa7'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Molotov'
}

Install-ChocolateyPackage @packageArgs

# Version 4.4.4 had its Start menu shortcut in a folder of its own, and newer versions add another one without removing it
$programs = [Environment]::GetFolderPath('Programs')
$oldFolder = Join-Path $programs 'Molotov'
$oldShortcut = Join-Path $oldFolder 'Molotov.lnk'
$otherShortcuts = Get-ChildItem $programs -Filter 'Molotov.lnk' -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -ne $oldShortcut }
if ($otherShortcuts -and (Test-Path $oldShortcut)) {
  Remove-Item $oldShortcut -Force
  if (-not (Get-ChildItem $oldFolder -Force)) { Remove-Item $oldFolder -Force }
}
