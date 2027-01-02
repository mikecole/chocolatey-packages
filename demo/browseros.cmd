@echo off
curl -sLo "%TEMP%\old.exe" https://github.com/browseros-ai/BrowserOS/releases/download/v0.50.5/BrowserOS_v0.50.5_x64_installer.exe
"%TEMP%\old.exe" --system-level --do-not-launch-chrome
echo older installer over 0.51.0: exit code %ERRORLEVEL%
reg query HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall\BrowserOS /v DisplayVersion /reg:64
reg query HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall\BrowserOS /v DisplayVersion /reg:32
cmd /k
