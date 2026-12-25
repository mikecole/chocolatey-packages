$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'planningforexcel'
  fileType       = 'exe'
  url            = 'https://clickonce.adaptiveinsights.com/planning/latest/WorkdayAdaptivePlanningExcelSetup.exe'
  checksum       = '1392c7f6e7eb29997b1a71ced8e3ef42ed3838f68da5fe6a0ec26bcedf26ea03'
  checksumType   = 'sha256'
  silentArgs     = "/quiet /norestart /log `"$(Join-Path $env:TEMP 'planningforexcel.log')`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Planning for Excel'
}

Install-ChocolateyPackage @packageArgs
