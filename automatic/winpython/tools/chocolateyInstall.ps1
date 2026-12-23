$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The zip holds a single folder with this name. pip, IDLE and WinPython's settings all write inside it,
# so it can't be in the Chocolatey lib folder, which users can't write to and upgrades replace.
$folder = 'WPy64-314110'
$toolsLocation = Get-ToolsLocation
$appDir = Join-Path $toolsLocation $folder

$packageArgs = @{
  packageName    = 'winpython'
  unzipLocation  = $toolsLocation
  url64bit       = 'https://github.com/winpython/winpython/releases/download/2026-05/WinPython64-3.14.11.0dot.zip'
  checksum64     = '5cb0b5879f4fc498ccebc3d3c51de166eefd8aa259841c0f56ae4d03915b496e'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs
if (-not (Test-Path (Join-Path $appDir 'python\python.exe'))) { throw "python.exe not found in $appDir after unzipping" }

# For the uninstall script
Set-Content (Join-Path $toolsDir 'install-dir.txt') $appDir -Encoding UTF8

$startMenu = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'WinPython'
foreach ($launcher in 'IDLE (Python GUI)', 'WinPython Command Prompt', 'WinPython Interpreter', 'WinPython Powershell Prompt') {
  Install-ChocolateyShortcut -ShortcutFilePath (Join-Path $startMenu "$launcher.lnk") `
    -TargetPath (Join-Path $appDir "$launcher.exe") -WorkingDirectory $appDir
}

Write-Host "WinPython is in $appDir"
[array] $others = Get-ChildItem $toolsLocation -Directory -Filter 'WPy64-*' | Where-Object { $_.Name -ne $folder }
if ($others) {
  Write-Warning "Other WinPython versions were left in place: $($others.FullName -join ', '). Delete them if you no longer need them."
}
