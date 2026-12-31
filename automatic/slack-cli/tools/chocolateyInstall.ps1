$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Slack CLI is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'slack-cli'
  url64bit       = 'https://github.com/slackapi/slack-cli/releases/download/v4.17.0/slack_cli_4.17.0_windows_64-bit.zip'
  checksum64     = '8006ef1c9e3a5ff9098371ac84ce6b8854277eb6ef6e68ac52e52670e1aa6429'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
