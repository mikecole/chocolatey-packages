# The release notes cover the main window at the first start, so start it twice
$lnk = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Joystick Gremlin.lnk"
Start-Process $lnk; Start-Sleep 15; Get-Process joystick_gremlin | Stop-Process -Force; Start-Sleep 2; Start-Process $lnk
