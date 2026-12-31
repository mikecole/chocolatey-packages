$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'X-AnyLabeling is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'x-anylabeling'
  fileType       = 'exe'
  url64bit       = 'https://github.com/CVHub520/X-AnyLabeling/releases/download/v4.3.5/X-AnyLabeling-v4.3.5-Windows-CPU-Setup.exe'
  checksum64     = 'f073a5c1e10ca8b05fc6d684b1ee15d1f8369114083c34a98496609f839c12f3'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'X-AnyLabeling*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '4.3.5' -and -not $env:ChocolateyForce) {
  Write-Host "X-AnyLabeling $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process X-AnyLabeling -ErrorAction SilentlyContinue
if ($running) {
  Write-Warning 'Closing X-AnyLabeling.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
