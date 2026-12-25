$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$version = '1.0.3'

# Files of an earlier version would mix with the new ones
Get-ChildItem $toolsDir -Directory -Filter 'enjarify-*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName   = 'enjarify'
  url           = 'https://github.com/Storyyeller/enjarify/archive/refs/tags/1.0.3.zip'
  checksum      = 'c13914acfcbbb1e6e16ababf8f1f271156b5ddddf7de7142b0ace04c86f038e7'
  checksumType  = 'sha256'
  unzipLocation = $toolsDir
}

Install-ChocolateyZipPackage @packageArgs

# The publisher's enjarify.bat needs a python3 command, which Python doesn't have on Windows
$script = Join-Path $toolsDir 'enjarify.cmd'
$lines = @(
  '@echo off'
  'setlocal'
  "set `"PYTHONPATH=%~dp0enjarify-$version`""
  'set "PYTHON=python"'
  'where /q py && set "PYTHON=py -3"'
  'where /q pypy3 && set "PYTHON=pypy3"'
  '%PYTHON% -O -m enjarify.main %*'
)
Set-Content -Path $script -Value $lines -Encoding Ascii
Install-BinFile -Name 'enjarify' -Path $script
