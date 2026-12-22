$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'gerbv'
  fileType       = 'exe'
  url64bit       = 'https://github.com/gerbv/gerbv/releases/download/v2.13.0/gerbv-2.13.0-win64.exe'
  checksum64     = '2bafa388c485a9bcecef40e8537cd90287e626f29ce20502ab472faf3cd349fb'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Gerbv*'
}

Install-ChocolateyPackage @packageArgs

# The installer only adds a shortcut to its uninstaller, so add one for Gerbv itself
$exe = Join-Path $env:ProgramFiles 'gerbv\bin\gerbv.exe'
if (-not (Test-Path $exe)) { throw "gerbv.exe not found at $exe after the install" }
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Gerbv.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe
