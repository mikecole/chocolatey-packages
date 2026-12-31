$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Winget-AutoUpdate for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'winget-autoupdate'
  fileType       = 'msi'
  url64bit       = 'https://github.com/Romanitho/Winget-AutoUpdate/releases/download/v2.12.0/WAU.msi'
  checksum64     = 'f5ab2303fdf82fbfcb2248cca4f96479fe17d74584a528b0f86b3dbe9f9e9718'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\winget-autoupdate.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Winget-AutoUpdate*'
}

# WAU updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.12.0' -and -not $env:ChocolateyForce) {
  Write-Host "Winget-AutoUpdate $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
