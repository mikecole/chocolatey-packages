$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')
$pp = Get-PackageParameters

if (-not (Test-Distro)) {
  Write-Host "There is no WSL distribution named $distro to remove"
  return
}

# Unregistering deletes the distribution's disk with everything the user has in it, so only when asked
if (-not $pp.RemoveDistro) {
  Write-Warning "The $distro distribution and your files in it were kept. To delete them for good, run: wsl --unregister $distro"
  return
}

& (Get-WslExe) --unregister $distro
if ($LASTEXITCODE -ne 0) { throw "WSL could not remove $distro (wsl.exe exit code $LASTEXITCODE)" }
