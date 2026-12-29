$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Lima is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the previous version, because the templates can have different names in each version
$folder = Join-Path $tools 'lima'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

$packageArgs = @{
  packageName    = 'lima'
  url64bit       = 'https://github.com/lima-vm/lima/releases/download/v2.3.2/lima-2.3.2-Windows-AMD64.zip'
  checksum64     = '8147b66dbfabe38bf05f2560eb5dcd7e842a5a2452949b593ab5cfdd1c030584'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

Install-ChocolateyZipPackage @packageArgs

# limactl starts these itself, so they need no command
Get-ChildItem -LiteralPath (Join-Path $folder 'libexec') -Filter '*.exe' -Recurse | ForEach-Object {
  New-Item -ItemType File -Path "$($_.FullName).ignore" -Force | Out-Null
}

Install-BinFile -Name 'lima' -Path (Join-Path $folder 'bin\lima.bat')
