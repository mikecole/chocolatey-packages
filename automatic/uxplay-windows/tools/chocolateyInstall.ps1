$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'uxplay-windows is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'uxplay-windows'
  fileType       = 'msi'
  url64bit       = 'https://github.com/leapbtw/uxplay-windows/releases/download/2.0.0.1736/uxplaywindows-installer.msi'
  checksum64     = 'd499873a18403e7594ca5e780cc0833cfa58d6e3a794fa1d360f41be3eb78077'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\uxplay-windows.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'uxplay-windows'
}

# The app installs a Bonjour service from its own folder. Leave one from another program alone.
$service = Get-CimInstance Win32_Service -Filter "Name='Bonjour Service'" | Where-Object { $_.PathName -like '*\uxplay-windows\mDNSResponder.exe*' }
if ($service) { Stop-Service -Name 'Bonjour Service' -Force }

# A running app keeps its files in use
$running = Get-Process uxplay-windows, mDNSResponder, uxplay-bluetooth-beacon -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:ProgramFiles\uxplay-windows\*" }
if ($running) {
  Write-Warning 'Closing uxplay-windows.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs

if ($service) { Start-Service -Name 'Bonjour Service' }
