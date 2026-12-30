$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ddns-go'
  url            = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.5/ddns-go_7.0.5_windows_i386.zip'
  checksum       = '12c7423edffced1b8dd3906563c620b7b80a4ff49b896ee4ec3bdac7fdeb3cca'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.5/ddns-go_7.0.5_windows_x86_64.zip'
  checksum64     = '1a478810491775d3713d64c6602bdd91047fa6363a6cd9ec785eb6641f499629'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An upgrade stops the services that were set up with this copy of DDNS-GO, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
