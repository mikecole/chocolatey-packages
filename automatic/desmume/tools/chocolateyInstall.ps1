$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# DeSmuME keeps desmume.ini, game saves, save states and screenshots beside its exe. If it can't write
# there, it silently keeps saves in memory only. So it can't run from the Chocolatey lib folder, which
# users can't write to and which upgrades replace. Only the program files are ever touched in $appDir.
$appDir = Join-Path (Get-ToolsLocation) 'DeSmuME'
$unzipDir = Join-Path $toolsDir 'unzipped'

$packageArgs = @{
  packageName    = 'desmume'
  unzipLocation  = $unzipDir
  url64bit       = 'https://github.com/TASEmulators/desmume/releases/download/release_0_9_13/desmume-0.9.13-win64.zip'
  checksum64     = 'cbf710b8e6b29f0904e289a9b9a895548a2d7c7af5a3145c8279b97a69a09276'
  checksumType64 = 'sha256'
}

try {
  Install-ChocolateyZipPackage @packageArgs

  # The exe's name contains the version (DeSmuME_0.9.13_x64.exe). Give it a fixed name, so that upgrades
  # replace it and shortcuts and file associations keep working.
  [array] $exes = Get-ChildItem $unzipDir -Filter 'DeSmuME*.exe' -File
  if ($exes.Count -ne 1) { throw "Expected one DeSmuME*.exe in the zip, found $($exes.Count): $($exes.Name -join ', ')" }
  $exe = Join-Path $appDir 'DeSmuME.exe'
  [array] $otherFiles = Get-ChildItem $unzipDir -File | Where-Object { $_.Extension -ne '.exe' }

  # For the uninstall script, which must remove these files and nothing else
  $installed = @($exe) + @($otherFiles | ForEach-Object { Join-Path $appDir $_.Name })
  Set-Content (Join-Path $toolsDir 'installed-files.txt') $installed -Encoding UTF8

  # The exe goes first: if DeSmuME is running this fails, before anything else has changed
  New-Item $appDir -ItemType Directory -Force | Out-Null
  Copy-Item $exes[0].FullName $exe -Force
  $otherFiles | ForEach-Object { Copy-Item $_.FullName (Join-Path $appDir $_.Name) -Force }
} finally {
  if (Test-Path $unzipDir) { Remove-Item $unzipDir -Recurse -Force }
}

# Let the Users group (S-1-5-32-545) write here, whatever the tools location's own permissions are
& "$env:SystemRoot\System32\icacls.exe" $appDir /grant '*S-1-5-32-545:(OI)(CI)M' /Q | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not give users write access to $appDir (icacls exit code $LASTEXITCODE)" }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'DeSmuME.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $appDir

Write-Host "DeSmuME keeps its settings and game saves in $appDir"
