$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

$packageArgs = @{
  packageName    = 'gkrellm'
  fileType       = 'exe'
  url64bit       = 'https://www.srcbox.net/projects/gkrellm/downloads/2.5.1/gkrellm-2.5.1-win64-setup.exe'
  checksum64     = 'dba0860ff607adf8d1e5042094d168123974e7aa4f189ccfcc06cf39fe648d25'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'GKrellM*'
}

# If GKrellM is already there, its installer opens the old version's uninstaller, even in a silent install,
# and waits for clicks. So uninstall the old version first. Settings are kept, because they are in the user's profile.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'GKrellM*'
if ($keys.Count -eq 1) {
  Write-Host 'Uninstalling the current version of GKrellM first'
  Uninstall-GKrellM $keys[0]
}

Install-ChocolateyPackage @packageArgs
