$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'git-cliff-*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'git-cliff'
  url            = 'https://github.com/orhun/git-cliff/releases/download/v2.14.2/git-cliff-2.14.2-i686-pc-windows-msvc.zip'
  checksum       = 'af2de7815687bff0391ed1dd83ed591c7d5e2e694bd4c2d9097199b820302efe'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/orhun/git-cliff/releases/download/v2.14.2/git-cliff-2.14.2-x86_64-pc-windows-msvc.zip'
  checksum64     = '6ece2112b3f4af462190ecbea4aeb1315fff6af415629b597f84319073c31131'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# These only make help files when git-cliff itself is built
Get-ChildItem -LiteralPath $tools -Recurse -File | Where-Object { $_.Name -in 'git-cliff-completions.exe', 'git-cliff-mangen.exe' } |
  ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
