$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Meta Horizon Link is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '1.115.0'
$installed = Get-UninstallRegistryKey -SoftwareName 'Meta Horizon Link' | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Meta Horizon Link $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'oculus-rift'
  fileType       = 'exe'
  url64bit       = 'https://securecdn.oculus.com/binaries/download/?id=4281594222121950'
  checksum64     = '7367aeb0e202b0a50976993fb2750e75a5215f9a0966fc8fb4e84807ba3b57f1'
  checksumType64 = 'sha256'
  silentArgs     = '--unattended'
  validExitCodes = @(0)
  softwareName   = 'Meta Horizon Link'
}

Write-Host 'The installer downloads about 850 MB, so this can take a while'
Install-ChocolateyPackage @packageArgs

if (-not (Get-UninstallRegistryKey -SoftwareName 'Meta Horizon Link')) { throw 'The installer closed without installing Meta Horizon Link' }
