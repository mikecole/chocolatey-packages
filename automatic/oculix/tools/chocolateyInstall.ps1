$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86 -eq 'true') { throw 'OculiX needs 64-bit Windows and 64-bit Java' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$jar = Join-Path $toolsDir 'oculixide.jar'

$packageArgs = @{
  packageName    = 'oculix'
  fileFullPath   = $jar
  url64bit       = 'https://github.com/oculix-org/Oculix/releases/download/v4.0.0/oculixide-4.0.0-windows.jar'
  checksum64     = '7eda19dff0e14ce462b535b788a7b48afda2ca163f33307579541706dab6cd0e'
  checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'oculix' -Path (Join-Path $toolsDir 'oculix.cmd')

# The folder of Java changes with each Java update, so let Windows find javaw.exe in the PATH when the shortcut is opened.
# OculiX saves a cache in the folder where it starts, so start it in the profile of the user. Window style 7 is minimized.
$shortcutArgs = @{
  shortcutFilePath = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OculiX.lnk'
  targetPath       = Join-Path $env:SystemRoot 'System32\cmd.exe'
  arguments        = "/c cd /d `"%USERPROFILE%`" & start `"`" javaw.exe -jar `"$jar`""
  iconLocation     = Join-Path $toolsDir 'oculix.ico'
  windowStyle      = 7
}
Install-ChocolateyShortcut @shortcutArgs
