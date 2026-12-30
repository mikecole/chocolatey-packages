$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'optimizerDuck is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'optimizerduck'
  fileFullPath   = Join-Path $tools 'optimizerDuck.exe'
  url64bit       = 'https://github.com/itsfatduck/optimizerDuck/releases/download/v2.30.0/optimizerDuck-Windows-x64-2.30.0.exe'
  checksum64     = '5051fcd9d0c96f9712726692ed3f2aead8f5366393cdf6e41164a537a5b08fc4'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# An app with a window: no command, just a Start menu shortcut
New-Item "$($packageArgs.fileFullPath).ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\optimizerDuck.lnk" -TargetPath $packageArgs.fileFullPath -WorkingDirectory $tools
