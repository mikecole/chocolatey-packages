$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

# The checksums on Hexcore's releases page don't match its files, so these are the files' own. The files have
# Hexcore's digital signature, which update.ps1 checks.
$version    = '1.2.11'
$url        = 'https://www.hexcore.xyz/occ/win32/ia32/ObinsKit_1.2.11_ia32.exe'
$checksum   = '2c261af5b86c0c76698eeba7406ec074fe1ad86e77fd813c88be25b39697f33d'
$url64      = 'https://www.hexcore.xyz/occ/win32/x64/ObinsKit_1.2.11_x64.exe'
$checksum64 = '1f628d002c9719d6001ea7a91cc576a6dadac04649ec475601d85970c6660982'

# The download takes long, so don't repeat it for a version that is there already
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'ObinsKit*'
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] $version -and -not $env:ChocolateyForce) {
  Write-Host "ObinsKit $installed is already installed."
  return
}

if ((Get-OSArchitectureWidth) -eq 64 -and -not $env:ChocolateyForceX86) { $url = $url64; $checksum = $checksum64 }

# Where Chocolatey keeps its own downloads too, so that a reinstall doesn't need a new one
$folder = Join-Path $env:TEMP "obinskit\$version"
New-Item $folder -ItemType Directory -Force | Out-Null
$installer = Join-Path $folder ($url -split '/')[-1]

Write-Host "Downloading $url"
Write-Host 'Hexcore''s server is slow: this can take 30 minutes or more. If it fails, run the command again to continue where it stopped.'
Save-SlowDownload $url $installer
try { Get-ChecksumValid -File $installer -Checksum $checksum -ChecksumType 'sha256' }
catch {
  # Otherwise the next try would only add to a wrong file
  Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
  throw
}

Install-ChocolateyInstallPackage -PackageName 'obinskit' -FileType 'exe' -SilentArgs '/allusers /S' -File $installer -ValidExitCodes @(0)
