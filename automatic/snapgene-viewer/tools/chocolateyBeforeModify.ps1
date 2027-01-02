# Runs before an upgrade or uninstall, because a running SnapGene locks its files
Get-Process 'SnapGene' -ErrorAction SilentlyContinue | Stop-Process -Force
