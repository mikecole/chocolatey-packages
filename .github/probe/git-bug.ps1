cmd /c 'git init -q -b main shop'
cd shop
cmd /c 'git config user.name Test'
cmd /c 'git config user.email test@example.com'
cmd /c 'git commit -q --allow-empty -m First'
cmd /c 'git bug user new -n "Test User" -e test@example.com --non-interactive'
cmd /c 'git bug bug new -t "The logo is too small" -m "It can''t be read on a phone." --non-interactive'
cmd /c 'git bug bug new -t "Login fails with a long password" -m "More than 64 characters don''t work." --non-interactive'
cmd /c 'git bug bug new -t "Add a dark theme" -m "Please." --non-interactive'
Run 'version' { git bug version }
Run 'list' { git bug bug }
Check 'three reports' { @(git bug bug | Where-Object { $_ -match 'open' }).Count -eq 3 }
Run 'help' { git bug --help | Select-Object -First 40 }
git init -q --bare ../remote.git; git remote add origin ../remote.git
Run 'push' { cmd /c "git bug push 2>&1" }
Run 'pull' { cmd /c "git bug pull 2>&1" }
$p = Background git-bug @('webui','--no-open','--port','3456')
Start-Sleep 5
Run 'webui' { curl.exe -s -o NUL -w '%{http_code}' http://127.0.0.1:3456/ }
