@echo off
cls
set PATH=%PATH%;C:\ProgramData\chocolatey\bin
title htmlq
echo ^> htmlq --version
htmlq --version
echo.
echo ^> curl -s https://community.chocolatey.org/packages ^| htmlq --text title
curl -s https://community.chocolatey.org/packages | htmlq --text title
echo.
echo ^> curl -s https://github.com/mgdm/htmlq ^| htmlq --attribute href "a[href*=releases]"
curl -s https://github.com/mgdm/htmlq | htmlq --attribute href "a[href*=releases]"
pause >nul
