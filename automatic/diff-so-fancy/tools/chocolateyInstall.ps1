$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The script runs with the Perl that comes with Git for Windows
$gitDir = 'HKLM:\SOFTWARE\GitForWindows', 'HKCU:\SOFTWARE\GitForWindows', 'HKLM:\SOFTWARE\WOW6432Node\GitForWindows' |
  ForEach-Object { (Get-ItemProperty $_ -ErrorAction SilentlyContinue).InstallPath } |
  Where-Object { $_ -and (Test-Path (Join-Path $_ 'usr\bin\perl.exe')) } |
  Select-Object -First 1
if (-not $gitDir) { throw 'Could not find the Perl of Git for Windows. Install Git for Windows, not MinGit or its portable version.' }

$packageArgs = @{
  packageName  = 'diff-so-fancy'
  fileFullPath = Join-Path $tools 'diff-so-fancy'
  url          = 'https://github.com/so-fancy/diff-so-fancy/releases/download/v1.4.14/diff-so-fancy'
  checksum     = '98b2eb61c132f411d6005962ca14c3b5c537770bb283eef2c92dfef196f70983'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'diff-so-fancy' -Path (Join-Path $gitDir 'usr\bin\perl.exe') -Command $packageArgs.fileFullPath
