function Get-HFSExplorerKey { @(Get-UninstallRegistryKey -SoftwareName 'HFSExplorer *' | Where-Object { $_.PSChildName -eq 'HFSExplorer' }) }

# HFSExplorer's uninstaller asks for confirmation, even in silent mode, and its installer does the same when it
# finds an installed version. So this does what the uninstaller does, but without the questions.
function Uninstall-HFSExplorer($Key) {
  $uninstaller = $Key.UninstallString.Trim('"')
  if ((Split-Path -Leaf $uninstaller) -ne 'uninst.exe') { throw "Unexpected uninstall command: $($Key.UninstallString)" }
  $folder = Split-Path -Parent $uninstaller

  Get-Process hfsexplorer -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" } | Stop-Process -Force

  $classes = 'Registry::HKEY_CLASSES_ROOT'
  foreach ($type in @{ Extension = '.dmg'; Id = 'CatacombaeHFSExplorer.DMGFile' }, @{ Extension = '.cdr'; Id = 'CatacombaeHFSExplorer.CDRFile' }) {
    $extension = Get-Item "$classes\$($type.Extension)" -ErrorAction SilentlyContinue
    if ($extension -and $extension.GetValue('') -eq $type.Id) {
      # The installer saved the program that opened these files before
      $before = $extension.GetValue('backup_val')
      if ($before) {
        Set-Item $extension.PSPath $before
        Remove-ItemProperty $extension.PSPath 'backup_val'
      } else {
        Remove-Item $extension.PSPath -Recurse
      }
    }
    Remove-Item "$classes\$($type.Id)" -Recurse -ErrorAction SilentlyContinue
  }

  foreach ($name in 'bin', 'doc', 'lib', 'res', 'LICENSE.txt', 'HFSExplorer.url', 'uninst.exe') {
    $path = Join-Path $folder $name
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
  }
  if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder }

  $startMenu = $Key.'NSIS:StartMenuDir'
  if ($startMenu) {
    $path = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) $startMenu
    if (Test-Path "$path\HFSExplorer.lnk") { Remove-Item -LiteralPath $path -Recurse -Force }
  }

  Remove-Item $Key.PSPath -Recurse
}
