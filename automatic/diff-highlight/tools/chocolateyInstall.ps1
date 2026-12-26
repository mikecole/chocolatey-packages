$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$source = 'https://raw.githubusercontent.com/git/git/v2.54.0/contrib/diff-highlight'
$moduleChecksum = 'ea6412c51b2ef54596aebb351ddf6bdee06f4b9069d2a8f4e3984e6484cb38d9'
$mainChecksum = '5deaf2ee0ae0f0d7b843a97821ce4acec3797caa4162901fc4468b4e6749eea0'

# The script runs with the Perl that comes with Git for Windows
$gitDir = 'HKLM:\SOFTWARE\GitForWindows', 'HKCU:\SOFTWARE\GitForWindows', 'HKLM:\SOFTWARE\WOW6432Node\GitForWindows' |
  ForEach-Object { (Get-ItemProperty $_ -ErrorAction SilentlyContinue).InstallPath } |
  Where-Object { $_ -and (Test-Path (Join-Path $_ 'usr\bin\perl.exe')) } |
  Select-Object -First 1
if (-not $gitDir) { throw 'Could not find the Perl of Git for Windows. Install Git for Windows, not MinGit or its portable version.' }

$module = Join-Path $toolsDir 'DiffHighlight.pm'
$main = Join-Path $toolsDir 'diff-highlight.perl'
Get-ChocolateyWebFile -PackageName 'diff-highlight' -FileFullPath $module -Url "$source/DiffHighlight.pm" -Checksum $moduleChecksum -ChecksumType 'sha256'
Get-ChocolateyWebFile -PackageName 'diff-highlight' -FileFullPath $main -Url "$source/diff-highlight.perl" -Checksum $mainChecksum -ChecksumType 'sha256'

# Git's own Makefile builds the script in the same way, by joining the two files
$script = Join-Path $toolsDir 'diff-highlight'
[IO.File]::WriteAllText($script, "#!/usr/bin/perl`n" + [IO.File]::ReadAllText($module) + [IO.File]::ReadAllText($main))
Remove-Item $module, $main

Install-BinFile -Name 'diff-highlight' -Path (Join-Path $gitDir 'usr\bin\perl.exe') -Command $script
