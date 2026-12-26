$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Clash Verge Rev is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'clash-verge-rev'
  fileType       = 'exe'
  url64bit       = 'https://github.com/clash-verge-rev/clash-verge-rev/releases/download/v2.6.0/Clash.Verge_2.6.0_x64-setup.exe'
  checksum64     = '11c0acb973993910d49c85a6f8d3039372f4c88ddb64417005afc056656e93c0'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Clash Verge*'
}

$urlArm64      = 'https://github.com/clash-verge-rev/clash-verge-rev/releases/download/v2.6.0/Clash.Verge_2.6.0_arm64-setup.exe'
$checksumArm64 = '301fee370702ac003f002c19caa70737e8708adc99886353adbd10fbaf35dce3'

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  $packageArgs.url64bit   = $urlArm64
  $packageArgs.checksum64 = $checksumArm64
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.6.0' -and -not $env:ChocolateyForce) {
  Write-Host "Clash Verge Rev $installed is already installed."
  return
}

# The installer closes the app. /R starts it again, because Windows can depend on its proxy.
if (Get-Process -Name 'clash-verge' -ErrorAction SilentlyContinue) { $packageArgs.silentArgs += ' /R' }

Install-ChocolateyPackage @packageArgs
