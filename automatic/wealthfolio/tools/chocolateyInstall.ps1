$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Wealthfolio is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'wealthfolio'
  fileType       = 'exe'
  url64bit       = 'https://github.com/wealthfolio/wealthfolio/releases/download/v3.14.1/Wealthfolio_3.14.1_x64-setup.exe'
  checksum64     = 'fb8de1b38a52288385968875f88c7aedc708f9b6373d186b117fe74bb815d815'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Wealthfolio'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.14.1' -and -not $env:ChocolateyForce) {
  Write-Host "Wealthfolio $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
