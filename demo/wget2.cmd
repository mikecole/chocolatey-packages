@echo off
call refreshenv >nul
cls
md %TEMP%\w & cd /d %TEMP%\w
echo ^> wget2 https://www.gnu.org/licenses/gpl-3.0.txt
wget2 https://www.gnu.org/licenses/gpl-3.0.txt
echo.
echo ^> dir /b
dir /b
echo.
echo ^> wget2 --version
powershell -NoProfile -Command "wget2 --version | Select-Object -First 7"
pause
