$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'wp-cli'
  fileFullPath = Join-Path $tools 'wp-cli.phar'
  url          = 'https://github.com/wp-cli/wp-cli/releases/download/v3.0.1/wp-cli-3.0.1.phar'
  checksum     = '9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'wp' -Path (Join-Path $tools 'wp.cmd')
