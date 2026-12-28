@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title go-swagger
set W=%TEMP%\demo-go-swagger
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
swagger version
curl -s -o pet.json https://petstore.swagger.io/v2/swagger.json
swagger validate pet.json
powershell -NoProfile -Command "(Get-Content pet.json -Raw) -replace '/user/logout','/user/bye' | Set-Content new.json -Encoding ascii"
echo.
swagger diff pet.json new.json 2>nul
pause >nul
