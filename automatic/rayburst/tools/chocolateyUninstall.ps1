$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Rayburst'
if ($keys.Count -eq 0) {
  Write-Warning 'Rayburst is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath
$scope = if ($key -match 'HKEY_CURRENT_USER') { '/CurrentUser' } else { '/AllUsers' }

# A running app keeps its files in use
$folder = Split-Path $uninstaller
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Rayburst.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller can carry on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'rayburst' -FileType 'exe' -SilentArgs "/S $scope" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 120 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Rayburst uninstaller did not finish: $uninstaller is still there" }

# The uninstaller leaves an empty folder, and the link from .torrent files to a file type that is gone
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Recurse -Force -File)) { Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue }
$hive = if ($key -match 'HKEY_CURRENT_USER') { 'HKEY_CURRENT_USER' } else { 'HKEY_LOCAL_MACHINE' }
$classes = "Registry::$hive\Software\Classes"
$link = Get-Item -LiteralPath "$classes\.torrent" -ErrorAction SilentlyContinue
if ($link -and -not (Test-Path -LiteralPath "$classes\BitTorrent")) {
  $writable = $link.OpenSubKey('', $true)
  if ("$($writable.GetValue(''))" -in '', 'BitTorrent') { $writable.DeleteValue('', $false) }
  $writable.DeleteValue('BitTorrent_backup', $false)
  $programs = Get-Item -LiteralPath "$classes\.torrent\OpenWithProgids" -ErrorAction SilentlyContinue
  if ($programs -and $programs.ValueCount -eq 0 -and $programs.SubKeyCount -eq 0) { Remove-Item -LiteralPath $programs.PSPath -Force }
  $empty = $writable.ValueCount -eq 0 -and $writable.SubKeyCount -eq 0
  $writable.Close()
  if ($empty) { Remove-Item -LiteralPath "$classes\.torrent" -Force }
}
