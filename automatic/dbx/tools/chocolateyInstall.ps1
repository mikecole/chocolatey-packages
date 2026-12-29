$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'DBX is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'dbx'
  fileType       = 'msi'
  url64bit       = 'https://github.com/t8y2/dbx/releases/download/v0.6.86/DBX_0.6.86_x64_en-US.msi'
  checksum64     = '305ecb1c5423b0ad667a10ee37bd6ddab27c078da76f5e3918555133a03bc2b5'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\dbx.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'DBX'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.6.86' -and -not $env:ChocolateyForce) {
  Write-Host "DBX $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
