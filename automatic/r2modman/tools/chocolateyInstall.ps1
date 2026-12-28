$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'r2modman is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'r2modman'
  fileType       = 'exe'
  url64bit       = 'https://github.com/ebkr/r2modmanPlus/releases/download/v3.2.23/r2modman-Setup-3.2.23.exe'
  checksum64     = 'e46f0678cdb18c8bb434c97f5054b48cae49c36bee90f178b7aa72512a2d2268'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'r2modman*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] ($_.DisplayVersion -replace '-', '.') } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.2.23' -and -not $env:ChocolateyForce) {
  Write-Host "r2modman $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
