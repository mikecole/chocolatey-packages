$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Defold is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'defold'
  url64bit       = 'https://github.com/defold/defold/releases/download/1.14.2/Defold-x86_64-win32.zip'
  checksum64     = 'abeaa078682e42f5339866cb7b9c1567ebd4daff9c46f72dc1a3efaacd9f8cf3'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'Defold\Defold.exe'
Get-ChildItem -LiteralPath $tools -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Defold.lnk" -TargetPath $program
