$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$unzipDir = Join-Path $env:TEMP "master-me-$env:chocolateyPackageVersion"

$packageArgs = @{
  packageName    = 'master-me'
  unzipLocation  = $unzipDir
  url64bit       = 'https://github.com/trummerschlunk/master_me/releases/download/1.3.1/master_me-1.3.1-win64.zip'
  checksum64     = '0122b72259fd54f99854d038cd7f850f06f6f62d68495f6cc15f57251938fd72'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# The zip has one top folder, master_me-<version>
$source = Get-ChildItem $unzipDir -Directory | Where-Object Name -like 'master_me-*' | Select-Object -First 1
if (-not $source) { throw "No master_me-<version> folder in the downloaded zip" }

$targets = Get-MasterMeTargets
foreach ($name in $targets.Keys) {
  $item = Join-Path $source.FullName $name
  if (-not (Test-Path $item)) { throw "'$name' is missing from the downloaded zip" }

  $destDir = $targets[$name]
  $dest = Join-Path $destDir $name
  if (-not (Test-Path $destDir)) { New-Item $destDir -ItemType Directory -Force | Out-Null }
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }   # replace an older version
  Copy-Item $item $dest -Recurse -Force
  Write-Host "Installed $dest"
}

Remove-Item $unzipDir -Recurse -Force -ErrorAction SilentlyContinue
