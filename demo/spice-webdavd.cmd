@echo off
cd /d "C:\Program Files\SPICE webdavd"
prompt $G$S
echo on
sc query spice-webdavd
sc qc spice-webdavd
dir /b
@cmd /k
