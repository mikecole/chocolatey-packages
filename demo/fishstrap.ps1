# Puts Fishstrap 3.3.0 in place of the new version and upgrades it with the package
function Show([string] $When) { $k = Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Fishstrap -ErrorAction SilentlyContinue; "${When}: registry $($k.DisplayVersion), file $((Get-Item "$env:LOCALAPPDATA\Fishstrap\Fishstrap.exe" -ErrorAction SilentlyContinue).VersionInfo.ProductVersion)" }
Show 'installed by the package'
Start-Process "$env:LOCALAPPDATA\Fishstrap\Fishstrap.exe" '-uninstall -quiet' -Wait; Start-Sleep 12
Show 'uninstalled'
$ProgressPreference = 'SilentlyContinue'
Invoke-WebRequest https://github.com/fishstrap/fishstrap/releases/download/v3.3.0/Fishstrap.exe -OutFile "$env:TEMP\Fishstrap330.exe" -UseBasicParsing
Start-Process "$env:TEMP\Fishstrap330.exe" '-quiet' -Wait
Show 'old version'
choco install fishstrap --force --yes --no-progress --source "$env:RUNNER_TEMP\test-package\packages;https://community.chocolatey.org/api/v2/" | Select-Object -Last 14
Start-Sleep 5; 'browser opened: ' + [bool] (Get-Process msedge -ErrorAction SilentlyContinue); Stop-Process -Name msedge -Force -ErrorAction SilentlyContinue
Show 'after the package'
Get-Process | Where-Object MainWindowTitle | ForEach-Object { "window: $($_.ProcessName) $($_.MainWindowTitle)" }
