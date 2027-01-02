$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has QMK Toolbox for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'qmk-toolbox'
  fileType       = 'exe'
  url64bit       = 'https://github.com/qmk/qmk_toolbox/releases/download/0.5.0/qmk_toolbox_install.exe'
  checksum64     = 'a0c73bcfee8a43cf37eaa115486974f1904edb0f82d8042c4278277cc4342c32'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'QMK Toolbox*'
}

Install-ChocolateyPackage @packageArgs
