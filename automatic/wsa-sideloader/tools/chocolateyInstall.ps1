$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'WSA Sideloader is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'wsa-sideloader'
  fileType       = 'exe'
  url64bit       = 'https://github.com/infinitepower18/WSA-Sideloader/releases/download/v1.4.10/WSASideloader_1.4.10_x64.exe'
  checksum64     = '701bd4f07b3f840c01fcb0f26d45df6bb25dcf907d3cbf4f22e1b9bf6b3037aa'
  checksumType64 = 'sha256'
  silentArgs     = '/ALLUSERS /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'WSA Sideloader*'
}

# The app and its copy of adb keep their files in use
$running = Get-Process WSASideloader, adb -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:ProgramFiles\WSA Sideloader\*" }
if ($running) {
  Write-Warning 'Closing WSA Sideloader.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
