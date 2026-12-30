$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"

# First, because the wikijs command can't be removed while it runs
Stop-WikiJs
Uninstall-BinFile -Name 'wikijs' -Path (Join-Path $toolsDir 'wikijs.cmd')

# Remove the configuration only if it was never changed
$default = "$appDir\config.default.yml"
if ((Test-Path $config) -and (Test-Path $default) -and (Get-FileHash $config).Hash -eq (Get-FileHash $default).Hash) { Remove-Item $config -Force }
if (Test-Path $appDir) { Remove-Item $appDir -Recurse -Force }

if (Test-Path $dataDir) {
  if (Get-ChildItem $dataDir -Force) { Write-Warning "Kept your configuration and files in $dataDir. The wiki itself is still in the PostgreSQL database." }
  else { Remove-Item $dataDir -Force }
}
