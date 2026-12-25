$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The zip is in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'rehash' -Destination $toolsDir -FileFullPath (Join-Path $toolsDir 'rehash-0.2-win.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue
