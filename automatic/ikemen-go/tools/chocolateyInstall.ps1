$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Ikemen GO is only available for 64-bit Windows.' }

# Ikemen GO saves its settings next to the program, and users add characters there, so it needs a folder that users can write to
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path (Get-ToolsLocation) 'Ikemen-GO'
$unpacked = Join-Path $tools 'unpacked'

$packageArgs = @{
  packageName    = 'ikemen-go'
  url64bit       = 'https://github.com/ikemen-engine/Ikemen-GO/releases/download/v1.0.0/Ikemen_GO-v1.0.0-windows.zip'
  checksum64     = '9338eaeb68599ceb13b0867819a091ea3f92eba58077e800b4540b7a1f9c3731'
  checksumType64 = 'sha256'
  unzipLocation  = $unpacked
}

Install-ChocolateyZipPackage @packageArgs
if (-not (Test-Path -LiteralPath (Join-Path $unpacked 'Ikemen_GO.exe'))) { throw 'The download has unexpected contents' }

# Close a running Ikemen GO. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'Ikemen_GO.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process Ikemen_GO -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program }
  if ($running) {
    Write-Warning 'Closing Ikemen GO.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

# Remember the files of the engine, to leave those that the user added or changed when it is uninstalled
$root = (Get-Item -LiteralPath $unpacked).FullName.Length + 1
$list = Get-ChildItem -LiteralPath $unpacked -Recurse -File -Force | ForEach-Object { "$((Get-FileHash -LiteralPath $_.FullName).Hash) $($_.FullName.Substring($root))" }
Set-Content -LiteralPath (Join-Path $tools 'files.txt') -Value $list -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tools 'folder.txt') -Value $folder -Encoding UTF8

# Keep the user's list of characters and stages
New-Item -ItemType Directory -Path $folder -Force | Out-Null
if (Test-Path -LiteralPath (Join-Path $folder 'data\select.def')) { Remove-Item -LiteralPath (Join-Path $unpacked 'data\select.def') -Force -ErrorAction SilentlyContinue }
Copy-Item -Path (Join-Path $unpacked '*') -Destination $folder -Recurse -Force
Remove-Item -LiteralPath $unpacked -Recurse -Force

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Ikemen GO.lnk" -TargetPath (Join-Path $folder 'Ikemen_GO.exe') -WorkingDirectory $folder
