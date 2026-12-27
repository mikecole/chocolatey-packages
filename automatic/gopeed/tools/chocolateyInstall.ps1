$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Gopeed is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'gopeed'
  fileType       = 'exe'
  url64bit       = 'https://github.com/GopeedLab/gopeed/releases/download/v2.0.0/Gopeed-v2.0.0-windows-amd64.exe'
  checksum64     = 'afd8283bf34c9532f5033a29b5838d80652dfdbd8a932b4111404c18e36b9307'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Gopeed version *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.0.0' -and -not $env:ChocolateyForce) {
  Write-Host "Gopeed $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
