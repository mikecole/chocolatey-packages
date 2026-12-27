$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'KoboldCpp is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'koboldcpp'
  fileFullPath   = Join-Path $tools 'koboldcpp.exe'
  url64bit       = 'https://github.com/LostRuins/koboldcpp/releases/download/v1.127.1/koboldcpp.exe'
  checksum64     = 'afd5779f375cc2f8dc2b45506d16006596baf66e6e801fa7519e617fc9c61a5e'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\KoboldCpp.lnk" -TargetPath $packageArgs.fileFullPath -WorkingDirectory '%USERPROFILE%'
