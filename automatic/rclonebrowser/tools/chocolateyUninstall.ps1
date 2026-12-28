$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

# The 64-bit and the 32-bit version have their own entries
$ids = '{0AF9BF43-8D44-4AFF-AE60-6CECF1BF0D31}_is1', '{5644ED3A-6028-47C0-9796-29548EF7CEA3}_is1'
$keys = @(Get-UninstallRegistryKey -SoftwareName 'Rclone Browser*' | Where-Object { $ids -contains $_.PSChildName })

if ($keys.Count -eq 0) {
  Write-Warning 'Rclone Browser has already been uninstalled by other means.'
}
foreach ($key in $keys) {
  $packageArgs = @{
    packageName    = 'rclonebrowser'
    fileType       = 'exe'
    file           = $key.UninstallString.Trim('"')
    silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    validExitCodes = @(0)
  }
  Close-RcloneBrowser
  Uninstall-ChocolateyPackage @packageArgs
}
