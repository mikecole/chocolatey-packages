$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

if (-not (Get-IzPackKey) -and -not (Test-Path (Join-Path $env:ProgramFiles 'IzPack'))) {
  Write-Warning 'IzPack is already uninstalled'
  return
}

Uninstall-IzPack
