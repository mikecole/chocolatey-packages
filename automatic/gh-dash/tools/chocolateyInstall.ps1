$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'gh-dash'
  fileFullPath   = Join-Path $tools 'gh-dash.exe'
  url            = 'https://github.com/dlvhdr/gh-dash/releases/download/v4.28.1/gh-dash_v4.28.1_windows-386.exe'
  checksum       = '9ecafb859d17f35c0ff679a68f3a95762217a3e9a5a6a88915e92f8acda7f528'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/dlvhdr/gh-dash/releases/download/v4.28.1/gh-dash_v4.28.1_windows-amd64.exe'
  checksum64     = '28ffed05a7999598fe5fb124a1a3dc6762aa38c7f0b6afd40aa3c97d52447cba'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
