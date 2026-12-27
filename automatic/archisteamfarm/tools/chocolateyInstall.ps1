$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ArchiSteamFarm is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$app = Join-Path $tools 'app'

# Remove the files of the previous version
if (Test-Path -LiteralPath $app) { Remove-Item -LiteralPath $app -Recurse -Force }

$packageArgs = @{
  packageName    = 'archisteamfarm'
  url64bit       = 'https://github.com/JustArchiNET/ArchiSteamFarm/releases/download/7.0.0.12/ASF-win-x64.zip'
  checksum64     = '2f029aefd3be1df1f5442ad8b8eae119915dce6d45f0cd5c57e3f76f56c96a8f'
  checksumType64 = 'sha256'
  unzipLocation  = $app
}

Install-ChocolateyZipPackage @packageArgs

# Start it with ArchiSteamFarm.cmd, which keeps the settings in the user's own folder
$exe = Join-Path $app 'ArchiSteamFarm.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "Did not find $exe" }
New-Item "$exe.ignore" -ItemType File -Force | Out-Null
$start = Join-Path $tools 'ArchiSteamFarm.cmd'
Install-BinFile -Name 'ArchiSteamFarm' -Path $start

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\ArchiSteamFarm.lnk" -TargetPath $start -WorkingDirectory $tools -IconLocation $exe
