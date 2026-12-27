$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Wasmer is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'wasmer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/wasmerio/wasmer/releases/download/v7.6.0/wasmer-windows.exe'
  checksum64     = 'f0f71dd4da7a59b3249dea14ceec3e1081ac4b629350b0d259d9696a31eac5b6'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Wasmer*'
}

# The installer can't replace files that are in use
$folder = Join-Path ${env:ProgramFiles(x86)} 'Wasmer'
$running = Get-Process wasmer, wasmer-headless -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping Wasmer.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
