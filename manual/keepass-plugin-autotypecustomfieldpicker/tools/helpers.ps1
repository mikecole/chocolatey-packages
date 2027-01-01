# The folders of KeePass 2: the installed one, or else the portable ones in Chocolatey's tools folder
function Get-KeePassFolder {
  $folders = Get-UninstallRegistryKey -SoftwareName 'KeePass Password Safe 2*' | ForEach-Object { $_.InstallLocation }
  if (-not $folders) {
    $folders = Get-ChildItem (Get-ToolsLocation) -Filter 'keepass*' -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }
  }
  $folders | Where-Object { $_ -and (Test-Path (Join-Path $_ 'KeePass.exe')) } | Select-Object -Unique
}

# The same file name as in older versions of this package, so that an upgrade replaces the file
$pluginFile = 'Plugins\keepass-plugin-autotypecustomfieldpicker.plgx'
