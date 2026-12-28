$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'STranslate is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'stranslate'
  fileType       = 'exe'
  url64bit       = 'https://github.com/STranslate/STranslate/releases/download/v2.0.12/STranslate-win-Setup.exe'
  checksum64     = '89dd3330d77f4f84872a68ea0d88ad3ff1cbcf70570a81bfe917ec01cd051af9'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'STranslate'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.0.12' -and -not $env:ChocolateyForce) {
  Write-Host "STranslate $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
