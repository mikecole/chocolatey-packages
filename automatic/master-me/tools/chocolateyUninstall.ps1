$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$targets = Get-MasterMeTargets
foreach ($name in $targets.Keys) {
  $dest = Join-Path $targets[$name] $name
  if (Test-Path $dest) {
    Remove-Item $dest -Recurse -Force
    Write-Host "Removed $dest"
  }
}
