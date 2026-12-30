$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'wasm-pack is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'wasm-pack'
  fileFullPath   = Join-Path $tools 'wasm-pack.tar.gz'
  url64bit       = 'https://github.com/wasm-bindgen/wasm-pack/releases/download/v0.15.2/wasm-pack-v0.15.2-x86_64-pc-windows-msvc.tar.gz'
  checksum64     = '654ec99ea00e815f9558d470ea1170e83f5e76c95cdc87ea7aef499e38099947'
  checksumType64 = 'sha256'
}

# The folder name contains the version, so remove the previous one
Get-ChildItem -LiteralPath $tools -Filter 'wasm-pack-v*' | Where-Object { $_.PSIsContainer } | Remove-Item -Recurse -Force

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force
