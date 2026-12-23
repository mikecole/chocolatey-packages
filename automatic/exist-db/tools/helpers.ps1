# Shared by the install and uninstall scripts

# eXist-db keeps its databases, logs and settings inside its own folder, so it can't be in the Chocolatey
# lib folder, which upgrades replace
$appDir = Join-Path (Get-ToolsLocation) 'exist-db'

# What the package installed: one "<SHA-256> <path inside $appDir>" per line. It's kept with the app, because
# an upgrade needs the previous version's list to tell which files the user has changed.
$manifest = Join-Path $appDir 'chocolatey-files.txt'

function Get-Installed {
  $files = @{}
  if (Test-Path $manifest) {
    foreach ($line in Get-Content $manifest -Encoding UTF8) {
      if ($line -match '^([0-9A-F]{64}) (.+)$') { $files[$Matches[2]] = $Matches[1] }
    }
  }
  $files
}

function Get-Hash([string] $Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }

function Assert-NotRunning([string] $Action) {
  if (-not (Test-Path $appDir)) { return }
  $inAppDir = { param($text) $text -and $text.Replace('/', '\').IndexOf("$appDir\", [StringComparison]::OrdinalIgnoreCase) -ge 0 }

  $services = @(Get-CimInstance Win32_Service | Where-Object { & $inAppDir $_.PathName })
  if ($services) { throw "eXist-db is set up as a Windows service ($($services[0].Name)). Remove the service with the eXist-db launcher, then $Action again." }

  $processes = @(Get-CimInstance Win32_Process -Filter "Name = 'java.exe' OR Name = 'javaw.exe'" | Where-Object { & $inAppDir $_.CommandLine })
  if ($processes) { throw "eXist-db is running (process $($processes[0].ProcessId)). Shut it down, then $Action again." }
}
