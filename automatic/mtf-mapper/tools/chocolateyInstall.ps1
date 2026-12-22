$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mtf-mapper'
  fileType       = 'exe'
  url64bit       = 'https://downloads.sourceforge.net/project/mtfmapper/windows/mtfmapper-0.7.40-win64.exe'
  checksum64     = '44d7f6380777ff25e1fb646d2c42458a12d43583523a5fcf982aacfbbd39cb1b'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'MTF Mapper*'
}

Install-ChocolateyPackage @packageArgs

# The installer leaves PATH alone by default, so add shims for the command-line tools
$bin = Join-Path $env:ProgramFiles 'MTF Mapper\bin'
foreach ($tool in 'mtf_mapper', 'mtf_generate_test_chart', 'mtf_generate_rectangle') {
  $exe = Join-Path $bin "$tool.exe"
  if (-not (Test-Path $exe)) { throw "$tool.exe not found at $exe after the install" }
  Install-BinFile -Name $tool -Path $exe
}
