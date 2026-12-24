$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Lightable*'
if ($keys.Count -eq 0) {
  Write-Warning 'Lightable is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$exe = $Matches[1]

# Lightable always asks "are you sure" and then says that it is done. It has no option to turn that off,
# so press the first button (OK) of the message boxes that this process shows.
Add-Type -Namespace LightablePackage -Name MessageBox -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string className, string title);
[DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint processId);
[DllImport("user32.dll")] static extern bool PostMessage(IntPtr window, uint message, IntPtr w, IntPtr l);
public static void PressFirstButton(uint processId) {
  IntPtr box = IntPtr.Zero;
  while ((box = FindWindowEx(IntPtr.Zero, box, "#32770", null)) != IntPtr.Zero) {
    uint owner;
    GetWindowThreadProcessId(box, out owner);
    IntPtr button = owner == processId ? FindWindowEx(box, IntPtr.Zero, "Button", null) : IntPtr.Zero;
    if (button != IntPtr.Zero) PostMessage(button, 0x00F5, IntPtr.Zero, IntPtr.Zero);
  }
}
'@

Write-Host 'Uninstalling Lightable'
$process = Start-Process $exe '--uninstall' -PassThru
for ($i = 0; $i -lt 60 -and -not $process.HasExited; $i++) {
  Start-Sleep -Seconds 1
  [LightablePackage.MessageBox]::PressFirstButton($process.Id)
}
if (-not $process.HasExited) {
  $process | Stop-Process -Force
  throw 'Lightable did not finish uninstalling within a minute'
}

# It removes its own folder a moment after it has closed
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $exe); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $exe) { throw "Lightable did not uninstall: $exe is still there. If Lightable is open, close it and try again." }
