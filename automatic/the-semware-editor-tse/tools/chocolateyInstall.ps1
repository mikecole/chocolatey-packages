$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"
Assert-TseClosed

$setupDir = Join-Path $toolsDir 'setup'
$packageArgs = @{
  packageName   = 'the-semware-editor-tse'
  url           = 'https://semware.com/files/tse-pro-install/tse-setup-4.50.32.zip'
  checksum      = 'a45f95497c43d58e4d189e2fb3bb259bc4a374e4698a8ef7773f73889b371c57'
  checksumType  = 'sha256'
  unzipLocation = $setupDir
}

Install-ChocolateyZipPackage @packageArgs

$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }

$files = Read-TseList
$before = @(Get-TseFiles)
$program = Join-Path $tseFolder 'g32.exe'
$started = Get-Date

Write-Host 'Answering the questions of the TSE setup with AutoHotkey. Leave its window alone while it runs.'
$arguments = '/ErrorStdOut "{0}" "{1}" "{2}"' -f "$toolsDir\install.ahk", "$setupDir\tse.exe", $tseFolder
$process = Start-Process $autoHotkey $arguments -PassThru
$null = $process.Handle
if (-not $process.WaitForExit(300000)) {
  $process | Stop-Process -Force
  Get-Process tse -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$setupDir\*" } | Stop-Process -Force
  throw 'The TSE setup did not finish within 5 minutes'
}
if ($process.ExitCode -ne 0) { throw "The TSE setup did not finish (AutoHotkey exit code $($process.ExitCode))" }

$log = Get-Item -LiteralPath (Join-Path $tseFolder 'install.log') -ErrorAction SilentlyContinue
if (-not (Test-Path -LiteralPath $program) -or -not $log -or $log.LastWriteTime -lt $started) { throw "The TSE setup closed without installing to $tseFolder" }

# Remember what the setup installed, so that the uninstall can leave the user's own files alone. The backup folders
# can hold files that the user changed, so only count the programs and logs in there.
$installed = @(Get-TseFiles | Where-Object { $files.ContainsKey($_) -or $before -notcontains $_ } |
    Where-Object { $_ -notmatch '^bak\d+\\' -or $_ -match '\.(exe|dll|log)$' })
$installed | ForEach-Object { '{0} {1}' -f (Get-FileHash -LiteralPath (Join-Path $tseFolder $_) -Algorithm SHA256).Hash, $_ } |
  Set-Content -LiteralPath $tseList -Encoding UTF8

Remove-Item -LiteralPath $setupDir -Recurse -Force -ErrorAction SilentlyContinue

Install-ChocolateyShortcut -ShortcutFilePath $tseShortcut -TargetPath $program -WorkingDirectory $env:USERPROFILE
Install-BinFile -Name 'g32' -Path $program -UseStart
Install-BinFile -Name 'e32' -Path (Join-Path $tseFolder 'e32.exe')
