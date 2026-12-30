$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'n-m3u8dl-cli'
  fileFullPath = Join-Path $tools 'N_m3u8DL-CLI.exe'
  url          = 'https://github.com/nilaoda/N_m3u8DL-CLI/releases/download/3.0.2/N_m3u8DL-CLI_v3.0.2.exe'
  checksum     = 'b9e50e69e722b427d8bcafd1ecaa355d3ae79d9dae6b5fd87095fdb01bef8195'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# With this file next to it, the program doesn't check for updates itself
New-Item -ItemType File -Path (Join-Path $tools 'NO_UPDATE') -Force | Out-Null

# The program writes its logs next to itself, and stops if it can't, so let all users write to that folder
$logs = Join-Path $tools 'Logs'
New-Item -ItemType Directory -Path $logs -Force | Out-Null
& "$env:SystemRoot\System32\icacls.exe" $logs /grant '*S-1-5-32-545:(OI)(CI)M' /Q | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Couldn't let users write to $logs" }
