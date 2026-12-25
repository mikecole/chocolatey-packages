$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

# Leave the control alone if another program registered its own copy
if ((Get-RegisteredOcx) -eq $ocx) {
  Start-ChocolateyProcessAsAdmin -ExeToRun $regsvr32 -Statements "/u /s `"$ocx`"" | Out-Null
}

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'pcANYWHERE Hosts Scanner.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
