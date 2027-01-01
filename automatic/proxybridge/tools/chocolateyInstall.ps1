$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ProxyBridge is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'proxybridge'
  fileType       = 'exe'
  url64bit       = 'https://github.com/InterceptSuite/ProxyBridge/releases/download/v4.4.0_Windows/ProxyBridge-Setup-4.4.0.exe'
  checksum64     = '9215b580de4e98e8d28c88273137aa642cda05a23eab5ff9fa7c3cf500d24a5a'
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
