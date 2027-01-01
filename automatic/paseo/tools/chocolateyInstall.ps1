$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Paseo is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'paseo'
  fileType       = 'exe'
  url64bit       = 'https://github.com/getpaseo/paseo/releases/download/v0.23.3/Paseo-Setup-0.23.3-x64.exe'
  checksum64     = '7d597ca31adcc80a251f6d4aea7741912228c5a50269c97390b762b0bb5e2688'
  checksumType64 = 'sha256'
  silentArgs     = '/currentuser /S'
  validExitCodes = @(0)
  softwareName   = 'Paseo*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.23.3' -and -not $env:ChocolateyForce) {
  Write-Host "Paseo $installed is already installed."
  return
}

# The app starts a second program in the background, which would keep its files in use
$running = Get-Process Paseo -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\*" }
if ($running) {
  Write-Warning 'Closing Paseo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
