@echo off
call refreshenv >nul
cls
cd /d %TEMP%
echo ^> wget2 https://www.gnu.org/licenses/gpl-3.0.txt
wget2 https://www.gnu.org/licenses/gpl-3.0.txt
dir gpl-3.0.txt ^| find "gpl"
echo.
echo ^> wget2 --version
wget2 --version
pause
