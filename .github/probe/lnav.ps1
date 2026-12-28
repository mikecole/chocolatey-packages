Set-Content log.cmd @'
@echo off
for /l %%i in (10,1,59) do @echo 2026-12-28T10:%%i:01.000 INFO  request handled in %%i ms>>app.log
echo 2026-12-28T10:30:05.000 ERROR database connection lost>>app.log
echo 2026-12-28T10:31:05.000 WARNING trying again>>app.log
for /l %%i in (10,1,59) do @echo 2026-12-28T10:%%i:30.000 INFO  mail sent to user %%i>>server.log
'@ -Encoding ascii
cmd /c log.cmd
Run 'version' { lnav -V }
Run 'merged' { cmd /c "lnav -n app.log server.log" | Select-Object -First 6 }
Run 'sql' { cmd /c 'lnav -n -c ";SELECT log_level, count(*) AS n FROM all_logs GROUP BY log_level" app.log server.log' }
Get-ChildItem $env:USERPROFILE, $env:APPDATA, $env:LOCALAPPDATA, C:\Windows\System32, $pwd, "$env:ChocolateyInstall\lib\lnav\tools" -Force -Directory -Recurse -Depth 2 -ErrorAction SilentlyContinue | Where-Object Name -match 'lnav' | Select-Object -ExpandProperty FullName | Write-Host
