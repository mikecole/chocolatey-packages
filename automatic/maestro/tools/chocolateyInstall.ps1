$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version, because Maestro loads every file in its lib folder
$folder = Join-Path $tools 'maestro'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

$packageArgs = @{
  packageName   = 'maestro'
  url           = 'https://github.com/mobile-dev-inc/Maestro/releases/download/cli-2.14.0/maestro.zip'
  checksum      = '8ec4d45b57d8fe1cabac5063fba93fe8badd1b0768a01918be2c192b28b96500'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

Install-ChocolateyZipPackage @packageArgs

Install-BinFile -Name 'maestro' -Path (Join-Path $folder 'bin\maestro.bat')
