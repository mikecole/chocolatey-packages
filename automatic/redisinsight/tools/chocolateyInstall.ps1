$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Redis Insight is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'redisinsight'
  fileType       = 'exe'
  url64bit       = 'https://github.com/redis/RedisInsight/releases/download/3.12.0/Redis-Insight-win-installer.exe'
  checksum64     = '57e9f9a95c0436d0ba1fddf1dbd5a22e222664a19bd0b3da2f61bc7c782c9d87'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Redis Insight*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] ($_.DisplayVersion -replace '-', '.') } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.12.0' -and -not $env:ChocolateyForce) {
  Write-Host "Redis Insight $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
