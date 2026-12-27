# It can run in the background, and Windows Installer doesn't close it in silent mode
Get-Process GOContactSync -ErrorAction SilentlyContinue | Stop-Process -Force
