$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'w64devkit'

$packageArgs = @{
  packageName    = 'w64devkit'
  url            = 'https://github.com/skeeto/w64devkit/releases/download/v2.12.1/w64devkit-x86-2.12.1.7z.exe'
  checksum       = '58deaaa79fea67fea6ee87e3af4bd10bf82d185980acb9ec2477d3bb3a81df9e'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/skeeto/w64devkit/releases/download/v2.12.1/w64devkit-x64-2.12.1.7z.exe'
  checksum64     = '4b83a2d99084cd47a63d7845cfcf6cb21423a2b941ef59f7b17d152d82e3333a'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# An earlier version's files must not mix with the new ones
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

# The download is a 7-Zip archive that could unpack itself
Install-ChocolateyZipPackage @packageArgs
$program = Join-Path $folder 'w64devkit.exe'
if (-not (Test-Path -LiteralPath $program)) { throw 'w64devkit.exe not found in the download' }

# Only w64devkit itself gets a command. It opens a window in which the other tools work
Get-ChildItem -LiteralPath $folder -Filter *.exe -Recurse | Where-Object { $_.FullName -ne $program } |
  ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\w64devkit.lnk" -TargetPath $program -WorkingDirectory '%USERPROFILE%'
