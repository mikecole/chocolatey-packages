$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the services that were set up with this copy of QuestDB
Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$tools\*" } | ForEach-Object {
  Write-Host "Removing the service $($_.Name)"
  if ($_.State -ne 'Stopped') { Stop-Service -Name $_.Name -Force }
  & "$env:SystemRoot\System32\sc.exe" delete $_.Name | Out-Null
}
