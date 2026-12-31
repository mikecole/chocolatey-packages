$ErrorActionPreference = 'Stop'

$bin = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'llvm-mingw\bin'

$path = Get-EnvironmentVariable -Name 'PATH' -Scope Machine -PreserveVariables
$kept = @($path -split ';' | Where-Object { $_.TrimEnd('\') -ne $bin }) -join ';'
if ($kept -ne $path) { Set-EnvironmentVariable -Name 'PATH' -Value $kept -Scope Machine }
