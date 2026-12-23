$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# One archive with a 32-bit and a 64-bit program
$packageArgs = @{
  packageName   = 'integerscaler'
  unzipLocation = $toolsDir
  url           = 'https://dl.tanalin.com/projects/integer-scaler/IntegerScaler-2.21.7z'
  checksum      = 'f13b44b0efeac642508d893ac0e096c26813d41442411914f2a00e0967d28f71'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# A tray app: no shims, just a Start menu shortcut to the right one
Get-ChildItem $toolsDir -Filter 'IntegerScaler_*.exe' | ForEach-Object { New-Item "$($_.FullName).ignore" -Type File -Force | Out-Null }
$exe = Join-Path $toolsDir "IntegerScaler_$(if ([Environment]::Is64BitOperatingSystem -and -not $env:ChocolateyForceX86) { 64 } else { 32 })bit.exe"
if (-not (Test-Path $exe)) { throw "$exe not found in the archive" }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'IntegerScaler.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
