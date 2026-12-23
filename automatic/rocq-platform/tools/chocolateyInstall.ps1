$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$pp = Get-PackageParameters

# Rocq can't be in a path with spaces, so not in Program Files. The installer's own default is also in C:\.
$installDir = Join-Path "$env:SystemDrive\" 'Rocq-Platform-2026.07.0'

$packageArgs = @{
  packageName    = 'rocq-platform'
  fileType       = 'exe'
  url64bit       = 'https://github.com/rocq-prover/platform/releases/download/2026.07.0/signed_Rocq-Platform-release-2026.07.0-version.9.1-Windows-x86_64.exe'
  checksum64     = '88e0c12d25762ab64325dbfff209416820bb46e01b92a51fe7b60a914eb8be68'
  checksumType64 = 'sha256'
  silentArgs     = "/S /D=$installDir"   # /D must be last, and unquoted
  validExitCodes = @(0)
  softwareName   = 'Rocq-Platform*'
}

Install-ChocolateyPackage @packageArgs
if (-not (Test-Path (Join-Path $installDir 'bin\rocq.exe'))) { throw "rocq.exe not found in $installDir after the install" }

# For the uninstall script
Set-Content (Join-Path $toolsDir 'install-dir.txt') $installDir -Encoding UTF8

# CompCert isn't open source. The installer leaves it out unless the user picks it and accepts its
# license, but a silent install adds it without asking, so take it out again.
if (-not $pp.CompCert) {
  foreach ($item in 'lib\coq\user-contrib\compcert', 'lib\compcert', 'share\compcert.ini', 'bin\ccomp.exe', 'bin\clightgen.exe') {
    $path = Join-Path $installDir $item
    if (Test-Path $path) { Remove-Item $path -Recurse -Force }
  }
  Write-Host 'CompCert was left out, because it is not open source. See the package description to include it.'
}
