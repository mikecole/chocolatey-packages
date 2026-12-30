$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'allure'
  url           = 'https://github.com/allure-framework/allure2/releases/download/2.46.2/allure-2.46.2.zip'
  checksum      = '43da085ce226c239c886d2818e4eec7be2a9a09ac0f3f42a6b092cdb27be696e'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

# Remove the previous version, because its files can have other names
Get-ChildItem -LiteralPath $tools -Directory -Filter 'allure-*' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs

$program = @(Get-ChildItem -LiteralPath $tools -Recurse -Filter 'allure.bat')
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
Install-BinFile -Name 'allure' -Path $program[0].FullName
