$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'helm-docs is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$downloadDir = "$env:TEMP\helm-docs\$env:ChocolateyPackageVersion"

$packageArgs = @{
  packageName    = 'helm-docs'
  fileFullPath   = "$downloadDir\helm-docs.tar.gz"
  url64bit       = 'https://github.com/norwoodj/helm-docs/releases/download/v1.16.1/helm-docs_1.16.1_Windows_x86_64.tar.gz'
  checksum64     = 'efa5e78900955186fceeffbf54a08f6f4b872466e289e5ed48a070ff1de1df14'
  checksumType64 = 'sha256'
}

$arm64 = @{
  url64bit   = 'https://github.com/norwoodj/helm-docs/releases/download/v1.16.1/helm-docs_1.16.1_Windows_arm64.tar.gz'
  checksum64 = '6c10c5125f9c180dd7f4d0e00c52dc5713a223f74c296c157bcd17fa1a5f6af5'
}
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) { foreach ($name in $arm64.Keys) { $packageArgs[$name] = $arm64[$name] } }

$archive = Get-ChocolateyWebFile @packageArgs

# The .tar.gz file has a .tar file in it
Get-ChocolateyUnzip -FileFullPath $archive -Destination $downloadDir
Get-ChocolateyUnzip -FileFullPath (Get-ChildItem $downloadDir -Filter *.tar)[0].FullName -Destination $toolsDir
Remove-Item $downloadDir -Recurse -Force -ErrorAction SilentlyContinue
