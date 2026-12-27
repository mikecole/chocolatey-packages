$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'sniffnet'
  fileType       = 'msi'
  url            = 'https://github.com/GyulyVGC/sniffnet/releases/download/v1.6.0/Sniffnet_Windows_x86.msi'
  checksum       = '1e031c23d6117e01f633c18551e05d6b863cf5858afe144765af01bfd853a9c7'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/GyulyVGC/sniffnet/releases/download/v1.6.0/Sniffnet_Windows_x64.msi'
  checksum64     = '37da7e813f75a9881a3a7133d60b7e634ac0c97edf7df66e9fc94022ad4f2f00'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\sniffnet.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Sniffnet'
}

Install-ChocolateyPackage @packageArgs

if (-not (Test-Path -LiteralPath "$env:SystemRoot\System32\Npcap\wpcap.dll") -and -not (Test-Path -LiteralPath "$env:SystemRoot\System32\wpcap.dll")) {
  Write-Warning 'Sniffnet needs Npcap to start. Get it from https://npcap.com/#download'
}
