$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$packageFolder = Split-Path -Parent $tools
$settings = Join-Path $env:ProgramFiles 'Filebeat-Data\Settings'
$config = Join-Path $tools 'filebeat.yml'

# Don't take over a service that belongs to another copy of Filebeat
$service = Get-CimInstance Win32_Service -Filter "Name = 'filebeat'"
if ($service -and $service.PathName -notlike "*$tools\filebeat.exe*") {
  throw "There is already a Filebeat service that doesn't belong to this package: $($service.PathName) Uninstall that copy of Filebeat first."
}

# Chocolatey leaves files in the package folder only if you changed or added them
$ownConfig = Test-Path -LiteralPath $config
if ($ownConfig) { Copy-Item -LiteralPath $config -Destination "$config.keep" -Force }

$packageArgs = @{
  packageName    = 'filebeat'
  url64bit       = 'https://artifacts.elastic.co/downloads/beats/filebeat/filebeat-9.6.0-windows-x86_64.zip'
  checksum64     = '0a26302809094b90406cfced1617da2b2a1bfcc1bea03f6f0381c31e9d64c7db2bdc997dd606b63d858b2b98e71941d3b763f4d4908e0f46da49480c149368b5'
  checksumType64 = 'sha512'
  unzipLocation  = $packageFolder
}

Install-ChocolateyZipPackage @packageArgs

# The zip file has one folder with the version in its name
$folder = Join-Path $packageFolder ([IO.Path]::GetFileNameWithoutExtension($packageArgs.url64bit))
Get-ChildItem -LiteralPath $folder -Recurse -File -Force | ForEach-Object { $_.FullName.Substring($folder.Length + 1) } | Set-Content -LiteralPath (Join-Path $packageFolder 'package-files.txt') -Encoding UTF8
Copy-Item -LiteralPath (Join-Path $folder 'filebeat.yml') -Destination (Join-Path $packageFolder 'filebeat.default.yml') -Force
Get-ChildItem -LiteralPath $folder -Force | Copy-Item -Destination $tools -Recurse -Force
Remove-Item -LiteralPath $folder -Recurse -Force
if ($ownConfig) { Move-Item -LiteralPath "$config.keep" -Destination $config -Force }

# Put back the settings that were saved before the upgrade
$marker = Join-Path $settings 'service-was-running'
$start = Test-Path -LiteralPath $marker
if ($start) { Remove-Item -LiteralPath $marker -Force }
$typeFile = Join-Path $settings 'service-start-type'
$startType = if (Test-Path -LiteralPath $typeFile) { (Get-Content -LiteralPath $typeFile -Raw).Trim(); Remove-Item -LiteralPath $typeFile -Force }
$restored = Test-Path -LiteralPath (Join-Path $settings 'filebeat.yml')
if (Test-Path -LiteralPath $settings) {
  Get-ChildItem -LiteralPath $settings -Force | Copy-Item -Destination $tools -Recurse -Force
  Remove-Item -LiteralPath $settings -Recurse -Force
}

# An enabled module doesn't need its disabled file
Get-ChildItem -LiteralPath (Join-Path $tools 'modules.d') -Filter '*.yml' -File | Where-Object { $_.Extension -eq '.yml' } | ForEach-Object {
  Remove-Item -LiteralPath "$($_.FullName).disabled" -Force -ErrorAction SilentlyContinue
}

# The script from Elastic also moves the data of older versions from C:\ProgramData\filebeat
if (-not $service) { & (Join-Path $tools 'install-service-filebeat.ps1') | Out-String | Write-Verbose }
if ($startType -in 'Manual', 'Disabled') {
  # The script from Elastic sets the start type in the background, so wait for that first
  Start-Sleep -Seconds 4
  Set-Service -Name 'filebeat' -StartupType $startType
}

if ($env:ChocolateyPreviousPackageVersion -match '^[1-7]\.') {
  if (-not $restored) { Write-Warning "The old package deleted your filebeat.yml and enabled modules. Put your own settings back into $tools" }
  Write-Warning "Filebeat 9 can't send data to Elasticsearch 7 or 8. Read https://www.elastic.co/docs/reference/beats/libbeat/upgrading"
}

if ($start) {
  # With a mistake in the settings, the service starts and stops again after a few seconds
  try { Start-Service -Name 'filebeat'; Start-Sleep -Seconds 8 } catch { Write-Verbose "$_" }
  if ((Get-Service -Name 'filebeat').Status -ne 'Running') {
    Write-Warning "The Filebeat service didn't stay on. To see why, go to $tools and run: .\filebeat -e"
  }
} else {
  Write-Host "Edit $config and then start the service with: Start-Service filebeat"
}
