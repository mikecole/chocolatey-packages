# Shared by the install and uninstall scripts

$distro = 'NixOS'
$env:WSL_UTF8 = '1'   # wsl.exe otherwise writes UTF-16, which PowerShell misreads

function Get-WslExe {
  # From 32-bit PowerShell, System32 is redirected and has no wsl.exe
  foreach ($folder in 'Sysnative', 'System32') {
    $exe = Join-Path $env:SystemRoot "$folder\wsl.exe"
    if (Test-Path $exe) { return $exe }
  }
}

function Test-Distro {
  # WSL registers distributions per user. Unlike wsl --list, this works in any language and starts nothing.
  $names = Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss' -ErrorAction SilentlyContinue |
    ForEach-Object { $_.GetValue('DistributionName') }
  $names -contains $distro
}
