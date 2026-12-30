@echo off
rem Without --data, the database would be in the package folder, which only administrators can write to.
rem The first --data counts, so your own one goes before this one.
if "%~1"=="" (
  call "%~dp0dependency-check\bin\dependency-check.bat"
) else (
  call "%~dp0dependency-check\bin\dependency-check.bat" %* --data "%LOCALAPPDATA%\dependency-check\data"
)
exit /b %ERRORLEVEL%
