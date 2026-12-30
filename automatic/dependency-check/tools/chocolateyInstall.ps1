$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'dependency-check'
  url           = 'https://github.com/dependency-check/DependencyCheck/releases/download/v13.1.0/dependency-check-13.1.0-release.zip'
  checksum      = '978733c2db2c55f60638deb2ea35f5dd05873e8417f408493f1e54aa7b4a525d'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

# Remove the previous version, because its files have other names
$folder = Join-Path $tools 'dependency-check'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs

Install-BinFile -Name 'dependency-check' -Path (Join-Path $tools 'dependency-check.cmd')
