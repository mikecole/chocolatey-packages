$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Peace has to run from Equalizer APO's config folder
$apo = Get-ItemProperty 'HKLM:\SOFTWARE\EqualizerAPO' -ErrorAction SilentlyContinue
$configDir = if ($apo) { $apo.ConfigPath }
if (-not $configDir -or -not (Test-Path -LiteralPath $configDir)) {
  throw "Equalizer APO's config folder was not found. Reinstall Equalizer APO (choco install equalizerapo --force), then try again."
}

$downloadDir = Join-Path $toolsDir 'download'
$packageArgs = @{
  packageName  = 'peace'
  fileFullPath = Join-Path $downloadDir 'Peace.exe'
  url          = 'https://downloads.sourceforge.net/project/peace-equalizer-apo-extension/Peace.exe'
  checksum     = 'ee23b732d3dbb6882bce686030affd2e26d3d38c51c7c288c3190d6696257b27'
  checksumType = 'sha256'
}

$exe = Join-Path $configDir 'Peace.exe'
try {
  New-Item $downloadDir -ItemType Directory -Force | Out-Null
  Get-ChocolateyWebFile @packageArgs

  # Copy rather than move, so that the exe gets the config folder's permissions
  try { Copy-Item -LiteralPath $packageArgs.fileFullPath -Destination $exe -Force }
  catch { throw "Could not write $exe. If Peace is running, close it (also in the system tray) and try again. $($_.Exception.Message)" }
} finally {
  if (Test-Path $downloadDir) { Remove-Item $downloadDir -Recurse -Force }
}

# For the uninstall script
Set-Content (Join-Path $toolsDir 'installed-files.txt') $exe -Encoding UTF8

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Peace.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $configDir

Write-Host "If you haven't yet, choose your audio devices in Equalizer APO's Device Selector (or Configurator) and restart Windows."
