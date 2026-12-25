$ErrorActionPreference = 'Stop'

$serviceName = 'fluentdwinsvc'

$packageArgs = @{
  packageName    = 'fluent-package'
  fileType       = 'msi'
  url64bit       = 'https://fluentd.cdn.cncf.io/lts/6/windows/fluent-package-6.0.6-x64.msi'
  checksum64     = 'bb4726ee736a41ebee79b69e66a717b88e5ddd3bed5ad98775ae1c5f35ae37b0'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$(Join-Path $env:TEMP 'fluent-package.MsiInstall.log')`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Fluent Package v*'
}

if (Get-OSArchitectureWidth -Compare 32) { throw 'Fluent Package needs 64-bit Windows' }

# An upgrade replaces the service. Windows normally starts it again, but that isn't certain.
$service = Get-Service $serviceName -ErrorAction SilentlyContinue
$wasRunning = $service -and $service.Status -eq 'Running'

Install-ChocolateyPackage @packageArgs

if ($wasRunning -and (Get-Service $serviceName).Status -ne 'Running') {
  try {
    Start-Service $serviceName
    Write-Host "Started the $serviceName service again"
  } catch {
    Write-Warning "The $serviceName service was running before the upgrade but could not be started again: $_"
  }
}
