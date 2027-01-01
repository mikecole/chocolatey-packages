$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'movefile'
  unzipLocation = $toolsDir
  url           = 'https://download.sysinternals.com/files/pendmoves.zip'
  checksum      = '377c0a8efbf39a78add4a9fe421ae140400b1a0a1e7f7f447793c690001410a3'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# These are for ARM64, so they don't get a command
Get-ChildItem -Path $toolsDir -Filter '*64a.exe' | ForEach-Object { Set-Content -Path "$($_.FullName).ignore" -Value '' }

# Accept the license for this user. Without this, the first run waits for an answer in a window.
foreach ($name in 'Movefile', 'PendMove') {
  $key = "HKCU:\Software\Sysinternals\$name"
  if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
  Set-ItemProperty -Path $key -Name 'EulaAccepted' -Value 1
}
