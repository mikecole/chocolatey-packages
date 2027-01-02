$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ProxyBridge is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'proxybridge'
  fileType       = 'exe'
  url64bit       = 'https://github.com/InterceptSuite/ProxyBridge/releases/download/v4.4.1_Windows/ProxyBridge-Setup-4.4.1.exe'
  checksum64     = '513150e70ab8fd86b5ca07998e038c6e7683c60852ab2b016a4baba5802916b8'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'ProxyBridge*'
}

# The installer can't replace files that are in use
$running = Get-Process ProxyBridge, ProxyBridge_CLI -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:ProgramFiles\ProxyBridge\*" }
if ($running) {
  Write-Warning 'Closing ProxyBridge.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
