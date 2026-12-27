$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Blockbench is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'blockbench'
  fileType       = 'exe'
  url64bit       = 'https://github.com/JannisX11/blockbench/releases/download/v5.2.4/Blockbench_5.2.4.exe'
  checksum64     = '85c94a5255678b55596b0c60a6db89f30bbb959f3237bfd07724d27ef9129709'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Blockbench*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] ($_.DisplayVersion -replace '-', '.') } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '5.2.4' -and -not $env:ChocolateyForce) {
  Write-Host "Blockbench $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
