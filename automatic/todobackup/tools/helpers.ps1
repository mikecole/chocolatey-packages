# The app's service and background programs keep its files open. An upgrade then fails,
# and an uninstall leaves files behind.
function Stop-TodoBackup {
  $key = Get-UninstallRegistryKey -SoftwareName 'EaseUS Todo Backup*' |
    Where-Object { $_.PSChildName -eq 'EaseUS Todo Backup_is1' } | Select-Object -First 1
  if (-not $key -or -not $key.InstallLocation) { return }
  $folder = $key.InstallLocation.TrimEnd('\') + '\'

  Get-CimInstance Win32_Service | Where-Object { "$($_.PathName)".Trim('"').StartsWith($folder, 'OrdinalIgnoreCase') } |
    ForEach-Object { Stop-Service -Name $_.Name -Force -ErrorAction SilentlyContinue }

  Get-CimInstance Win32_Process | Where-Object { "$($_.ExecutablePath)".StartsWith($folder, 'OrdinalIgnoreCase') } |
    ForEach-Object {
      Write-Host "Stopping $($_.Name)"
      Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
    }
  Start-Sleep -Seconds 2
}
