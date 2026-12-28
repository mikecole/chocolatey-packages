cmd /c "ssh-keygen -q -t ed25519 -N """" -f key" ; $key = (Get-Content key.pub -Raw).Trim()
Run 'version' { beszel-agent --version }
$p = Background beszel-agent @('-key', "`"$key`"")
Start-Sleep 5
Run 'health' { beszel-agent health }
Check 'port 45876 open' { (Test-NetConnection 127.0.0.1 -Port 45876 -WarningAction SilentlyContinue).TcpTestSucceeded }
