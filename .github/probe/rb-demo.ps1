(New-Object -ComObject Shell.Application).MinimizeAll()
rclone listremotes --long
$exe = 'C:\Program Files\Rclone Browser\RcloneBrowser.exe'
$p = Start-Process $exe -PassThru; Start-Sleep 5; $p.Refresh(); $p.CloseMainWindow(); $p.WaitForExit(5000)
$p = Start-Process $exe -PassThru; Start-Sleep 7
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms
Add-Type -Namespace M -Name N -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y); [DllImport("user32.dll")] public static extern void mouse_event(uint f,int x,int y,uint d,IntPtr e); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, int[] r);'
$p.Refresh(); $h = $p.MainWindowHandle; [M.N]::SetForegroundWindow($h)
$e = [Windows.Automation.AutomationElement]::FromHandle($h)
$e.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition) | ForEach-Object { "$($_.Current.ControlType.ProgrammaticName) '$($_.Current.Name)'" }
$r = $e.Current.BoundingRectangle; $x = [int]$r.X + 60; $y = [int]$r.Y + 95
[M.N]::SetCursorPos($x, $y); 1..2 | ForEach-Object { [M.N]::mouse_event(2, 0, 0, 0, [IntPtr]::Zero); [M.N]::mouse_event(4, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 80 }
Start-Sleep 4
Get-CimInstance Win32_Process -Filter "Name='rclone.exe'" | Select-Object -ExpandProperty CommandLine
