$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ddns-go'
  url            = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.2/ddns-go_7.0.2_windows_i386.zip'
  checksum       = '60c9f864008b477dc4414943491f760638d8124119f7a1ce29b6d3fe9cf96f10'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/jeessy2/ddns-go/releases/download/v7.0.2/ddns-go_7.0.2_windows_x86_64.zip'
  checksum64     = '9686debdb4098a9adff40762adffb90d5ca397ce9a64e58221be8a3206dbcb43'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An upgrade stops the services that were set up with this copy of DDNS-GO, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
