$ErrorActionPreference = 'Stop'

$url64bit   = 'https://strokesplus.net/StrokesPlus.net_Setup_0.5.8.0.exe'
$checksum64 = '1c9b96d960d1d5f4746df9f3c4fc54dd945df1582f40bf2e483b8bb8e624d4c0'

# Chocolatey's own download asks for compression. This site then sends the file gzipped with the gzipped
# size, and Chocolatey stops because the size of the unpacked file is different. WebClient doesn't ask for it.
$folder = Join-Path $env:TEMP "chocolatey\$env:ChocolateyPackageName\$env:ChocolateyPackageVersion"
New-Item $folder -ItemType Directory -Force | Out-Null
$installer = Join-Path $folder ([IO.Path]::GetFileName($url64bit))

Write-Host "Downloading $url64bit"
$client = New-Object System.Net.WebClient
try { $client.DownloadFile($url64bit, $installer) } finally { $client.Dispose() }
Get-ChecksumValid -File $installer -Checksum $checksum64 -ChecksumType 'sha256' -OriginalUrl $url64bit

$packageArgs = @{
  packageName    = 'strokesplus.net'
  fileType       = 'exe'
  file64         = $installer
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
}

$wasRunning = [bool] (Get-Process 'StrokesPlus.net' -ErrorAction SilentlyContinue)
Install-ChocolateyInstallPackage @packageArgs

# The installer always starts the app, also when silent. Close it again, unless it was running before.
if (-not $wasRunning) {
  for ($i = 0; $i -lt 10 -and -not (Get-Process 'StrokesPlus.net' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
  Get-Process 'StrokesPlus.net' -ErrorAction SilentlyContinue | Stop-Process -Force
}
