$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Granola for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'granola'
  fileType       = 'exe'
  url64bit       = 'https://dr2v7l5emb758.cloudfront.net/7.971.6/Granola-7.971.6-win-x64.exe'
  checksum64     = '461c1be1385150e1075b4cdd46bbf3d175a0c8bf4502ec7ab2c20934dcdced7b'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Granola*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '7.971.6' -and -not $env:ChocolateyForce) {
  Write-Host "Granola $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
