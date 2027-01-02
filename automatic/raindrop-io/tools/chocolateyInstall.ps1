$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Raindrop.io for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'raindrop-io'
  fileType       = 'exe'
  url64bit       = 'https://github.com/raindropio/desktop/releases/download/v5.8.7/Raindrop.io-Setup-5.8.7.exe'
  checksum64     = '0c6572b89b1a9332fd59db190d12c4e1cac9beb77693ee8fd2adc8add155697e'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Raindrop.io'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '5.8.7' -and -not $env:ChocolateyForce) {
  Write-Host "Raindrop.io $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Raindrop.io\*" }
if ($running) {
  Write-Warning 'Closing Raindrop.io.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
