$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'CAVA is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'cava'
  fileType       = 'msi'
  url64bit       = 'https://github.com/karlstav/cava/releases/download/1.0.0/cava_win_x64_install.msi'
  checksum64     = 'fe0f95cf88573a4369baa3b85c4efe28aff6a5b6c75bb0f140ccf5c655544dab'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\cava.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'cava'
}

# A running cava keeps its program file in use
$running = Get-Process cava -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\cava\*" }
if ($running) {
  Write-Warning 'Closing CAVA.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
