$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$settings = Join-Path $env:ProgramFiles 'Filebeat-Data\Settings'

# Stop the service, and remember that it was running. The service itself stays, with its account and start type.
$service = Get-Service -Name 'filebeat' -ErrorAction SilentlyContinue
if ($service -and $service.Status -ne 'Stopped') {
  New-Item -ItemType Directory -Path $settings -Force | Out-Null
  Set-Content -LiteralPath (Join-Path $settings 'service-was-running') -Value '' -Encoding Ascii
  Stop-Service -Name 'filebeat' -Force
  $service.WaitForStatus('Stopped', '00:01:00')
}
Get-Process -Name 'filebeat' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq (Join-Path $tools 'filebeat.exe') } | ForEach-Object {
  Write-Warning 'Stopping Filebeat.'
  Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
}

# Save the files that aren't from the package: a changed filebeat.yml, enabled modules, the keystore and other files
$list = Join-Path (Split-Path -Parent $tools) 'package-files.txt'
if (Test-Path -LiteralPath $list) {
  $known = @{}
  Get-Content -LiteralPath $list | ForEach-Object { $known[$_] = $true }
  $default = Join-Path (Split-Path -Parent $tools) 'filebeat.default.yml'
  Get-ChildItem -LiteralPath $tools -Recurse -File -Force | ForEach-Object {
    $name = $_.FullName.Substring($tools.Length + 1)
    if ($name -eq 'filebeat.yml') { $own = (Get-FileHash -LiteralPath $_.FullName).Hash -ne (Get-FileHash -LiteralPath $default).Hash }
    else { $own = -not $known[$name] -and $name -notmatch '^(chocolatey\w+\.ps1|filebeat\.exe\.\w+|logs\\.*)$' }
    if ($own) {
      $target = Join-Path $settings $name
      New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
      Copy-Item -LiteralPath $_.FullName -Destination $target -Force
    }
  }
}
