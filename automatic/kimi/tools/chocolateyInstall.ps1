$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Kimi is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'kimi'
  fileType       = 'exe'
  url64bit       = 'https://kimi-img.moonshot.cn/app/upgrade/Kimi-Setup-3.2.35.exe'
  checksum64     = '5b5ec02935fcc34b5f76bc5c7eb1569a16ca2b680684ac0f6a477f5e18fc2082dacbd3095cbb1c9a2beb5f02825344dcb955f6a6d6c46853a8ff81496dca2050'
  checksumType64 = 'sha512'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Kimi*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName | Where-Object { $_.DisplayName -match '^Kimi( \d[\d.]*)?$' }
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.2.35' -and -not $env:ChocolateyForce) {
  Write-Host "Kimi $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
