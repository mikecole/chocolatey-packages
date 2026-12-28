$ErrorActionPreference = 'Stop'

# The exact name, because XnView MP is a different program
$keys = @(Get-UninstallRegistryKey -SoftwareName 'XnView' | Where-Object { $_.PSChildName -eq 'XnView_is1' })

if ($keys.Count -eq 0) {
  Write-Warning 'XnView has already been uninstalled by other means.'
}
foreach ($key in $keys) {
  $packageArgs = @{
    packageName    = 'XnView'
    fileType       = 'exe'
    file           = $key.UninstallString.Trim('"')
    silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
    validExitCodes = @(0)
  }
  Uninstall-ChocolateyPackage @packageArgs
}
