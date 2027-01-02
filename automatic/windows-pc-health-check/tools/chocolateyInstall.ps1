$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Windows PC Health Check for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'windows-pc-health-check'
  fileType       = 'msi'
  url64bit       = 'https://download.microsoft.com/download/b/2/9/b2965f3b-0410-4d93-995f-5bc8a5d56916/4.0/x64/WindowsPCHealthCheckSetup.msi'
  checksum64     = 'df9f81457e7fc9d670eb9a329ed55e3d7ba2de4dc4d71e7fcc246239d27bef04'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\windows-pc-health-check.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Windows PC Health Check'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '4.0.2410.23001' -and -not $env:ChocolateyForce) {
  Write-Host "Windows PC Health Check $installed is already installed."
  return
}

$folder = Join-Path $env:LOCALAPPDATA 'PCHealthCheck'
$running = @(Get-Process PCHealthCheck -ErrorAction SilentlyContinue).Id

Install-ChocolateyPackage @packageArgs

# A silent install starts the app
for ($i = 0; $i -lt 10; $i++) {
  $started = Get-Process PCHealthCheck -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin $running -and $_.Path -like "$folder\*" }
  if ($started) {
    $started | Stop-Process -Force -ErrorAction SilentlyContinue
    break
  }
  Start-Sleep -Seconds 1
}
