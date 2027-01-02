$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Microsoft Copilot for 64-bit Windows only.' }
if ('ARM64' -in $env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432) { throw 'This package has Microsoft Copilot for Intel and AMD processors only, not for ARM.' }

$packageArgs = @{
  packageName    = 'microsoft-copilot'
  fileType       = 'msi'
  url64bit       = 'https://msedge.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/27f2d1af-8e09-4884-aa94-3a33b73c31ee/CopilotStableEnterpriseX64.msi'
  checksum64     = '28fd634329b7414eaef7042fb12db31fa3bba5e2317a144d0a79eb3eeca128ac'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\microsoft-copilot.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Copilot'
}

# The app can be newer than this package, and only Microsoft Edge Update knows its current version
$client = 'Microsoft\EdgeUpdate\Clients\{C50565E9-CCCF-44B4-BA15-5AC5C6569197}'
$installed = "HKLM:\SOFTWARE\WOW6432Node\$client", "HKLM:\SOFTWARE\$client" | ForEach-Object { (Get-ItemProperty $_ -ErrorAction SilentlyContinue).pv } |
  Where-Object { $_ -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_ } | Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '159.0.4402.78' -and -not $env:ChocolateyForce) {
  Write-Host "Microsoft Copilot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
