$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Emdash for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'emdash'
  fileType       = 'exe'
  url64bit       = 'https://github.com/generalaction/emdash/releases/download/v1.2.35/emdash-x64.exe'
  checksum64     = 'd1db7992ced62429f4898d22f64e8c44061fc93ced9a13ed52007f170cdadcd5'
  checksumType64 = 'sha256'
  silentArgs     = '/currentuser /S'
  validExitCodes = @(0)
  softwareName   = 'Emdash*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.2.35' -and -not $env:ChocolateyForce) {
  Write-Host "Emdash $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
