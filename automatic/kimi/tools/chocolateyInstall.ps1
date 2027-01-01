$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Kimi is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'kimi'
  fileType       = 'exe'
  url64bit       = 'https://kimi-img.moonshot.cn/app/upgrade/Kimi-Setup-3.2.36.exe'
  checksum64     = '416520bd226283e5b17debd10d6da87b1a3c2cec5ed7f0293ebb1f6dd45bea15a676e796208ca27ca8ed6e555ef020acd252598d59781bffa3a72d9072bed0fc'
  checksumType64 = 'sha512'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Kimi*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName | Where-Object { $_.DisplayName -match '^Kimi( \d[\d.]*)?$' }
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.2.36' -and -not $env:ChocolateyForce) {
  Write-Host "Kimi $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
