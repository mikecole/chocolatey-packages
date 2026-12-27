$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Voicebox is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'voicebox'
  fileType       = 'msi'
  url64bit       = 'https://github.com/jamiepine/voicebox/releases/download/v0.7.3/Voicebox_0.7.3_x64_en-US.msi'
  checksum64     = '4fff9ef1ce67c432088da2c2c6ace84a95955b6718cdb0202147322e0c9ae339'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\voicebox.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Voicebox'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.7.3' -and -not $env:ChocolateyForce) {
  Write-Host "Voicebox $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
