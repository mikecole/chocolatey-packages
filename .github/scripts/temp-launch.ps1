$ErrorActionPreference = 'Stop'
# Weylus also opens a console window. Bring the app's own window in front of it for the picture
$exe = "$env:ChocolateyInstall\lib\weylus\tools\weylus.exe"
Start-Process 'C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Weylus.lnk'
Start-Sleep -Seconds 6
Add-Type -Namespace W -Name U -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string c, string t); [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int z, uint f);'
$window = [W.U]::FindWindow([NullString]::Value, 'Weylus - 0.11.4')
[W.U]::SetWindowPos($window, [IntPtr](-1), 0, 0, 0, 0, 0x43) | Out-Null
