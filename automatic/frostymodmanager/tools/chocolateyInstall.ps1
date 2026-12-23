$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Frosty Mod Manager keeps its Mods and Caches folders beside its exe, so it can't run from the Chocolatey
# lib folder, which users can't write to and which upgrades replace. Only the program files are ever
# touched in $appDir.
$appDir = Join-Path (Get-ToolsLocation) 'FrostyModManager'
$unzipDir = Join-Path $toolsDir 'unzipped'

$packageArgs = @{
  packageName    = 'frostymodmanager'
  unzipLocation  = $unzipDir
  url64bit       = 'https://github.com/CadeEvs/FrostyToolsuite/releases/download/v1.0.6.3/FrostyModManager.zip'
  checksum64     = 'c7cf94239bcfeb9203330debe7c68c8a02c07bb24df44dde8d69ace934c69b19'
  checksumType64 = 'sha256'
}

try {
  Install-ChocolateyZipPackage @packageArgs

  $source = Join-Path $unzipDir 'FrostyModManager'
  if (-not (Test-Path (Join-Path $source 'FrostyModManager.exe'))) { throw "FrostyModManager.exe not found in the zip" }

  # Prereqs holds old .NET Framework and Visual C++ installers, which aren't needed here.
  # The exe goes first: if it's running this fails, before anything else has changed.
  [array] $files = Get-ChildItem $source -Recurse -File |
    ForEach-Object { $_.FullName.Substring($source.Length + 1) } |
    Where-Object { $_ -notlike 'Prereqs\*' } |
    Sort-Object { $_ -ne 'FrostyModManager.exe' }

  # For the uninstall script, which must remove these files and nothing else
  Set-Content (Join-Path $toolsDir 'installed-files.txt') (@($appDir) + $files) -Encoding UTF8

  foreach ($file in $files) {
    $target = Join-Path $appDir $file
    New-Item (Split-Path -Parent $target) -ItemType Directory -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $source $file) -Destination $target -Force
  }
} finally {
  if (Test-Path $unzipDir) { Remove-Item $unzipDir -Recurse -Force }
}

# Let the Users group (S-1-5-32-545) write here, whatever the tools location's own permissions are
& "$env:SystemRoot\System32\icacls.exe" $appDir /grant '*S-1-5-32-545:(OI)(CI)M' /Q | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not give users write access to $appDir (icacls exit code $LASTEXITCODE)" }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Frosty Mod Manager.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath (Join-Path $appDir 'FrostyModManager.exe') -WorkingDirectory $appDir

Write-Host "Frosty Mod Manager keeps its mods in $appDir"
