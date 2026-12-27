$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Rnote is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'rnote'
  fileType       = 'exe'
  url64bit       = 'https://github.com/flxzt/rnote/releases/download/v0.14.2/rnote-win-installer-0.14.2-x86_64.exe'
  checksum64     = 'fc91a686a7cd1f85040b0d7b06343386bbda0101bcf6bec15a22bc8c31fd26cd'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'Rnote*'
}

# The installer can't replace files that are in use, and closing Rnote could lose notes that aren't saved
if (Get-Process 'rnote' -ErrorAction SilentlyContinue) { throw 'Rnote is running. Save your notes, close Rnote and try again.' }
Get-Process 'gdbus' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*\Rnote\bin\gdbus.exe' } | Stop-Process -Force -ErrorAction SilentlyContinue

Install-ChocolateyPackage @packageArgs
