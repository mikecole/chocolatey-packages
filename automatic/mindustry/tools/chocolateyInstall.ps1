$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Mindustry is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$jar = Join-Path $tools 'Mindustry.jar'

$packageArgs = @{
  packageName    = 'mindustry'
  fileFullPath   = $jar
  url64bit       = 'https://github.com/Anuken/Mindustry/releases/download/v160.9/Mindustry.jar'
  checksum64     = '6ba1e7d9464d212eba7b1aa1808a1812b9924c0be766faa4a54a2f1511fb31a1'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# The folder of Java changes with each Java update, so let Windows find javaw.exe in the PATH when the shortcut is opened.
# Window style 7 is minimized.
$shortcutArgs = @{
  shortcutFilePath = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Mindustry.lnk'
  targetPath       = Join-Path $env:SystemRoot 'System32\cmd.exe'
  arguments        = "/c start `"`" javaw.exe -jar `"$jar`""
  workingDirectory = $tools
  iconLocation     = Join-Path $tools 'mindustry.ico'
  windowStyle      = 7
}
Install-ChocolateyShortcut @shortcutArgs
