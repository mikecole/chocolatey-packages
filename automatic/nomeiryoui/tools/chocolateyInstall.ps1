$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'nomeiryoui'
  url           = 'https://github.com/Tatsu-syo/noMeiryoUI/releases/download/TAG-3.5.2.1/noMeiryoUI3.5.2.zip'
  checksum      = '55fbe31e8d7e30c3831491aee92afa49afbed1173ea0b03494fb6669533e9828'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

Install-ChocolateyZipPackage @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'noMeiryoUI.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\No!! MeiryoUI.lnk" -TargetPath $program
