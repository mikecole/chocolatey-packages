$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ddns-go'
  url            = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.10/ddns-go_7.0.10_windows_i386.zip'
  checksum       = '5a5a337015d12431325988e47bbc06b5ab23ba8e13989b738118a1dd1789b89e'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.10/ddns-go_7.0.10_windows_x86_64.zip'
  checksum64     = 'bc381e1bb905dc4d28745f652e9d26426b6a5c792ed7e67712f1a0b79a41a637'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An upgrade stops the services that were set up with this copy of DDNS-GO, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
