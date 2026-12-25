$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The zip is in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'findaes' -Destination $toolsDir -FileFullPath (Join-Path $toolsDir 'findaes-1.2.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue
