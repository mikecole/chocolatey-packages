$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has signal-cli for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'signal-cli'
  fileFullPath   = Join-Path $tools 'signal-cli.tar.gz'
  url64bit       = 'https://github.com/AsamK/signal-cli/releases/download/v0.14.11/signal-cli-0.14.11.tar.gz'
  checksum64     = '8653c5eb2b6ca7ba7561a198142b5534b7aa082460e4080afa2968948d969c77'
  checksumType64 = 'sha256'
}
$folder = Join-Path $tools 'signal-cli'
$unpacked = Join-Path $tools 'unpacked'

# An earlier version's files must not mix with the new ones
$folder, $unpacked | ForEach-Object { if (Test-Path -LiteralPath $_) { Remove-Item -LiteralPath $_ -Recurse -Force } }

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked | Out-Null
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $unpacked -File)
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $unpacked | Out-Null
Remove-Item -LiteralPath $tar[0].FullName -Force

# The folder in the archive has the version in its name
$content = @(Get-ChildItem -LiteralPath $unpacked -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'bin\signal-cli.bat') })
if ($content.Count -ne 1) { throw 'bin\signal-cli.bat not found in the archive' }
Move-Item -LiteralPath $content[0].FullName -Destination $folder
Remove-Item -LiteralPath $unpacked -Recurse -Force

Install-BinFile -Name 'signal-cli' -Path (Join-Path $folder 'bin\signal-cli.bat')
