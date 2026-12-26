$ErrorActionPreference = 'Stop'

# The installer checks this too, but its silent mode doesn't say why it fails
$excelKeys = 'HKLM:\SOFTWARE\Microsoft\Office\16.0\Excel\InstallRoot', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Office\16.0\Excel\InstallRoot'
if (-not ($excelKeys | Where-Object { Test-Path $_ })) {
  throw 'OfficeConnect needs the desktop version of Microsoft Excel 2016 or later. Install Office first.'
}

$packageArgs = @{
  packageName    = 'officeconnect'
  fileType       = 'exe'
  url            = 'https://clickonce.adaptiveinsights.com/officeconnect/latest/OfficeConnectSetup.exe'
  checksum       = 'ca5638c602a276f5f9db2a53cf5d5146ac81c67880db3f915aff78a126748192'
  checksumType   = 'sha256'
  silentArgs     = "/quiet /norestart /log `"$(Join-Path $env:TEMP 'officeconnect.log')`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'OfficeConnect'
}

Install-ChocolateyPackage @packageArgs
