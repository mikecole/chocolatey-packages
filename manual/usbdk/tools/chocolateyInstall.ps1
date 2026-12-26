$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'usbdk'
  fileType       = 'msi'
  url            = 'https://github.com/daynix/UsbDk/releases/download/v1.00-22/UsbDk_1.0.22_x86.msi'
  checksum       = '278c58e0d8d33eba7de51f8cbee78b09f9f3c0ee1c7aae601fd77c7ec69e28ef'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/daynix/UsbDk/releases/download/v1.00-22/UsbDk_1.0.22_x64.msi'
  checksum64     = '91f6f695e1e13c656024e6d3b55620bf08d8835ef05ee0496935ba6bb62466a5'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\usbdk.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'UsbDk Runtime Libraries'
}

Install-ChocolateyPackage @packageArgs
