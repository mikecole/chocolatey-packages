# Microsoft's Winsock control, which the program needs. The program is 32-bit, so this is too.
$ocx = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'MSWINSCK.OCX'
$system32 = if (Test-Path "$env:SystemRoot\SysWOW64") { "$env:SystemRoot\SysWOW64" } else { "$env:SystemRoot\System32" }
$regsvr32 = Join-Path $system32 'regsvr32.exe'

# The file that is registered as the control now, if any
function Get-RegisteredOcx {
  $classes = 'HKLM:\SOFTWARE\WOW6432Node\Classes', 'HKLM:\SOFTWARE\Classes'
  $classes | ForEach-Object { "$_\CLSID\{248DD896-BB45-11CF-9ABC-0080C7E7B78D}\InprocServer32" } |
    Where-Object { Test-Path $_ } | ForEach-Object { (Get-Item $_).GetValue('') } | Select-Object -First 1
}
