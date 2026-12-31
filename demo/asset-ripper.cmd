@echo off
reg add HKLM\SOFTWARE\Policies\Microsoft\Edge /v HideFirstRunExperience /t REG_DWORD /d 1 /f
start "" "%ProgramData%\Microsoft\Windows\Start Menu\Programs\AssetRipper.lnk"
