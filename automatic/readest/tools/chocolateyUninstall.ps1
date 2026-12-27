$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Readest'
if ($keys.Count -eq 0) {
  Write-Warning 'Readest is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$scope = if ($keys[0].PSPath -match 'HKEY_CURRENT_USER') { '/CurrentUser' } else { '/AllUsers' }

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
$key = $keys[0].PSPath
Uninstall-ChocolateyPackage -PackageName 'readest' -FileType 'exe' -SilentArgs "$scope /S" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Readest uninstaller did not finish: $uninstaller is still there" }
Start-Sleep -Seconds 2

# After an update, the uninstaller leaves these file types pointing to the app that is gone
$classes = if ($scope -eq '/CurrentUser') { 'HKCU:\Software\Classes' } else { 'HKLM:\Software\Classes' }
$types = @{
  '.epub' = 'EPUB Document'; '.mobi' = 'MOBI Document'; '.azw' = 'AZW Document'; '.azw3' = 'AZW Document'; '.fb2' = 'FB2 Document'
  '.cbz' = 'CBZ Archive'; '.pdf' = 'PDF Document'; '.txt' = 'Text File'; '.md' = 'Markdown Document'; '.rbooks' = 'Readest Book Package'
}
foreach ($extension in $types.Keys) {
  $type = $types[$extension]
  $key = Get-Item -LiteralPath "$classes\$extension" -ErrorAction SilentlyContinue
  if ($key -and $key.GetValue('') -eq $type -and -not (Test-Path -LiteralPath "$classes\$type\shell\open\command")) {
    $previous = $key.GetValue("$($type)_backup")
    if ((-not $previous -or $previous -eq $type) -and $extension -eq '.txt' -and $scope -eq '/AllUsers') { $previous = 'txtfile' }  # the default of Windows
    # Remove-ItemProperty can't remove a default value
    $writable = $key.OpenSubKey('', $true)
    if ($previous -and $previous -ne $type) { $writable.SetValue('', $previous) } else { $writable.DeleteValue('', $false) }
    $writable.DeleteValue("$($type)_backup", $false)
    $writable.Close()
  }
}

# Readest adds its own readest: links for the current user when it runs, and the uninstaller leaves them behind
$link = 'HKCU:\Software\Classes\readest'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -match '^"?(.+?\\readest\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
  Remove-Item -LiteralPath $link -Recurse -Force
}
