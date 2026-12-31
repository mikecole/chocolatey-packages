$app = Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser'
Start-Process explorer.exe "shell:AppsFolder\$($app.PackageFamilyName)!App"
