$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$packageArgs = @{
  packageName   = 'misans'
  unzipLocation = Join-Path $toolsDir 'unpacked'
  url           = 'https://hyperos.mi.com/font-download/MiSans.zip'
  checksum      = 'b6aa1fc827035922612df8edf36e5609bca1c5441e25cd57572204569b7b81d9'
  checksumType  = 'sha256'
}
if (Test-Path $packageArgs.unzipLocation) { Remove-Item $packageArgs.unzipLocation -Recurse -Force }
Install-ChocolateyZipPackage @packageArgs

# The archive also has the fonts in formats for websites, and as one variable font
$fonts = @(Get-ChildItem (Join-Path $packageArgs.unzipLocation 'MiSans\ttf') -Filter 'MiSans-*.ttf')
if ($fonts.Count -eq 0) { throw 'No fonts found in the archive' }

Remove-MiSans
foreach ($font in $fonts) {
  $target = Join-Path $fontsFolder $font.Name
  Copy-Item $font.FullName $target
  Set-ItemProperty $fontsKey -Name "$($font.BaseName) (TrueType)" -Value $font.Name
  [MiSansPackage.Fonts]::AddFontResource($target) | Out-Null
}
Send-FontChange
Write-Host "Installed $($fonts.Count) fonts"

Remove-Item $packageArgs.unzipLocation -Recurse -Force
