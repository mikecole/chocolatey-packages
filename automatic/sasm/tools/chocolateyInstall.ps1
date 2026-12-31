$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'sasm'
  url           = 'https://github.com/Dman95/SASM/releases/download/v3.16.0/SASM3160.zip'
  checksum      = '864bd5ddb28bd6c023e48963534a761395191ee24e4eb0a891ea977827ab2200'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

Install-ChocolateyZipPackage @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'SASM\sasm.exe'
Get-ChildItem -LiteralPath $tools -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\SASM.lnk" -TargetPath $program
