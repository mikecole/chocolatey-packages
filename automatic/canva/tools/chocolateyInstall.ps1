$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'canva'
  fileType       = 'exe'
  url            = 'https://desktop-release.canva.com/Canva%20Setup%201.130.0.exe'
  checksum       = '941818520255dd6b695b54d951d622a22c07d008be0ec2a0f47c7a3bcfa5b65a7f04f758105fc28b15faa03271592db1e882a87e9e1391a5103cef0c989ee2ef'
  checksumType   = 'sha512'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Canva*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName | Where-Object { $_.DisplayName -match '^Canva( \d|$)' }
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.130.0' -and -not $env:ChocolateyForce) {
  Write-Host "Canva $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
