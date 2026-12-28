# Test only: the icon, and closing XnView before an update
$ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[Text.Encoding]::UTF8
Set-Location $env:TEMP
curl.exe -sL -A 'Mozilla/5.0' -m 30 -o best https://www.xnview.com/assets/img/app-xnview-512.png
Write-Host 'BEGIN best'; [Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\best")) -split '(.{4000})' | Where-Object { $_ } | Write-Host; Write-Host 'END best'
Add-Type -Namespace W -Name U -MemberDefinition @'
public delegate bool P(IntPtr h, IntPtr l);
[DllImport("user32.dll")] public static extern bool EnumWindows(P p, IntPtr l);
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] public static extern bool IsWindowEnabled(IntPtr h);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, System.Text.StringBuilder s, int n);
'@
function Windows($id) { $script:o=@(); [W.U]::EnumWindows({ param($h,$l) $q=[uint32]0; [void][W.U]::GetWindowThreadProcessId($h,[ref]$q); if ($q -eq $id -and [W.U]::IsWindowVisible($h)) { $t=New-Object Text.StringBuilder 200; $c=New-Object Text.StringBuilder 200; [void][W.U]::GetWindowText($h,$t,200); [void][W.U]::GetClassName($h,$c,200); $script:o+="  $h [$c] '$t' enabled $([W.U]::IsWindowEnabled($h))" }; $true }, [IntPtr]::Zero) | Out-Null; $script:o | Write-Host }
function V { Write-Host "installed: $((Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\XnView_is1' -ErrorAction SilentlyContinue).DisplayVersion), running: $([bool](Get-Process xnview -ErrorAction SilentlyContinue))" }
$exe='C:\Program Files (x86)\XnView\xnview.exe'
curl.exe -sL -o old.exe https://download.xnview.com/versions/XnView_Classic/XnView_Classic-2.52.2-win-full.exe
Start-Process .\old.exe '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-' -Wait; V
$r=Start-Process $exe -PassThru; Start-Sleep 6; $r.Refresh(); Write-Host "first start: main window $($r.MainWindowHandle) '$($r.MainWindowTitle)'"; Windows $r.Id
foreach ($k in 1..4) { if (-not $r.HasExited) { Write-Host "CloseMainWindow: $($r.CloseMainWindow())"; Start-Sleep 4; $r.Refresh(); if (-not $r.HasExited) { Windows $r.Id } } }
if (-not $r.HasExited) { $r.Kill() }; Start-Sleep 1
$r=Start-Process $exe -PassThru; Start-Sleep 6; $r.Refresh(); Write-Host "second start: '$($r.MainWindowTitle)'"; Windows $r.Id
New-Item pk -ItemType Directory -Force | Out-Null; choco pack "$env:GITHUB_WORKSPACE\automatic\XnView\XnView.nuspec" --outputdirectory pk | Out-Null
$src="$pwd\pk;https://community.chocolatey.org/api/v2/"
Write-Host '== upgrade while running'
choco upgrade XnView -y --no-progress --source $src | Select-Object -Last 14 | Write-Host; Write-Host "exit $LASTEXITCODE"; V
Get-Process xnview -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
choco upgrade XnView -y --no-progress --source $src | Select-Object -Last 4 | Write-Host; Write-Host "exit $LASTEXITCODE"; V
Write-Host '== uninstall next to XnView MP, while running'
$r=Start-Process $exe -PassThru; Start-Sleep 6; Windows $r.Id
$f='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\XnViewMP_is1'; New-Item $f -Force | Out-Null; Set-ItemProperty $f DisplayName 'XnViewMP 1.9.0'; Set-ItemProperty $f UninstallString '"C:\none.exe"'
choco uninstall XnView -y | Select-Object -Last 10 | Write-Host; Write-Host "exit $LASTEXITCODE"; V
Write-Host "MP entry kept: $(Test-Path $f); folder left: $(Test-Path 'C:\Program Files (x86)\XnView')"
exit 0
