$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Microsoft Copilot for 64-bit Windows only.' }
if ('ARM64' -in $env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432) { throw 'This package has Microsoft Copilot for Intel and AMD processors only, not for ARM.' }

$packageArgs = @{
  packageName    = 'microsoft-copilot'
  fileType       = 'msi'
  url64bit       = 'https://download.microsoft.com/download/e63db72c-25b4-4b7f-b847-319fa74cc370/CopilotStableEnterpriseX64.msi'
  checksum64     = '28fd634329b7414eaef7042fb12db31fa3bba5e2317a144d0a79eb3eeca128ac'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\microsoft-copilot.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Microsoft Copilot'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '159.0.4402.78' -and -not $env:ChocolateyForce) {
  Write-Host "Microsoft Copilot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
