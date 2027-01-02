@echo off
cd /d %TEMP%
(echo openapi: 3.0.0& echo info: {title: Pets, version: '1'}& echo paths:& echo   /pets:& echo     get:& echo       responses:& echo         '200':& echo           description: ok& echo           content:& echo             application/json:& echo               example: [{id: 1, name: Rex}]) > pets.yaml
start /b cmd /c "ping -n 9 127.0.0.1 >nul & curl -s http://127.0.0.1:4010/pets"
prompt $G$S
echo on
prism --version
prism mock pets.yaml
