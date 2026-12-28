$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'go2rtc'
  url            = 'https://github.com/AlexxIT/go2rtc/releases/download/v1.11.0/go2rtc_win32.zip'
  checksum       = '9485bec7144c41a6f6d6e4c0818bc52baf8cec1500152eb07b96cfa464f4dda4'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/AlexxIT/go2rtc/releases/download/v1.11.0/go2rtc_win64.zip'
  checksum64     = '581e7d4974df534c6412bde40b60feca5ac26f38a0491b5be879e8b680626668'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# Use the short name on the command line
$program = @(Get-ChildItem -LiteralPath $tools -Filter 'go2rtc_windows_*.exe')
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
Move-Item -LiteralPath $program[0].FullName -Destination (Join-Path $tools 'go2rtc.exe') -Force
