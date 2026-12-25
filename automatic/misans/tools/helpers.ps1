$fontsKey = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
$fontsFolder = [Environment]::GetFolderPath('Fonts')

# Tells Windows and the running programs about a font right away, so that no restart is needed
if (-not ('MiSansPackage.Fonts' -as [type])) {
  Add-Type -Namespace MiSansPackage -Name Fonts -MemberDefinition @'
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)] public static extern int AddFontResource(string path);
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)] public static extern bool RemoveFontResource(string path);
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
'@
}
function Send-FontChange { [MiSansPackage.Fonts]::PostMessage([IntPtr] 0xffff, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null }

function Remove-MiSans {
  foreach ($font in Get-ChildItem $fontsFolder -Filter 'MiSans-*.ttf') {
    while ([MiSansPackage.Fonts]::RemoveFontResource($font.FullName)) { }
    Remove-ItemProperty $fontsKey -Name "$($font.BaseName) (TrueType)" -ErrorAction SilentlyContinue
    try { Remove-Item $font.FullName -Force }
    catch { throw "$($font.Name) is in use. Restart Windows, then try again." }
  }
  Send-FontChange
}
