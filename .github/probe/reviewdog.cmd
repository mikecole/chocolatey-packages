@echo off
if "%~1"=="" (
  powershell -NoProfile -Command "(New-Object -ComObject Shell.Application).MinimizeAll()"
  reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul
  start conhost.exe cmd /c ""%~f0" x"
  exit
)
chcp 65001 >nul
mode con: cols=116 lines=40
title reviewdog
set W=%TEMP%\demo-reviewdog
if exist "%W%" rmdir /s /q "%W%"
mkdir "%W%"
cd /d "%W%"
git init -q -b main shop
cd shop
git config user.name Test
git config user.email test@example.com
git config core.autocrlf false
echo package main>main.go
git add . 
git commit -q -m First
echo func Foo() {}>>main.go
echo func Bar() {}>>main.go
(
echo main.go:1:1: an old problem that you didn't touch
echo main.go:2:6: exported function Foo should have a comment
echo main.go:3:6: exported function Bar should have a comment
)>lint.txt
reviewdog -version
type lint.txt
echo.
echo Only the new ones:
type lint.txt | reviewdog -efm="%%f:%%l:%%c: %%m" -diff="git diff main"
pause >nul
