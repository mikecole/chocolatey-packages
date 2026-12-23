$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'openvsp'
  unzipLocation  = $toolsDir
  url64bit       = 'https://openvsp.org/zips/old/windows/OpenVSP-3.57.1-win64-Python3.13.zip'
  checksum64     = '0deccfe9403dd0a003b73649c3d46d0036dc63e588f7b648a314e5db06ba652a'
  checksumType64 = 'sha256'
}

# The folder has the version in its name, so remove the previous version's
Get-ChildItem $toolsDir -Directory -Filter 'OpenVSP-*' | Remove-Item -Recurse -Force

# The OpenVSP site often drops connections, so try a few times
for ($attempt = 1; ; $attempt++) {
  try {
    Install-ChocolateyZipPackage @packageArgs
    break
  } catch {
    if ($attempt -ge 5) { throw }
    Write-Warning "Attempt $attempt failed, trying again: $($_.Exception.Message)"
    Start-Sleep -Seconds (3 * $attempt)
  }
}

$appDir = @(Get-ChildItem $toolsDir -Directory -Filter 'OpenVSP-*')[0].FullName
$exe = Join-Path $appDir 'vsp.exe'
if (-not (Test-Path $exe)) { throw 'vsp.exe not found in the zip' }

# Command shims only for the command-line tools, not for the apps with a window or the Python API's copies
$commands = 'vspscript.exe', 'vspaero.exe', 'vspaero_opt.exe', 'vsploads.exe' | ForEach-Object { Join-Path $appDir $_ }
Get-ChildItem $appDir -Recurse -Filter *.exe | Where-Object { $_.FullName -notin $commands } |
  ForEach-Object { New-Item "$($_.FullName).ignore" -Type File -Force | Out-Null }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OpenVSP.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory '%USERPROFILE%'
