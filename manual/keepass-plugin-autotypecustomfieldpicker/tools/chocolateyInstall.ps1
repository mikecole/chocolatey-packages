$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

[array] $folders = Get-KeePassFolder
if (-not $folders) { throw 'KeePass 2 was not found.' }

foreach ($folder in $folders) {
  $target = Join-Path $folder $pluginFile
  New-Item (Split-Path -Parent $target) -ItemType Directory -Force | Out-Null
  Copy-Item (Join-Path $toolsDir 'AutoTypeCustomFieldPicker.plgx') $target -Force
  Write-Host "Installed the plugin to $target"
}
if (Get-Process 'KeePass' -ErrorAction SilentlyContinue) { Write-Warning 'Restart KeePass to load the plugin.' }
