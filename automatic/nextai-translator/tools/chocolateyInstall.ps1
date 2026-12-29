$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'NextAI Translator is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'nextai-translator'
  fileType       = 'exe'
  url64bit       = 'https://github.com/nextai-translator/nextai-translator/releases/download/v0.6.87/NextAI.Translator_0.6.87_x64-setup.exe'
  checksum64     = '2f18f7039825c6798629744146ba5fc3dbe6326ff4123ee51b70db60d213767b'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'NextAI Translator'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.6.87' -and -not $env:ChocolateyForce) {
  Write-Host "NextAI Translator $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
