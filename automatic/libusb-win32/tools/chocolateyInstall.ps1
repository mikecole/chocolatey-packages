$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'libusb-win32'
  fileType       = 'exe'
  url            = 'https://github.com/mcuee/libusb-win32/releases/download/release_1.5.0.0/libusb-win32-devel-filter-1.5.0.0.exe'
  checksum       = 'effa11e21a80f26c71bd8929c3507bb1d3c8068b58c89a6547bad5483c70c71d'
  checksumType   = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\libusb-win32.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'LibUSB-Win32*'
}

$before = @(Get-Process install-filter-win -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
Install-ChocolateyPackage @packageArgs

# The installer opens its filter wizard at the end, also in silent mode
for ($i = 0; $i -lt 5; $i++) {
  $wizard = Get-Process install-filter-win -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin $before }
  if ($wizard) { $wizard | Stop-Process -Force; break }
  Start-Sleep -Seconds 1
}
