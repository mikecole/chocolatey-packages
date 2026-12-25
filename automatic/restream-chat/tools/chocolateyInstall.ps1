$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Restream Chat is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '2.8.2'
$installed = Get-UninstallRegistryKey -SoftwareName 'Restream Chat*' | Where-Object { $_.UninstallString -match '\\Uninstall Restream Chat\.exe' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Restream Chat $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'restream-chat'
  fileType       = 'exe'
  url64bit       = 'https://s3.eu-central-1.amazonaws.com/restream-chat-client/Restream%20Chat%20Setup%202.8.2.exe'
  checksum64     = '0d749c36cc1ee58c4bab85d146297c44e5ced25fbc1cd8128c8f39ab60c026ec'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Restream Chat*'
}

Install-ChocolateyPackage @packageArgs
