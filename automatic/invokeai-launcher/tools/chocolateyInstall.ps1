$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Invoke launcher is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'invokeai-launcher'
  fileType       = 'exe'
  url64bit       = 'https://github.com/invoke-ai/launcher/releases/download/v1.9.0-post.1/Invoke.Community.Edition.Setup.latest.exe'
  checksum64     = '6c91005bd1d2ee16f85856d9832e3c535dc77cd65c35fb9992a368f9b57a0715'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Invoke Community Edition*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys.DisplayVersion -replace '-post\.', '.' | Where-Object { $_ -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_ } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.9.0.1' -and -not $env:ChocolateyForce) {
  Write-Host "The Invoke launcher $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
