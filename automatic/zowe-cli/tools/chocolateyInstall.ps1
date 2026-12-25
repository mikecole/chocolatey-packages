$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$modulesDir = Join-Path $toolsDir 'node_modules'
$zoweDir = Join-Path $modulesDir '@zowe\cli'
$tgz = Join-Path $toolsDir 'zowe-cli.tgz'
$tar = Join-Path $toolsDir 'zowe-cli.tar'

$packageArgs = @{
  packageName  = 'zowe-cli'
  fileFullPath = $tgz
  url          = 'https://registry.npmjs.org/@zowe/cli/-/cli-8.46.0.tgz'
  checksum     = '2c876c8254b1ad08db428c2eb3bdc9c0619ad19423aee8ff35fa5f38de1124b6'
  checksumType = 'sha256'
}

# An earlier version's files must not mix with the new ones
if (Test-Path $modulesDir) { Remove-Item $modulesDir -Recurse -Force }

# The npm package has all of its dependencies in it. It's a .tar in a .gz, so unpack it twice.
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $tgz -Destination $toolsDir | Out-Null
Remove-Item $tgz -Force
Get-Item (Join-Path $toolsDir '*.tar') | Where-Object { $_.FullName -ne $tar } | Move-Item -Destination $tar -Force
Get-ChocolateyUnzip -FileFullPath $tar -Destination $toolsDir | Out-Null
Remove-Item $tar -Force

# Zowe CLI only starts from a folder where Node.js finds it as @zowe/cli
New-Item (Split-Path -Parent $zoweDir) -ItemType Directory -Force | Out-Null
Move-Item (Join-Path $toolsDir 'package') $zoweDir

if (-not (Test-Path (Join-Path $zoweDir 'lib\main.js'))) { throw 'lib\main.js not found in the npm package' }

# No commands for the programs that come with the dependencies
Get-ChildItem $zoweDir -Filter '*.exe' -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }

Install-BinFile -Name 'zowe' -Path (Join-Path $toolsDir 'zowe.cmd')

# TEMPORARY: runs the new command in a window, for the launch test
Set-Content C:\run-zowe.cmd "@echo off`r`ntitle zowe`r`ncd /d C:\`r`necho ^> zowe --version`r`ncall zowe --version`r`necho ^> zowe plugins list`r`ncall zowe plugins list`r`necho ^> zowe zos-files upload file-to-data-set`r`ncall zowe zos-files upload file-to-data-set `"C:\no such file.txt`" `"TEST.DATA`" --host example.invalid --user a --password b 2>&1`r`necho exit code %errorlevel%`r`nstart /b cmd /c zowe --daemon`r`npause"
