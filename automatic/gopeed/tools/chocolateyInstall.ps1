$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Gopeed is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'gopeed'
  fileType       = 'exe'
  url64bit       = 'https://github.com/GopeedLab/gopeed/releases/download/v2.1.0/Gopeed-v2.1.0-windows-amd64.exe'
  checksum64     = '32b49b8f27ae88f98f1d981d431e9cfaf1fa5ef2c9be205e4bf47d93e96d6037'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Gopeed version *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.1.0' -and -not $env:ChocolateyForce) {
  Write-Host "Gopeed $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
