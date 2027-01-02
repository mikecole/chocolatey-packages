$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'AWS VPN Client is only available for 64-bit Windows.' }
if ([int] (Get-CimInstance Win32_OperatingSystem).BuildNumber -lt 22000) { Write-Warning 'Amazon supports AWS VPN Client on Windows 11 only. It may not work on this version of Windows.' }

$packageArgs = @{
  packageName    = 'aws-vpn-client'
  fileType       = 'msi'
  url64bit       = 'https://d3c4iklh14o4hj.cloudfront.net/WPF/6.4.1/AWS_VPN_Client.msi'
  checksum64     = '5d728683468dbd3c858f352910bfd528953d50d02b4a4ff749cf214f7ebce382'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\aws-vpn-client.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'AWS VPN Client'
}

$urlArm64      = 'https://d3c4iklh14o4hj.cloudfront.net/WPF_ARM64/6.4.1/AWS_VPN_Client_ARM64.msi'
$checksumArm64 = '269b5f3def0409efd4bc0659df85eb6e6e15d387c786b068c53149a0413c9b6a'

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  $packageArgs.url64bit   = $urlArm64
  $packageArgs.checksum64 = $checksumArm64
}

# The installer refuses to replace a newer version
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$newer = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' -and [version] $_.DisplayVersion -gt [version] '6.4.1' } | Select-Object -First 1
if ($newer) {
  Write-Host "AWS VPN Client $($newer.DisplayVersion) is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
