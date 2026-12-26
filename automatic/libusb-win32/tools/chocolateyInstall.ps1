$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'libusb-win32'
  fileType       = 'exe'
  url            = 'https://github.com/mcuee/libusb-win32/releases/download/release_1.4.0.2/libusb-win32-devel-filter-1.4.0.2.exe'
  checksum       = 'f07ecc81cd75094efd4a097c1549ff63b5fabe6eaf57e8b970000be5a18bf86d'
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
