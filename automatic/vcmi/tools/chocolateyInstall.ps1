$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'vcmi'
  fileType       = 'exe'
  url            = 'https://github.com/vcmi/vcmi/releases/download/1.8.1/VCMI-Windows-x86.exe'
  checksum       = '2136cb57965dd49870bbb8c2284f9560e7732a87bc62719f134f96019385ac66'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/vcmi/vcmi/releases/download/1.8.1/VCMI-Windows-x64.exe'
  checksum64     = 'f4ff12fcae445935123c25465c04f43faa486e0e199df4ce9e7c44830a79447f'
  checksumType64 = 'sha256'
  # Without a desktop shortcut. The Start menu has one
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS /LANG=english /MERGETASKS="!desktop"'
  validExitCodes = @(0)
  softwareName   = 'VCMI*'
}

Install-ChocolateyPackage @packageArgs
