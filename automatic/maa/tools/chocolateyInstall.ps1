$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has MAA for 64-bit Windows only.' }

# MAA writes its settings next to the program, so it needs a folder that users can write to
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'MAA'
$unpacked = Join-Path $tools 'unpacked'

# MAA updates itself, so it can be newer than this package
$dll = Join-Path $folder 'MAA.dll'
if ((Test-Path -LiteralPath $dll) -and -not $env:ChocolateyForce) {
  $info = (Get-Item -LiteralPath $dll).VersionInfo
  $installed = [version] "$($info.FileMajorPart).$($info.FileMinorPart).$($info.FileBuildPart)"
  if ($installed -gt [version] $env:ChocolateyPackageVersion) {
    Write-Host "MAA $installed is already installed, which is newer than this package. Leaving it as it is."
    Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8
    return
  }
}

$packageArgs = @{
  packageName    = 'maa'
  fileFullPath   = Join-Path $tools 'maa.zip'
  url64bit       = 'https://github.com/MaaAssistantArknights/MaaAssistantArknights/releases/download/v6.24.0/MAA-v6.24.0-win-x64.zip'
  checksum64     = 'd0f0c9db8b49d0114547d759b2ca345962522aa465ffa701eb5fd14e871ff7b7'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
if (-not (Test-Path -LiteralPath (Join-Path $unpacked 'MAA.exe'))) { throw 'The download has unexpected contents' }

# Close a running MAA. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'MAA.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process MAA, MAA.Updater -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing MAA.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

# Remove the previous version, but keep the settings and data
if (Test-Path -LiteralPath $folder) {
  Get-ChildItem -LiteralPath $folder -Force | Where-Object { $_.Name -notin 'config', 'data' } | Remove-Item -Recurse -Force
}
New-Item -ItemType Directory -Path $folder -Force | Out-Null
Copy-Item -Path (Join-Path $unpacked '*') -Destination $folder -Recurse -Force
Remove-Item -LiteralPath $unpacked -Recurse -Force
Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\MAA.lnk" -TargetPath (Join-Path $folder 'MAA.exe') -WorkingDirectory $folder
