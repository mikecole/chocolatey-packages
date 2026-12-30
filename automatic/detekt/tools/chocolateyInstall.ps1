$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'detekt'
  url           = 'https://github.com/detekt/detekt/releases/download/v1.23.8/detekt-cli-1.23.8.zip'
  checksum      = 'ff9f9258879ff2ec4349114740221498afec46a85cf6302c9f80b06eb4429501'
  checksumType  = 'sha256'
  unzipLocation = Join-Path $tools 'detekt'
}

# Remove the previous version, because its files have other names
$folder = Join-Path $tools 'detekt'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs

$program = @(Get-ChildItem -LiteralPath $folder -Recurse -Filter 'detekt-cli.bat')
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
Install-BinFile -Name 'detekt' -Path $program[0].FullName
