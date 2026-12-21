$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Package versions up to 0.6.0 installed the upstream MSI, which is missing SDL2_net.dll, so
# CadZinho failed to start. Remove that install before putting the zip build in its place.
[array] $msiKeys = Get-UninstallRegistryKey -SoftwareName 'CadZinho*' -WarningAction SilentlyContinue | Where-Object { $_.WindowsInstaller -eq 1 }
foreach ($key in $msiKeys) {
  Write-Host "Removing the earlier CadZinho MSI install ($($key.DisplayVersion))"
  Uninstall-ChocolateyPackage -PackageName 'cadzinho' -FileType 'msi' -File '' `
    -SilentArgs "$($key.PSChildName) /qn /norestart" -ValidExitCodes @(0, 3010, 1605, 1614, 1641)
}

$packageArgs = @{
  packageName    = 'cadzinho'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/zecruel/CadZinho/releases/download/0.6.0/windows.zip'
  checksum64     = '53d7dd71f19f85ff385cf8dc876e8dfeb65a589d6b2dc9ad13296343cdd0c438'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$appDir = Join-Path $toolsDir 'CadZinho'
$exe = Join-Path $appDir 'cadzinho.exe'
if (-not (Test-Path $exe)) { throw "cadzinho.exe not found in the downloaded zip" }

# A GUI app: no shim, just a Start menu shortcut
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'CadZinho.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $appDir `
  -IconLocation (Join-Path $appDir 'cadzinho.ico')
