git init -q -b main shop; cd shop; git config user.name Test; git config user.email test@example.com; git commit -q --allow-empty -m First
Run 'version' { git-wt --version }
Run 'create' { git-wt switch --create my-feature --no-cd }
Run 'list' { git-wt list }
Check 'folder exists' { Test-Path ../shop.my-feature }
Run 'remove' { git-wt remove my-feature --foreground }
Check 'folder gone' { -not (Test-Path ../shop.my-feature) }
Get-Command wt -All -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source | Write-Host
Check 'no wt command from Chocolatey' { -not (Test-Path "$env:ChocolateyInstall\bin\wt.exe") }
Run 'shell install' { git-wt config shell install --yes }
Run 'shell uninstall' { git-wt config shell uninstall --yes }
