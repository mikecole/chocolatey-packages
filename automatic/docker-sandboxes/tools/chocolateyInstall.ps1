$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Docker Sandboxes is only available for 64-bit Windows.' }
# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) { throw 'Docker Sandboxes for Windows needs an Intel or AMD processor.' }
# The installer has the same limit, but doesn't show the reason in silent mode
if ([int] (Get-CimInstance Win32_OperatingSystem).BuildNumber -lt 19045) { throw 'Docker Sandboxes needs Windows 10 22H2 (build 19045) or later.' }

$packageArgs = @{
  packageName    = 'docker-sandboxes'
  fileType       = 'msi'
  url64bit       = 'https://github.com/docker/sbx-releases/releases/download/v0.57.0/DockerSandboxesMachine.msi'
  checksum64     = '6d24bb709e81ee25332a22c7e97bb0725f60f724fbfef817bb10c921f406e986'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\docker-sandboxes.$env:ChocolateyPackageVersion.MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Docker Sandboxes (Machine)'
}

Install-ChocolateyPackage @packageArgs

if (Test-Path "$env:LOCALAPPDATA\DockerSandboxes\bin\sbx.exe") {
  Write-Warning 'Docker Sandboxes is also installed for your user account only. Uninstall "Docker Sandboxes" in the Windows settings, and keep "Docker Sandboxes (Machine)".'
}
