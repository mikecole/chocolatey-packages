$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Bitcoin Armory*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Armory is already uninstalled'
  return
}

# The uninstaller starts a copy of itself and returns at once, so wait until the program is gone
$uninstaller = $key.UninstallString.Trim('"')
Uninstall-ChocolateyPackage -PackageName 'armory' -FileType 'exe' -SilentArgs '/S' -File $uninstaller -ValidExitCodes @(0)
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw 'The uninstaller of Armory did not finish. Close Armory and try again.' }

# The uninstaller leaves these shortcuts behind
$folder = Split-Path -Parent $uninstaller
$shell = New-Object -ComObject WScript.Shell
Get-ChildItem ([Environment]::GetFolderPath('CommonPrograms')), ([Environment]::GetFolderPath('CommonDesktopDirectory')) -Filter 'Bitcoin Armory*.lnk' |
  Where-Object { (Split-Path -Parent $shell.CreateShortcut($_.FullName).TargetPath) -eq $folder } |
  Remove-Item -Force
