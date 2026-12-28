@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title proxypin
set W=%TEMP%\demo-proxypin
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
powershell -NoProfile -Command "Start-Process '%ProgramData%\Microsoft\Windows\Start Menu\Programs\ProxyPin.lnk'; Start-Sleep 14; Add-Type -Name M -Namespace W -MemberDefinition '[DllImport(\"user32.dll\")] public static extern bool SetCursorPos(int x,int y); [DllImport(\"user32.dll\")] public static extern void mouse_event(int f,int x,int y,int d,int e);'; [W.M]::SetCursorPos(781,550); [W.M]::mouse_event(2,0,0,0,0); [W.M]::mouse_event(4,0,0,0,0)"
curl -s -o nul -x http://127.0.0.1:9099 http://example.com/
curl -s -o nul -x http://127.0.0.1:9099 http://neverssl.com/
curl -s -o nul -x http://127.0.0.1:9099 http://example.org/
exit
pause >nul
