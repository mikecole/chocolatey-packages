$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

if (Test-Distro) {
  Write-Warning "You already have a WSL distribution named $distro, so it was left as it is. Update it from inside, with nixos-rebuild."
  return
}

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  throw 'This package only has the x86-64 build of NixOS-WSL. For ARM64, see https://github.com/nix-community/NixOS-WSL/releases'
}

# --install --from-file needs WSL 2.4.4. Versions that come with Windows itself don't know --version.
$minimum = [version] '2.4.4'
$wsl = Get-WslExe
$installed = $null
if ($wsl) {
  $output = (& $wsl --version | Out-String)
  if ($LASTEXITCODE -eq 0 -and $output -match '\d+\.\d+\.\d+') { $installed = [version] $Matches[0] }
}
if (-not $installed -or $installed -lt $minimum) {
  $found = if ($installed) { "version $installed" } else { 'none' }
  throw "NixOS-WSL needs WSL $minimum or later (found: $found). Run 'wsl --install --no-distribution' or 'wsl --update', restart Windows, then try again."
}

$downloadDir = Join-Path $toolsDir 'download'
$packageArgs = @{
  packageName    = 'nixos-wsl'
  fileFullPath   = Join-Path $downloadDir 'nixos.wsl'
  url64bit       = 'https://github.com/nix-community/NixOS-WSL/releases/download/2611.7.3/nixos.wsl'
  checksum64     = 'f82eb19021d8c5811a485691a41285565f3e901a7446ba4696d79492e86e72c9'
  checksumType64 = 'sha256'
}

try {
  New-Item $downloadDir -ItemType Directory -Force | Out-Null
  Get-ChocolateyWebFile @packageArgs

  & $wsl --install --from-file $packageArgs.fileFullPath --name $distro --no-launch
  if ($LASTEXITCODE -ne 0) { throw "WSL could not install $distro (wsl.exe exit code $LASTEXITCODE). See the message above; WSL may need a Windows restart, or virtualization turned on." }
} finally {
  if (Test-Path $downloadDir) { Remove-Item $downloadDir -Recurse -Force }
}
if (-not (Test-Distro)) { throw "WSL reported success, but $distro is not registered." }

Write-Host "Start NixOS with: wsl -d $distro"
