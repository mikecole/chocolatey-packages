Start-Process "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Defold.lnk"
# Without a graphics card, Defold asks whether to go on without its scene editor. Answer yes
$shell = New-Object -ComObject WScript.Shell
for ($i = 0; $i -lt 40; $i++) {
  Start-Sleep 1
  if ($shell.AppActivate('Insufficient OpenGL Support')) { Start-Sleep 2; $shell.SendKeys('{ENTER}'); break }
}
