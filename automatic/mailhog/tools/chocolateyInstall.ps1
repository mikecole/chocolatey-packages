$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'mailhog'
  fileFullPath = Join-Path $tools 'mailhog.exe'
  url          = 'https://github.com/mailhog/MailHog/releases/download/v1.0.1/MailHog_windows_386.exe'
  checksum     = 'aa8c1f415da193d81d46e0662c86cb4fb271596fda32172cfdd44b68a37d1b8a'
  checksumType = 'sha256'
  url64bit       = 'https://github.com/mailhog/MailHog/releases/download/v1.0.1/MailHog_windows_amd64.exe'
  checksum64     = 'b217990446e97a60ff09ec21d3f86e54415595148904a7f7737f5019d01671ce'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
