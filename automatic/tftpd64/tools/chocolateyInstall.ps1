$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Tftpd64 is only available for 64-bit Windows.' }

# Tftpd64 writes its settings next to the program, so it needs a folder that users can write to
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'Tftpd64'
$unpacked = Join-Path $tools 'unpacked'

$packageArgs = @{
  packageName    = 'tftpd64'
  url64bit       = 'https://github.com/PJO2/tftpd64/releases/download/v4.74/tftpd64_portable_v4.74.zip'
  checksum64     = '3ad38a71c0d7d42915429f8f02945e27bcf88161ad1028980d1364af8f76bf22'
  checksumType64 = 'sha256'
  unzipLocation  = $unpacked
}

Install-ChocolateyZipPackage @packageArgs
if (-not (Test-Path -LiteralPath (Join-Path $unpacked 'tftpd64.exe'))) { throw 'The download has unexpected contents' }

# Close a running Tftpd64. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'tftpd64.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process tftpd64 -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program }
  if ($running) {
    Write-Warning 'Closing Tftpd64.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

# Keep the settings of an earlier version
New-Item -ItemType Directory -Path $folder -Force | Out-Null
if (Test-Path -LiteralPath (Join-Path $folder 'tftpd32.ini')) { Remove-Item -LiteralPath (Join-Path $unpacked 'tftpd32.ini') -Force -ErrorAction SilentlyContinue }
Copy-Item -Path (Join-Path $unpacked '*') -Destination $folder -Recurse -Force
Remove-Item -LiteralPath $unpacked -Recurse -Force
Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Tftpd64.lnk" -TargetPath (Join-Path $folder 'tftpd64.exe') -WorkingDirectory $folder
