$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'DBX is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'dbx'
  fileType       = 'msi'
  url64bit       = 'https://github.com/t8y2/dbx/releases/download/v0.6.85/DBX_0.6.85_x64_en-US.msi'
  checksum64     = '354c61de4fa2b88b74aac95b6767030b6b608732a29325dd6634ab5a7f3cc207'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\dbx.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'DBX'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.6.85' -and -not $env:ChocolateyForce) {
  Write-Host "DBX $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
