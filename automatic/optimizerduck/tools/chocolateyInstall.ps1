$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'optimizerDuck is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'optimizerduck'
  fileFullPath   = Join-Path $tools 'optimizerDuck.exe'
  url64bit       = 'https://github.com/itsfatduck/optimizerDuck/releases/download/v2.36.7/optimizerDuck-Windows-x64-2.36.7.exe'
  checksum64     = 'bf0d7b8ce2293af387409b66f3791ef020a9acfef024a2b73c84c0cd7928cd8e'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# An app with a window: no command, just a Start menu shortcut
New-Item "$($packageArgs.fileFullPath).ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\optimizerDuck.lnk" -TargetPath $packageArgs.fileFullPath -WorkingDirectory $tools
