$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$pp = Get-PackageParameters
$language = 'MatchOS'
if ($pp['Language']) {
  $language = $pp['Language']
  if ($language -notmatch '^[a-z]{2,3}(-[a-z0-9]+)+$') { throw "'$language' is not a language like en-us" }
}

if ((Test-OneNote) -and -not (Test-FreeOneNote)) {
  Write-Warning 'OneNote is already installed as part of Office, so there is nothing to install'
  return
}

$packageArgs = @{
  packageName  = 'onenote'
  fileFullPath = Join-Path $toolsDir 'officedeploymenttool.exe'
  url          = 'https://download.microsoft.com/download/6c1eeb25-cf8b-41d9-8d0d-cc1dbc032140/officedeploymenttool_20527-20150.exe'
  checksum     = '28bc762075c758b5ef841fe94487565168deeed59f78ded5d5dfdfb08a9e827a'
  checksumType = 'sha256'
}
Get-ChocolateyWebFile @packageArgs

$odt = Join-Path $toolsDir 'odt'
New-Item -Path $odt -ItemType Directory -Force | Out-Null
Start-ChocolateyProcessAsAdmin -ExeToRun $packageArgs.fileFullPath -Statements "/extract:`"$odt`" /quiet /norestart" | Out-Null
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
# Chocolatey should not add a command for the deployment tool
Set-Content -Path (Join-Path $odt 'setup.exe.ignore') -Value ''

$edition = ''
if ($env:ChocolateyForceX86 -eq 'true') { $edition = ' OfficeClientEdition="32"' }
Invoke-DeploymentTool $odt @"
<Configuration>
  <Add$edition>
    <Product ID="OneNoteFreeRetail">
      <Language ID="$language" Fallback="en-us" />
    </Product>
  </Add>
  <Display Level="None" AcceptEULA="TRUE" />
</Configuration>
"@

if (-not (Test-OneNote)) { throw 'The Office Deployment Tool did not install OneNote' }
