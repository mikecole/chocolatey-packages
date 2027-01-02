$ErrorActionPreference = 'Stop'

$folder = Join-Path (Get-ToolsLocation) 'ArchWSL'
$program = Join-Path $folder 'Arch.exe'
Uninstall-BinFile -Name 'Arch' -Path $program

# WSL keeps the user's Linux system next to the program, so that has to stay
if ((Test-Path -LiteralPath (Join-Path $folder 'ext4.vhdx')) -or (Test-Path -LiteralPath (Join-Path $folder 'rootfs'))) {
  Remove-Item -LiteralPath (Join-Path $folder 'rootfs.tar.gz') -Force -ErrorAction SilentlyContinue
  Write-Warning "Your Arch Linux system is still in $folder. To delete it with all its files, run: $program clean"
  return
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Arch Linux (ArchWSL).lnk" -Force -ErrorAction SilentlyContinue
'Arch.exe', 'rootfs.tar.gz' | ForEach-Object { Remove-Item -LiteralPath (Join-Path $folder $_) -Force -ErrorAction SilentlyContinue }
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder -Force }
