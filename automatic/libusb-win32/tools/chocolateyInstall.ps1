$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'libusb-win32'
  fileType       = 'exe'
  url            = 'https://github.com/mcuee/libusb-win32/releases/download/release_1.5.0.1/libusb-win32-devel-filter-1.5.0.1.exe'
  checksum       = '1c34192a5e28e0668ce02fcd87f6cf14a251320ed9751358b9b4a73715c1b5f4'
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
