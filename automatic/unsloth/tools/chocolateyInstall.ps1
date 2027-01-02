$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Unsloth for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'unsloth'
  fileType       = 'exe'
  url64bit       = 'https://github.com/unslothai/unsloth/releases/download/v0.1.945-beta/Unsloth-Desktop-Windows-x64.exe'
  checksum64     = 'c73b8d7fb33530c7f50aa9f92472486d8bf6b63f103541a20f7c9fb889a9492f'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Unsloth'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.1.945' -and -not $env:ChocolateyForce) {
  Write-Host "Unsloth $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
