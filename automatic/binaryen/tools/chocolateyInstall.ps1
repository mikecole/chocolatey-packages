$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Binaryen is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'binaryen'
  fileFullPath   = Join-Path $tools 'binaryen.tar.gz'
  url64bit       = 'https://github.com/WebAssembly/binaryen/releases/download/version_134.a/binaryen-version_134.a-x86_64-windows.tar.gz'
  checksum64     = 'ef0abc38c2ff255e767709ee8796597bfb728f3eb5715eed9041b6398ac7ed16'
  checksumType64 = 'sha256'
}

# The folder name contains the version, so remove the previous one
Get-ChildItem -LiteralPath $tools -Filter 'binaryen-version_*' | Where-Object { $_.PSIsContainer } | Remove-Item -Recurse -Force

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force

# The programs for testing Binaryen itself don't need commands
Get-ChildItem -LiteralPath $tools -Recurse | Where-Object { $_.Name -match '^(wasm-fuzz-.*|.*-unittests)\.exe$' } | ForEach-Object {
  Set-Content -LiteralPath "$($_.FullName).ignore" -Value '' -Encoding Ascii
}
