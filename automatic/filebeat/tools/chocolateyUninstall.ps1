$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$service = Get-CimInstance Win32_Service -Filter "Name = 'filebeat'"
if ($service -and $service.PathName -like "*$tools\filebeat.exe*") {
  & (Join-Path $tools 'uninstall-service-filebeat.ps1') | Out-String | Write-Verbose
}

# chocolateyBeforeModify.ps1 has saved your settings, so nothing has to stay in the package folder
$settings = Join-Path $env:ProgramFiles 'Filebeat-Data\Settings'
Remove-Item -LiteralPath (Join-Path $settings 'service-was-running') -Force -ErrorAction SilentlyContinue
if ((Test-Path -LiteralPath $settings) -and -not (Get-ChildItem -LiteralPath $settings -Force)) { Remove-Item -LiteralPath $settings -Force }
Get-ChildItem -LiteralPath $tools -Force | Where-Object { $_.Name -notlike 'chocolatey*.ps1' } | Remove-Item -Recurse -Force
Get-ChildItem -LiteralPath (Split-Path -Parent $tools) -Filter '*.txt' -File | Remove-Item -Force
Remove-Item -LiteralPath (Join-Path (Split-Path -Parent $tools) 'filebeat.default.yml') -Force -ErrorAction SilentlyContinue
