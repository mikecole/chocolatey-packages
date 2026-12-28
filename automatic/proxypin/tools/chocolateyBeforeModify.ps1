$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$settings = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
$running = @(Get-Process ProxyPin -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" })

# While it records, ProxyPin is the proxy server of Windows. Find out if that is the case.
$port = if ((Get-ItemProperty $settings).ProxyServer -match '^(?:https?=)?(?:http://)?(?:127\.0\.0\.1|localhost):(\d+)/?(?:;|$)') { [int]$Matches[1] }
$listeners = @(if ($port) { Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue })
$isOurs = $port -and $(if ($listeners) { $listeners[0].OwningProcess -in $running.Id } else { $port -eq 9099 })

# A running ProxyPin keeps its program files in use
if ($running) {
  Write-Warning 'Closing ProxyPin.'
  $running | ForEach-Object { $_.CloseMainWindow() } | Out-Null
  $running | Wait-Process -Timeout 5 -ErrorAction SilentlyContinue
  $running | Where-Object { -not $_.HasExited } | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# Without ProxyPin, this setting would leave Windows without internet, and the next version couldn't be downloaded
if ($isOurs -and (Get-ItemProperty $settings).ProxyEnable -eq 1) {
  Write-Warning 'Turning off the proxy server of ProxyPin in the Windows settings.'
  Set-ItemProperty $settings -Name ProxyEnable -Value 0

  # Tell the running programs, and let this Chocolatey process read the setting again
  $wininet = Add-Type -Name ProxyPinSettings -Namespace Chocolatey -PassThru -MemberDefinition '[DllImport("wininet.dll")] public static extern bool InternetSetOption(IntPtr handle, int option, IntPtr buffer, int length);'
  foreach ($option in 39, 37) { $null = $wininet::InternetSetOption([IntPtr]::Zero, $option, [IntPtr]::Zero, 0) }
  [Net.WebRequest]::DefaultWebProxy = [Net.WebRequest]::GetSystemWebProxy()
}
