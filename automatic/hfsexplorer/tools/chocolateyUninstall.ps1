$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$keys = Get-HFSExplorerKey
if (-not $keys) { Write-Warning 'HFSExplorer is already uninstalled' }
foreach ($key in $keys) { Uninstall-HFSExplorer $key }
