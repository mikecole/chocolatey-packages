$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Umi-OCR is only available for 64-bit Windows.' }

# Umi-OCR writes its settings next to the program, so it needs a folder that users can write to
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'Umi-OCR'
$unpacked = Join-Path $tools 'unpacked'

$packageArgs = @{
  packageName    = 'umi-ocr'
  fileFullPath   = Join-Path $tools 'umi-ocr.7z'
  url64bit       = 'https://github.com/hiroi-sora/Umi-OCR/releases/download/v2.1.5/Umi-OCR_Rapid_v2.1.5.7z.exe'
  checksum64     = '659c55896c32a5e019dc7bde1713d0e5c73186a2c653bed84c4480fa1795b722'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$new = @(Get-ChildItem -LiteralPath $unpacked -Directory)
if ($new.Count -ne 1 -or -not (Test-Path -LiteralPath (Join-Path $new[0].FullName 'Umi-OCR.exe'))) { throw 'The download has unexpected contents' }

# Close a running Umi-OCR. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'Umi-OCR.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process Umi-OCR, RapidOCR-json -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Umi-OCR.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

# Remove the previous version, but keep the settings, logs and plugins
if (Test-Path -LiteralPath $folder) {
  Get-ChildItem -LiteralPath $folder -Force | Where-Object { $_.Name -ne 'UmiOCR-data' } | Remove-Item -Recurse -Force
  Get-ChildItem -LiteralPath (Join-Path $folder 'UmiOCR-data') -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notin '.settings', '.pre_settings', 'logs', 'plugins' } | Remove-Item -Recurse -Force
}
New-Item -ItemType Directory -Path $folder -Force | Out-Null
Copy-Item -Path (Join-Path $new[0].FullName '*') -Destination $folder -Recurse -Force
Remove-Item -LiteralPath $unpacked -Recurse -Force
Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Umi-OCR.lnk" -TargetPath (Join-Path $folder 'Umi-OCR.exe') -WorkingDirectory $folder
