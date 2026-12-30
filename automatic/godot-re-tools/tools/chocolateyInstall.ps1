$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Godot RE Tools is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'godot-re-tools'
  url64bit       = 'https://github.com/GDRETools/gdsdecomp/releases/download/v2.7.4/GDRE_tools-v2.7.4-windows.zip'
  checksum64     = 'af24c563eee501effb194d83595de64696c32547b2246034dbfb891a24bfa0ad'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The command is gdre_tools.cmd, because it waits until the program is done
Set-Content -LiteralPath (Join-Path $tools 'gdre_tools.exe.ignore') -Value '' -Encoding Ascii

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Godot RE Tools.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath (Join-Path $tools 'gdre_tools.exe') -WorkingDirectory '%USERPROFILE%' -Description 'Recovers projects from Godot games'

Install-BinFile -Name 'gdre_tools' -Path (Join-Path $tools 'gdre_tools.cmd')
