git init -q -b main shop; cd shop; git config user.name Test; git config user.email test@example.com
Copy-Item "$PSScriptRoot\lefthook.yml" .
Run 'version' { lefthook version }
Run 'install' { lefthook install }
git add lefthook.yml
Run 'good commit' { cmd /c "git commit -m First 2>&1" }
Set-Content bad.txt "<<<<<<< HEAD`nx`n=======`ny`n>>>>>>> other"
git add bad.txt 2>$null
Run 'bad commit, which must fail' { cmd /c "git commit -m Bad 2>&1" }
Check 'bad commit refused' { @(git log --oneline).Count -eq 1 }
Run 'run' { lefthook run pre-commit }
Run 'uninstall' { lefthook uninstall }
Check 'hook removed' { -not (Test-Path .git/hooks/pre-commit) }
