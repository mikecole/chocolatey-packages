@echo off
powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll(); $a = @{ FilePath = 'C:\Program Files (x86)\XnView\xnview.exe'; ArgumentList = '%GITHUB_WORKSPACE%\icons'; PassThru = $true }; $p = Start-Process @a; Start-Sleep 5; $p.Refresh(); [void]$p.CloseMainWindow()"
