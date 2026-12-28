@echo off
rclone config create repository alias remote="%GITHUB_WORKSPACE%" >nul
powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll(); $p = Start-Process 'C:\Program Files\Rclone Browser\RcloneBrowser.exe' -PassThru; Start-Sleep 10; $s = New-Object -ComObject WScript.Shell; [void]$s.AppActivate($p.Id); $s.SendKeys('{DOWN}'); Start-Sleep 1; $s.SendKeys('{ENTER}')"
