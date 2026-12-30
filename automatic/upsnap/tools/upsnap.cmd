@echo off
rem UpSnap only keeps its data in this folder if the folder is there. Otherwise it would try to use the package folder.
if not exist "%APPDATA%\upsnap" mkdir "%APPDATA%\upsnap"
"%~dp0upsnap.exe" %*
