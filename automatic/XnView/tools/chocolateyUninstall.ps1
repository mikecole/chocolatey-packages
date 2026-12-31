$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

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
  Close-XnView
  Uninstall-ChocolateyPackage @packageArgs
}

# The uninstaller empties its file types, but leaves their keys behind. One that still opens a program has a
# value in a subkey, so it stays.
if ($keys.Count) {
  New-Item 'HKLM:\Software\Classes\XnView.inuse\shell\open\command' -Force -Value 'C:\other\xnview.exe' | Out-Null
  $classes = 'HKLM:\Software\Classes'
  foreach ($type in @(Get-Item -Path "$classes\XnView.*", "$classes\Applications\xnview.exe" -ErrorAction SilentlyContinue)) {
    $used = Get-ChildItem -LiteralPath $type.PSPath -Recurse | Where-Object { $_.ValueCount -gt 0 }
    if (-not $used) { Remove-Item -LiteralPath $type.PSPath -Recurse -Force }
  }
}
