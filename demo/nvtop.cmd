@echo off
call refreshenv >nul
cls
echo ^> nvtop --version
nvtop --version
echo exit code %ERRORLEVEL%
echo.
echo ^> nvtop --snapshot
nvtop --snapshot
echo exit code %ERRORLEVEL%
echo.
echo ^> nvtop
nvtop
echo exit code %ERRORLEVEL%
pause
