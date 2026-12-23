$ErrorActionPreference = 'Stop'

. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"
Assert-TseClosed

Uninstall-BinFile -Name 'g32' -Path (Join-Path $tseFolder 'g32.exe')
Uninstall-BinFile -Name 'e32' -Path (Join-Path $tseFolder 'e32.exe')
Remove-Item -LiteralPath $tseShortcut -Force -ErrorAction SilentlyContinue

if (-not (Test-Path -LiteralPath $tseFolder)) {
  Write-Warning 'TSE is already uninstalled'
  return
}

# TSE's own uninstaller asks questions and doesn't spare the user's macros, so remove the files that the setup
# installed. Keep the ones that a user can edit and has changed.
$editable = '.s', '.si', '.ui', '.cfg', '.ini', '.txt', '.dat', '.lex', '.syn'
$files = Read-TseList
foreach ($path in $files.Keys) {
  $full = Join-Path $tseFolder $path
  if (-not (Test-Path -LiteralPath $full)) { continue }
  if ($editable -contains [IO.Path]::GetExtension($path) -and (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash -ne $files[$path]) { continue }
  Remove-Item -LiteralPath $full -Force
}

# The lists of recent files and folders that TSE writes, and this package's own list
foreach ($name in 'tsehist.dat', 'tsefiles.dat', 'tsestate.dat', 'tsecd.dat') {
  Remove-Item -LiteralPath (Join-Path $tseFolder $name) -Force -ErrorAction SilentlyContinue
}
Remove-Item -LiteralPath $tseList -Force -ErrorAction SilentlyContinue

# Folders that are empty now, the deepest first
Get-ChildItem -LiteralPath $tseFolder -Recurse -Force -Directory | Sort-Object { $_.FullName.Length } -Descending |
  Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } | Remove-Item -Force

$kept = @(Get-TseFiles)
if ($kept) {
  Write-Host "Kept $($kept.Count) of your own files in ${tseFolder}:"
  $kept | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" }
} else {
  Remove-Item -LiteralPath $tseFolder -Recurse -Force
}
