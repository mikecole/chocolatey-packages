$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This version of QuestDB is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'questdb'
  fileFullPath   = Join-Path $tools 'questdb.tar.gz'
  url64bit       = 'https://github.com/questdb/questdb/releases/download/10.4.0/questdb-10.4.0-rt-windows-x86-64.tar.gz'
  checksum64     = 'a96581871d8fcc5a5e0b3addbb33a2a3f980b6b73ad05b3caeca864e139553d6'
  checksumType64 = 'sha256'
}

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force

# Use the same folder for all versions, because a Windows service has the path of the program
$folder = Join-Path $tools 'questdb'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
$unpacked = @(Get-ChildItem -LiteralPath $tools -Directory -Filter 'questdb-*')
if ($unpacked.Count -ne 1) { throw 'The download has unexpected contents' }
Move-Item -LiteralPath $unpacked[0].FullName -Destination $folder

# Only add QuestDB to the command line, and not the programs of its Java
Get-ChildItem -LiteralPath $folder -Filter '*.exe' -Recurse | Where-Object { $_.Name -ne 'questdb.exe' } |
  ForEach-Object { New-Item -ItemType File -Path "$($_.FullName).ignore" -Force | Out-Null }

# An upgrade stops the services that were set up with this copy of QuestDB, so start them again
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" -and $_.StartMode -eq 'Auto' -and $_.State -eq 'Stopped' } | ForEach-Object {
  Write-Host "Starting the service $($_.Name)"
  Start-Service -Name $_.Name -ErrorAction Continue
}
