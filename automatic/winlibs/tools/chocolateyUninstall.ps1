$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folders = 'mingw32', 'mingw64' | ForEach-Object { Join-Path $toolsDir "$_\bin" }

# Read PATH without filling in variables such as %SystemRoot%, to write the rest back as it was
$key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Control\Session Manager\Environment')
$path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
$key.Close()

$kept = $path -split ';' | Where-Object { $folders -notcontains $_.TrimEnd('\') }
if (($kept -join ';') -ne $path) { Install-ChocolateyEnvironmentVariable -VariableName 'Path' -VariableValue ($kept -join ';') -VariableType 'Machine' }
