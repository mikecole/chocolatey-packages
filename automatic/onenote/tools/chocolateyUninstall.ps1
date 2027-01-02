$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

if (-not (Test-FreeOneNote)) {
  Write-Warning 'The free OneNote is not installed, so there is nothing to uninstall'
  return
}

Invoke-DeploymentTool (Join-Path $toolsDir 'odt') @'
<Configuration>
  <Remove>
    <Product ID="OneNoteFreeRetail" />
  </Remove>
  <Display Level="None" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
</Configuration>
'@

if (Test-FreeOneNote) { throw 'The Office Deployment Tool did not remove OneNote' }

# Chocolatey would keep the files that this script changed
Remove-Item -LiteralPath (Join-Path $toolsDir 'odt') -Recurse -Force
