$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$keys = Get-OrangeKey
if (-not $keys) {
  Write-Warning 'Orange is already uninstalled, or another user installed it'
  return
}

foreach ($key in $keys) { Uninstall-Orange $key }
