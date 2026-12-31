$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ddns-go'
  url            = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.8/ddns-go_7.0.8_windows_i386.zip'
  checksum       = '175e1a8c0f5972a66f5602ca72248452ec5aa6e64defa381ed02bc1c05f2c701'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.8/ddns-go_7.0.8_windows_x86_64.zip'
  checksum64     = 'dc594768d074bf23a99b15fdf63dcbfeb79cb56e23fcbdc3e07c66809e0339ad'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An upgrade stops the services that were set up with this copy of DDNS-GO, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
