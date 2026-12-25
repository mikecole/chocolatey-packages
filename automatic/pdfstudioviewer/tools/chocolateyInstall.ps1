$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package is only for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'pdfstudioviewer'
  fileType       = 'exe'
  url64bit       = 'https://download.qoppa.com/pdfstudioviewer/PDFStudioViewer_win64.exe'
  checksum64     = 'cf82928212b80e5760b48e784128940028c5e34dc34ee41798cbd4672aecc49c'
  checksumType64 = 'sha256'
  silentArgs     = '-q'
  validExitCodes = @(0)
  softwareName   = 'PDF Studio Viewer*'
}

Install-ChocolateyPackage @packageArgs
