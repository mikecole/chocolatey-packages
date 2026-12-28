Get-Content "$env:TEMP\rb-demo.txt" -ErrorAction SilentlyContinue | Write-Host
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object DisplayName -like 'Rclone*' | Format-List PSChildName, DisplayName, DisplayVersion, UninstallString | Out-String | Write-Host
$exe = 'C:\Program Files\Rclone Browser\RcloneBrowser.exe'
Get-ChildItem (Split-Path $exe) | Select-Object -ExpandProperty Name | Write-Host
$p = Start-Process $exe -PassThru; Start-Sleep 8; $p.Refresh(); Write-Host "window '$($p.MainWindowTitle)'"
Check 'starts' { -not $p.HasExited }
$script:After = { Write-Host "still running after reinstall: $([bool](Get-Process RcloneBrowser -ErrorAction SilentlyContinue))"; Start-Process $exe; Start-Sleep 5 }
$script:Final = { Check 'folders gone' { -not (Test-Path 'C:\Program Files\Rclone Browser') -and -not (Test-Path 'C:\Program Files (x86)\Rclone Browser') }; Check 'no entry left' { -not (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object DisplayName -like 'Rclone Browser*') } }
