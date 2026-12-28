$ErrorActionPreference = 'Stop'

# The filebeat packages up to 7.15.1 delete filebeat.yml and the enabled modules when they are upgraded.
# The filebeat package depends on this one, so Chocolatey runs this script before that happens.
$packageFolder = Join-Path $env:ChocolateyInstall 'lib\filebeat'
$tools = Join-Path $packageFolder 'tools'
$settings = Join-Path $env:ProgramFiles 'Filebeat-Data\Settings'
$nuspec = Join-Path $packageFolder 'filebeat.nuspec'

$version = if (Test-Path -LiteralPath $nuspec) { ([xml](Get-Content -LiteralPath $nuspec -Raw)).package.metadata.version }
if ($version -notmatch '^[1-7]\.' -or -not (Test-Path -LiteralPath (Join-Path $tools 'filebeat.yml'))) {
  Write-Host 'There are no settings of an old filebeat package to save.'
  return
}

# The old package has a list of the files from the zip file, with a folder that was removed later
$known = @{}
Get-ChildItem -LiteralPath $packageFolder -Filter 'filebeat-*.zip.txt' | Get-Content | ForEach-Object {
  $known[($_ -replace '^.*\\filebeat-[^\\]+-windows-[^\\]+\\', '')] = $true
}

New-Item -ItemType Directory -Path $settings -Force | Out-Null
Get-ChildItem -LiteralPath $tools -Recurse -File -Force | ForEach-Object {
  $name = $_.FullName.Substring($tools.Length + 1)
  if ($name -eq 'filebeat.yml' -or (-not $known[$name] -and $name -notmatch '^(chocolatey\w+\.ps1|filebeat\.exe\.\w+|logs\\.*)$')) {
    $target = Join-Path $settings $name
    New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
    Copy-Item -LiteralPath $_.FullName -Destination $target -Force
  }
}

# The service of version 7 looks for the keystore in its data folder, and the one of version 9 in the data folder of the package
$keystore = Join-Path $env:ProgramData 'filebeat\filebeat.keystore'
if (Test-Path -LiteralPath $keystore) {
  New-Item -ItemType Directory -Path (Join-Path $settings 'data') -Force | Out-Null
  Copy-Item -LiteralPath $keystore -Destination (Join-Path $settings 'data\filebeat.keystore') -Force
}

$service = Get-CimInstance Win32_Service -Filter "Name = 'filebeat'"
if ($service) {
  if ($service.State -eq 'Running') { Set-Content -LiteralPath (Join-Path $settings 'service-was-running') -Value '' -Encoding Ascii }
  if ($service.StartMode -ne 'Auto') { Set-Content -LiteralPath (Join-Path $settings 'service-start-type') -Value $service.StartMode -Encoding Ascii }
  if ($service.StartName -ne 'LocalSystem') { Write-Warning "The Filebeat service uses the account $($service.StartName). The upgrade can't keep that, so set the account again afterwards." }
}
Write-Host "Saved your Filebeat settings in $settings"
