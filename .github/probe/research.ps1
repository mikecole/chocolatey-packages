# Test only: looks at the XnView downloads
$ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[Text.Encoding]::UTF8
$b='https://download.xnview.com/versions/XnView_Classic'
Set-Location $env:TEMP
Write-Host '== old nuspec'
curl.exe -sL -o old.zip https://community.chocolatey.org/api/v2/package/XnView/2.52.2; Expand-Archive old.zip old -Force; Get-Content old\*.nuspec -Encoding UTF8 | Write-Host
Write-Host '== listing'
$h=curl.exe -sL "$b/"; ($h | Out-String) -split 'href=' | ForEach-Object { ($_ -split '>')[0] } | Select-Object -Last 60 | Write-Host
Write-Host '== checksums'
$c=curl.exe -sL "$b/XnView_Classic-CHECKSUMS.txt"; $c | Select-Object -First 5 | Write-Host; '...' ; $c | Select-String '2\.52\.[27]' | Write-Host
foreach ($u in 'https://www.xnview.com/en/xnview-classic/','https://www.xnview.com/en/xnview/','https://www.xnview.com/wiki/index.php/XnView_User_Guide','https://newsgroup.xnview.com/viewforum.php?f=35','https://newsgroup.xnview.com/viewforum.php?f=36','https://www.xnview.com/en/licence/','https://www.xnview.com/en/license/','https://www.xnview.com/wiki/','https://download.xnview.com/XnView-win-full.exe') {
  Write-Host (curl.exe -sIL -o NUL -m 40 -A 'Mozilla/5.0' -w '%{http_code} %{size_download} %{url_effective}' $u) $u }
Write-Host '== page'
$p=(curl.exe -sL -A 'Mozilla/5.0' https://www.xnview.com/en/xnview-classic/ | Out-String); [regex]::Matches($p,'href="([^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique | Write-Host
($p -replace '(?s)<script.*?</script>|<style.*?</style>','' -replace '<[^>]+>',' ' -replace '\s+',' ') | Write-Host
function Keys { Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object DisplayName -like 'XnView*' | Select-Object PSPath,DisplayName,DisplayVersion,Publisher,InstallLocation,UninstallString,QuietUninstallString | Format-List | Out-String | Write-Host }
foreach ($v in '2.52.2','2.52.7') {
  Write-Host "== $v"
  curl.exe -sL -o "x$v.exe" -w '%{http_code} %{size_download}' "$b/XnView_Classic-$v-win-full.exe" | Write-Host
  Get-FileHash "x$v.exe" | Select-Object -ExpandProperty Hash | Write-Host
  (Get-Item "x$v.exe").VersionInfo | Select-Object FileDescription,FileVersion,ProductVersion,CompanyName | Format-List | Out-String | Write-Host
  Get-AuthenticodeSignature "x$v.exe" | Select-Object Status,@{n='s';e={$_.SignerCertificate.Subject}} | Format-List | Out-String | Write-Host
  $q=Start-Process ".\x$v.exe" "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=$env:TEMP\l$v.log" -PassThru; $q.WaitForExit(180000) | Write-Host; Write-Host "exit $($q.ExitCode)"
  Keys
  Get-Process | Where-Object Name -like '*xnview*' | Write-Host
}
Get-Content "l2.52.7.log" | Select-String 'task|dest filename|registry|Creating|language|icon' | Select-Object -First 60 | ForEach-Object { "$_".Substring(0,[Math]::Min(200,"$_".Length)) } | Write-Host
$d=(Get-ItemProperty 'HKLM:\SOFTWARE\*\Microsoft\Windows\CurrentVersion\Uninstall\XnView*').InstallLocation | Select-Object -First 1
Get-ChildItem $d | Select-Object Name,Length | Format-Table -Auto | Out-String | Write-Host
Get-ChildItem $d -Recurse -Include *licen*,*readme*,*whatsnew*,*.txt | ForEach-Object { Write-Host "== $($_.FullName)"; Get-Content $_.FullName -TotalCount 90 | Write-Host }
Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu\Programs","$env:PUBLIC\Desktop","$env:USERPROFILE\Desktop","$env:APPDATA\Microsoft\Windows\Start Menu\Programs" -Recurse -Filter *Xn* | Select-Object -Expand FullName | Write-Host
exit 0
