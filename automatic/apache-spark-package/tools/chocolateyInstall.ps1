$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Apache's main server is fast, but only has the newest versions. The archive has all of them, and is slow.
$archiveUrl = 'https://archive.apache.org/dist/spark/spark-4.3.0/spark-4.3.0-bin-hadoop3.tgz'
$url = $archiveUrl -replace '^https://archive\.apache\.org/dist/', 'https://downloads.apache.org/'
try { Get-WebHeaders $url | Out-Null } catch { $url = $archiveUrl }

$packageArgs = @{
  packageName  = 'apache-spark-package'
  fileFullPath = Join-Path $toolsDir 'spark.tgz'
  url          = $url
  checksum     = '51a2473d09c74b6b755d3c4158275922fe4fed9c3801d9e48ade6083dc03b45693274020fe0fcf2be2a607a6a828f7159f78609ef913049e98c1882d2d0aab5f'
  checksumType = 'sha512'
}
$sparkHome = Join-Path $toolsDir 'spark'
$unpacked = Join-Path $toolsDir 'unpacked'

# An earlier version's files must not mix with the new ones
$sparkHome, $unpacked | ForEach-Object { if (Test-Path $_) { Remove-Item $_ -Recurse -Force } }

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked | Out-Null
Remove-Item $packageArgs.fileFullPath -Force
$tar = Get-ChildItem $unpacked -File | Select-Object -First 1
Get-ChocolateyUnzip -FileFullPath $tar.FullName -Destination $unpacked | Out-Null
Remove-Item $tar.FullName -Force

$folder = Get-ChildItem $unpacked -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'bin\spark-submit.cmd') } | Select-Object -First 1
if (-not $folder) { throw 'bin\spark-submit.cmd not found in the archive' }
Move-Item $folder.FullName $sparkHome
Remove-Item $unpacked -Recurse -Force

Install-ChocolateyEnvironmentVariable -VariableName 'SPARK_HOME' -VariableValue $sparkHome -VariableType Machine
Install-ChocolateyPath -PathToInstall (Join-Path $sparkHome 'bin') -PathType Machine
