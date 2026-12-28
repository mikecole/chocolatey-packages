$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ddns-go'
  url            = 'https://github.com/jeessy2/ddns-go/releases/download/v6.18.5/ddns-go_6.18.5_windows_i386.zip'
  checksum       = 'f61bc2ea0e88c9d1293343f24e71d2a0cff91b39dca308b36104e77479091a13'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/jeessy2/ddns-go/releases/download/v6.18.5/ddns-go_6.18.5_windows_x86_64.zip'
  checksum64     = 'fcd27b2c8d7a36079a1e87f1a7b471a3004decb7caaaba41e442b1fab26b222c'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An upgrade stops the services that were set up with this copy of DDNS-GO, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
