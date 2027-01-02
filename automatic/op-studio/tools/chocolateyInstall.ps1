$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has OP Studio for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'op-studio'
  fileType       = 'exe'
  url64bit       = 'https://github.com/ZSeven-W/op-studio/releases/download/v0.11.2/OpenPencil-0.11.2-x64-win-setup.exe'
  checksum64     = 'abd6f12798f9d90555df3dacbfd3bd64c78bb16657e1f81c777b07af0d9b43a9'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'OP Studio'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.11.2' -and -not $env:ChocolateyForce) {
  Write-Host "OP Studio $installed is already installed."
  return
}

$packageArgs.validExitCodes = @(0, 3010)
Install-ChocolateyPackage @packageArgs
