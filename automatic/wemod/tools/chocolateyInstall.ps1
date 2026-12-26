$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'WeMod is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '12.82.0'
$installed = Get-UninstallRegistryKey -SoftwareName 'Wand' | Where-Object { $_.Publisher -eq 'WeMod' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "WeMod $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'wemod'
  fileType       = 'exe'
  url64bit       = 'https://storage-cdn.wemod.com/app/releases/stable/Wand-12.82.0.exe'
  checksum64     = 'c8f3aa226c0fecdb3a47a496462895dd833d9113570a2ecb56acbba3ac7ac827'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Wand'
}

Install-ChocolateyPackage @packageArgs
