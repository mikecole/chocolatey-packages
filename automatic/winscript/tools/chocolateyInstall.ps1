$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'WinScript is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'winscript'
  fileType       = 'exe'
  url64bit       = 'https://github.com/flick9000/winscript/releases/download/v3.2.0/winscript-installer.exe'
  checksum64     = '94bfb93b8078583b2133511571670f3e064f6f6f91c30c411c19e5716a856387'
  checksumType64 = 'sha256'
  silentArgs     = '/S /AllUsers'
  validExitCodes = @(0)
  softwareName   = 'WinScript'
}

Install-ChocolateyPackage @packageArgs
