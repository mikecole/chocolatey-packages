@echo off
prompt $G$S
echo on
Arch install
Arch run uname -a
Arch run head -3 /etc/os-release
@cmd /k
