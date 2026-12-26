$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

foreach ($folder in Get-KeePassFolder) {
  $target = Join-Path $folder $pluginFile
  if (Test-Path $target) { Remove-Item $target -Force }
}
if (Get-Process 'KeePass' -ErrorAction SilentlyContinue) { Write-Warning 'Restart KeePass to finish removing the plugin.' }
