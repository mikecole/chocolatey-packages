$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'diskext'
  unzipLocation = $toolsDir
  url           = 'https://download.sysinternals.com/files/DiskExt.zip'
  checksum      = 'b201c8424aecb60d7aab6079e86acad550d9d21e7833861995b0c1faca9ada39'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# These are for ARM64, so they don't get a command
Get-ChildItem -Path $toolsDir -Filter '*64a.exe' | ForEach-Object { Set-Content -Path "$($_.FullName).ignore" -Value '' }

# Accept the license for this user. Without this, the first run waits for an answer in a window.
foreach ($name in 'DiskExt') {
  $key = "HKCU:\Software\Sysinternals\$name"
  if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
  Set-ItemProperty -Path $key -Name 'EulaAccepted' -Value 1
}
