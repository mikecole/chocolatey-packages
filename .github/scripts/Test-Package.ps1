<#
.SYNOPSIS
    Packs a package from this repository and test-installs and uninstalls it, roughly the way the
    Chocolatey Community Repository's package verifier does.

.DESCRIPTION
    Used by .github/workflows/test-package.yml on a GitHub-hosted Windows runner. It:
      1. Packs <Package>.nuspec into a temporary folder.
      2. Installs that exact version (dependencies come from the community repository).
      3. Fails if the install doesn't finish within the timeout, which usually means an installer
         is waiting on a dialog, and saves a screenshot.
      4. Reports any new process with a window after the install (e.g. the app opening itself).
      5. Launches the app, waits, takes a screenshot and closes it again. It launches -Launch if
         given, otherwise the first Start menu or desktop shortcut the install added.
      6. Installs it again over the existing install (choco install --force), as an upgrade would run
         the installer, with the same timeout. This doesn't test upgrading from an older version.
      7. Unless -SkipUpgrade is given, upgrades to a copy of the package with a lower version number, as
         when the app has updated itself past the package, and reports whether that installed the app
         again or left it alone. If there is no previous version for step 10, it does the same with a
         higher version number.
      8. Uninstalls the package, with the same timeout.
      9. Compares the machine with how it was before the install. Fails if an uninstall entry, a
         shortcut, a startup entry, the package's lib folder or a folder with program files (.exe or
         .dll) is left. Other left-overs are only a warning, because some apps keep settings on
         purpose, and Windows adds some itself: folders, file types and other class registrations,
         App Paths, services and scheduled tasks.
     10. Unless -SkipUpgrade is given, installs the previous version of the app, upgrades it with the
         package, and uninstalls it. The previous version is the last lower one on the community
         repository. For a new package, it is a copy of the package with the download of the previous
         release on GitHub. Fails if the upgrade fails or the old version is still there afterwards.
         Without a previous version, or if that doesn't install, it says that this wasn't tested.
    Before all of that, it removes the Chocolatey extensions that come with GitHub's runners. The
    package verifier doesn't have them, so a package that uses one without depending on it has to
    fail here.
    The package's direct dependencies are installed before the comparison starts, because they
    stay installed when the package is uninstalled.
    Screenshots and the Chocolatey log go to $OutputDir for upload as an artifact. Each screenshot
    is also printed to the log as a base64 JPEG between "BEGIN SCREENSHOT <name>" and
    "END SCREENSHOT <name>" lines, so it can be read from the job log without downloading the
    artifact.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Package,
    [string] $PackageParameters = '',
    [int]    $TimeoutMinutes = 10,
    [string] $Launch = '',
    [int]    $LaunchWaitSeconds = 15,
    [switch] $SkipUpgrade,
    [string] $OutputDir = (Join-Path ([IO.Path]::GetTempPath()) 'test-package')
)

$ErrorActionPreference = 'Stop'
$repoRoot  = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$summary   = $env:GITHUB_STEP_SUMMARY
$failures  = [System.Collections.Generic.List[string]]::new()
New-Item -ItemType Directory -Force $OutputDir | Out-Null

# Only for looking up releases, so don't pass it on to the programs that are tested
$githubToken = $env:GITHUB_API_TOKEN
Remove-Item Env:GITHUB_API_TOKEN -ErrorAction SilentlyContinue

function Write-Summary([string] $Text) {
    Write-Host $Text
    if ($summary) { Add-Content -Path $summary -Value $Text }
}

function Save-Screenshot([string] $Name) {
    # Best effort: needs an interactive desktop, which GitHub-hosted runners normally have.
    try {
        Add-Type -AssemblyName System.Windows.Forms, System.Drawing
        $bounds = [System.Windows.Forms.SystemInformation]::VirtualScreen
        $bitmap = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        $graphics.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
        $path = Join-Path $OutputDir $Name
        $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        Write-ScreenshotToLog $bitmap $Name
        $graphics.Dispose(); $bitmap.Dispose()
        Write-Host "Screenshot saved: $path"
    } catch {
        Write-Warning "Could not take a screenshot: $($_.Exception.Message)"
    }
}

function Write-ScreenshotToLog([System.Drawing.Bitmap] $Bitmap, [string] $Name, [int] $MaxWidth = 1280) {
    # A downscaled JPEG as base64, in a collapsed log group
    $scale = [Math]::Min(1.0, $MaxWidth / $Bitmap.Width)
    $width = [int]($Bitmap.Width * $scale); $height = [int]($Bitmap.Height * $scale)
    $small = New-Object System.Drawing.Bitmap $width, $height
    $g = [System.Drawing.Graphics]::FromImage($small)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($Bitmap, 0, 0, $width, $height)
    $jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
    $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters 1
    $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 70L
    $stream = New-Object System.IO.MemoryStream
    $small.Save($stream, $jpeg, $encoderParams)
    $g.Dispose(); $small.Dispose()
    $base64 = [Convert]::ToBase64String($stream.ToArray())
    $stream.Dispose()

    Write-Host "::group::Screenshot $Name as base64 JPEG ($width x $height)"
    Write-Host "BEGIN SCREENSHOT $Name"
    for ($i = 0; $i -lt $base64.Length; $i += 1000) {
        Write-Host $base64.Substring($i, [Math]::Min(1000, $base64.Length - $i))
    }
    Write-Host "END SCREENSHOT $Name"
    Write-Host '::endgroup::'
}

function Get-Shortcuts {
    $folders = 'CommonPrograms', 'Programs', 'CommonDesktopDirectory', 'DesktopDirectory' |
        ForEach-Object { [Environment]::GetFolderPath($_) } | Where-Object { $_ -and (Test-Path $_) }
    @(Get-ChildItem -Path $folders -Recurse -Filter '*.lnk' -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName)
}

function Get-InstallState {
    # What an install normally adds and an uninstall should remove. Keys are unique, values are for display.
    $entries = @{}
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName } |
        ForEach-Object { $entries[$_.PSPath] = $_.DisplayName }

    $toolsLocation = if ($env:ChocolateyToolsLocation) { $env:ChocolateyToolsLocation } else { "$env:SystemDrive\tools" }
    $parents = $env:ProgramFiles, ${env:ProgramFiles(x86)}, "$env:LOCALAPPDATA\Programs", $toolsLocation |
        Where-Object { $_ -and (Test-Path $_) }
    $folders = @(if ($parents) { Get-ChildItem -Path $parents -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -ne "$env:LOCALAPPDATA\Programs\Common" } |   # Windows creates this one itself
        Select-Object -ExpandProperty FullName })

    # Settings folders, only one level deep
    $dataParents = $env:APPDATA, $env:LOCALAPPDATA, "$env:USERPROFILE\AppData\LocalLow", $env:ProgramData, $env:USERPROFILE,
        [Environment]::GetFolderPath('MyDocuments') | Where-Object { $_ -and (Test-Path $_) }
    $data = @(Get-ChildItem -Path $dataParents -Directory -Force -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName)

    $startup, $registrations = Get-RegistryState
    @{ Entries = $entries; Folders = $folders; Shortcuts = @(Get-Shortcuts); Data = $data; Startup = $startup; Registrations = $registrations }
}

function Get-RegistryState {
    # Two sets: what starts with Windows, and file types, protocols and other registrations.
    # Uses .NET, because the registry provider takes minutes for all the classes.
    $startup = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $other = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($hive in 'LocalMachine', 'CurrentUser') {
        $root = [Microsoft.Win32.Registry]::$hive
        $short = if ($hive -eq 'LocalMachine') { 'HKLM' } else { 'HKCU' }
        foreach ($path in 'Software\Microsoft\Windows\CurrentVersion\Run', 'Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') {
            $key = $root.OpenSubKey($path)
            if ($key) { foreach ($name in $key.GetValueNames()) { [void] $startup.Add("$short\$path : $name") }; $key.Close() }
        }
        foreach ($path in 'Software\Classes', 'Software\Classes\Applications', 'Software\Microsoft\Windows\CurrentVersion\App Paths') {
            $key = $root.OpenSubKey($path)
            if (-not $key) { continue }
            foreach ($name in $key.GetSubKeyNames()) {
                [void] $other.Add("$short\$path\$name")
                if ($path -ne 'Software\Classes' -or $name[0] -ne '.') { continue }
                # File types that existed before can still get links to the app
                $type = $key.OpenSubKey($name)
                if (-not $type) { continue }
                if ($type.GetValue('')) { [void] $other.Add("$short\$path\$name = $($type.GetValue(''))") }
                $links = $type.OpenSubKey('OpenWithProgids')
                if ($links) { foreach ($link in $links.GetValueNames()) { [void] $other.Add("$short\$path\$name\OpenWithProgids : $link") }; $links.Close() }
                $type.Close()
            }
            $key.Close()
        }
        $key = $root.OpenSubKey('Software\RegisteredApplications')
        if ($key) { foreach ($name in $key.GetValueNames()) { [void] $other.Add("$short\Software\RegisteredApplications : $name") }; $key.Close() }
    }
    foreach ($service in Get-Service -ErrorAction SilentlyContinue) {
        # Windows makes services with a random ending for each sign-in
        if ($service.Name -notmatch '_[0-9a-f]{4,}$') { [void] $other.Add("service $($service.Name)") }
    }
    foreach ($task in Get-ScheduledTask -ErrorAction SilentlyContinue) { [void] $other.Add("scheduled task $($task.TaskPath)$($task.TaskName)") }
    , $startup
    , $other
}

function Get-Leftovers($Before) {
    # Problems fail the test; Warnings are only reported
    $now = Get-InstallState
    $problems = @(
        $now.Entries.Keys | Where-Object { -not $Before.Entries.ContainsKey($_) } | ForEach-Object { "uninstall entry ``$($now.Entries[$_])``" }
        $now.Shortcuts | Where-Object { $_ -notin $Before.Shortcuts } | ForEach-Object { "shortcut ``$_``" }
        $now.Startup | Where-Object { -not $Before.Startup.Contains($_) } | ForEach-Object { "startup entry ``$_``" }
        $libFolder = Join-Path $env:ChocolateyInstall "lib\$id"
        if (Test-Path $libFolder) { "package folder ``$libFolder``" }
    )
    $warnings = @()
    foreach ($folder in ($now.Folders | Where-Object { $_ -notin $Before.Folders })) {
        $files = @(Get-ChildItem $folder -Recurse -File -Force -ErrorAction SilentlyContinue)
        $programs = @($files | Where-Object { $_.Extension -in '.exe', '.dll' })
        if ($programs) { $problems += "folder ``$folder`` with $($programs.Count) program file(s), e.g. $($programs[0].Name)" }
        else { $warnings += "folder ``$folder`` ($($files.Count) files, no programs)" }
    }
    # Windows' own apps register themselves on the runner during a test, and its Firefox adds its folders
    $noise = '\\Classes\\(AppX|\.all(\\|$)|windowsdefender$)|RegisteredApplications : AppX|OpenWithProgids : AppX'
    $warnings += @($now.Data | Where-Object { $_ -notin $Before.Data -and $_ -notin $now.Folders -and $_ -notmatch '\\AppData\\\w+\\Mozilla$' } | ForEach-Object { "data folder ``$_``" })
    $added = @($now.Registrations | Where-Object { -not $Before.Registrations.Contains($_) -and $_ -notmatch $noise } | Sort-Object)
    $warnings += @($added | Select-Object -First 40 | ForEach-Object { "``$_``" })
    if ($added.Count -gt 40) { $warnings += "$($added.Count - 40) more registrations" }
    @{ Problems = $problems; Warnings = $warnings }
}

function Get-NearbyVersions([string] $Version) {
    # The versions just below and above, e.g. 2.29.9 and 2.30.1 for 2.30.0. No lower one for 0.0.0
    $parts = @(($Version -replace '[-+].*').Split('.') | ForEach-Object { [long] $_ })
    $higher = @($parts); $higher[-1]++
    $lower = @($parts); $last = $parts.Count - 1
    while ($last -ge 0 -and $parts[$last] -eq 0) { $last-- }
    if ($last -ge 0) {
        $lower[$last]--
        for ($i = $last + 1; $i -lt $parts.Count; $i++) { $lower[$i] = 9 }
    } else { $lower = @() }
    @{ Lower = $lower -join '.'; Higher = $higher -join '.' }
}

function New-PackageCopy([string] $Version) {
    # Packs the package with another version number. Returns whether that worked
    $original = [IO.File]::ReadAllBytes($nuspec.FullName)
    try {
        $text = [Text.Encoding]::UTF8.GetString($original)
        $text = ([regex] '(<version>)[^<]*(</version>)').Replace($text, "`${1}$Version`${2}", 1)
        [IO.File]::WriteAllText($nuspec.FullName, $text, [Text.UTF8Encoding]::new($false))
        choco pack $nuspec.FullName --outputdirectory $packDir --no-progress | Out-Host
        return $LASTEXITCODE -eq 0
    } finally { [IO.File]::WriteAllBytes($nuspec.FullName, $original) }
}

function Test-Upgrade([string] $Version, [string] $Kind) {
    # Upgrades to a copy of the package with another version number
    if (-not (New-PackageCopy $Version)) { $failures.Add("Packing a copy with the $Kind version $Version failed."); return }

    $logFile = Join-Path $env:ChocolateyInstall 'logs\chocolatey.log'
    $logLines = @(Get-Content $logFile).Count
    $started = Get-Date
    $arguments = "upgrade $id --version $Version --allow-downgrade --source=`"$source`" --yes --no-progress"
    if ($PackageParameters) { $arguments += " --params=`"$PackageParameters`"" }
    $exitCode = Invoke-ChocoWithTimeout $arguments "upgrade-$Kind"
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    if ($null -eq $exitCode) { $failures.Add("Upgrading to a $Kind version number did not finish within $TimeoutMinutes minutes; see upgrade-$Kind-timeout.png in the artifact."); return }
    if ($exitCode -notin $validExitCodes) { $failures.Add("Upgrading to a $Kind version number ($Version) failed with exit code $exitCode after $elapsed s."); return }

    $ran = Get-Content $logFile | Select-Object -Skip $logLines |
        Select-String 'Hashes match|Running (Install-Chocolatey(Install)?Package|Install-ChocolateyZipPackage|Get-ChocolateyWebFile|Get-ChocolateyUnzip)\b' -Quiet
    $result = if ($ran) { 'installed the app again' } else { 'left the installed app alone' }
    $note = if ($ran -and $Kind -eq 'lower' -and $updatesItself) { '. :warning: The app updates itself, so the package should leave a newer version alone' } else { '' }
    Write-Summary "- Upgrade to a package with a $Kind version number ($Version): exit code $exitCode after $elapsed s; it $result$note"
}

function Get-TagVersion([string] $Tag, [int] $Parts = 0) {
    # The version number in a release's tag, e.g. 16.2 for Release_16.2. With Parts, it gets that many parts
    # What comes after a + is only about the build, as in 0.3.1+26.4.1
    if (($Tag -replace '\+.*$') -notmatch '(\d+(?:\.\d+){0,3})\D*$') { return $null }
    $numbers = [System.Collections.Generic.List[string]] $Matches[1].Split('.')
    if ($Parts) {
        while ($numbers.Count -lt $Parts) { $numbers.Add('0') }
        while ($numbers.Count -gt $Parts -and $numbers[-1] -eq '0') { $numbers.RemoveAt($numbers.Count - 1) }
    }
    $numbers -join '.'
}

function Get-GalleryPrevious {
    # The highest lower version on the community repository, or $null
    $current = [version] (Get-TagVersion $version 4)
    $lines = @(choco search $id --exact --all-versions --limit-output --source='https://community.chocolatey.org/api/v2/')
    $lines | ForEach-Object { $_.Split('|')[1] } | Where-Object { $_ -match '^\d+(\.\d+){1,3}$' -and [version] (Get-TagVersion $_ 4) -lt $current } |
        Sort-Object { [version] (Get-TagVersion $_ 4) } -Descending | Select-Object -First 1
}

function New-GitHubPrevious {
    # Packs a copy of the package with the downloads of the previous release on GitHub. Returns its version, or $null
    $scriptFile = Get-Item (Join-Path $nuspec.DirectoryName 'tools\chocolateyInstall.ps1') -ErrorAction SilentlyContinue
    if (-not $scriptFile) { return $null }
    $original = [IO.File]::ReadAllBytes($scriptFile.FullName)
    $text = [Text.Encoding]::UTF8.GetString($original)

    # Each download, and the first checksum after it
    $downloads = @([regex]::Matches($text, "'(https://github\.com/([^/']+/[^/']+)/releases/download/([^/']+)/([^/']+))'(?:(?!https://)[\s\S])*?'([0-9a-fA-F]{64})'"))
    $links = [regex]::Matches($text, "'https?://[^']+'").Count
    if (-not $downloads -or $downloads.Count -ne $links) { return $null }
    $repository = $downloads[0].Groups[2].Value
    $tag = [Uri]::UnescapeDataString($downloads[0].Groups[3].Value)
    $current = Get-TagVersion $tag
    if (-not $current) { return $null }

    $headers = if ($githubToken) { @{ Authorization = "Bearer $githubToken" } } else { @{} }
    $releases = Invoke-RestMethod "https://api.github.com/repos/$repository/releases?per_page=50" -Headers $headers -UseBasicParsing
    # The tag has to look the same, because some projects release other programs too
    $shape = { param($name) $name -replace '\d+(\.\d+)*', '#' }
    $older = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and (& $shape $_.tag_name) -eq (& $shape $tag) -and
        [version] (Get-TagVersion $_.tag_name 4) -lt [version] (Get-TagVersion $tag 4) } |
        Sort-Object { [version] (Get-TagVersion $_.tag_name 4) } -Descending
    foreach ($release in $older) {
        $replacements = foreach ($download in $downloads) {
            $asset = @($release.assets | Where-Object { (& $shape $_.name) -eq (& $shape ([Uri]::UnescapeDataString($download.Groups[4].Value))) })
            if ($asset.Count -ne 1) { continue }
            $checksum = if ($asset[0].digest -match '^sha256:([0-9a-f]{64})$') { $Matches[1] } else {
                $file = Join-Path ([IO.Path]::GetTempPath()) 'previous-download'
                (New-Object Net.WebClient).DownloadFile($asset[0].browser_download_url, $file)
                (Get-FileHash $file -Algorithm SHA256).Hash
                Remove-Item $file
            }
            @{ Url = $download.Groups[1].Value; NewUrl = $asset[0].browser_download_url; Checksum = $download.Groups[5].Value; NewChecksum = $checksum }
        }
        if (@($replacements).Count -eq $downloads.Count) { break }
        $replacements = $null
    }
    if (-not $replacements) { return $null }

    $previousTag = Get-TagVersion $release.tag_name
    $previous = Get-TagVersion $release.tag_name $version.Split('.').Count
    $number = 0
    foreach ($item in $replacements) {
        $text = $text.Replace($item.Url, "@URL$number@").Replace($item.Checksum, "@CHECKSUM$number@")
        $number++
    }
    # The version can also be in the check for a newer copy, or in a file name
    foreach ($pair in @($version, $previous), @((Get-TagVersion $tag $version.Split('.').Count), $previous), @($current, $previousTag)) {
        $text = $text -replace "(?<![\d.])$([regex]::Escape($pair[0]))(?![\d]|\.\d)", $pair[1]
    }
    $number = 0
    foreach ($item in $replacements) {
        $text = $text.Replace("@URL$number@", $item.NewUrl).Replace("@CHECKSUM$number@", $item.NewChecksum)
        $number++
    }
    try {
        [IO.File]::WriteAllText($scriptFile.FullName, $text, [Text.UTF8Encoding]::new($false))
        if (New-PackageCopy $previous) { return $previous }
    } finally { [IO.File]::WriteAllBytes($scriptFile.FullName, $original) }
    return $null
}

function Get-AppVersions {
    # The versions in the uninstall entries that the package added, e.g. "Fishstrap 3.3.1"
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    $found = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
        Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -and -not $stateBefore.Entries.ContainsKey($_.PSPath) }
    @($found | ForEach-Object { "$($_.DisplayName) $(if ($_.PSObject.Properties['DisplayVersion']) { $_.DisplayVersion })" } | Sort-Object) -join ', '
}

function Test-RealUpgrade([string] $Previous, [string] $From) {
    # Installs the previous version of the app and upgrades it with the package
    $exitCode = Invoke-ChocoWithTimeout "install $id --version $Previous --source=`"$source`" --yes --no-progress" 'previous'
    if ($exitCode -notin $validExitCodes) {
        Write-Summary "- :warning: Real upgrade not tested: the previous version $Previous ($From) didn't install (exit code $exitCode)"
        Invoke-ChocoWithTimeout "uninstall $id --yes --no-progress" 'previous-uninstall' | Out-Null
        return
    }
    $oldApp = Get-AppVersions
    $processesBefore = (Get-Process).Id
    $windowsBefore = Get-Windows
    $started = Get-Date
    $arguments = "upgrade $id --version $version --source=`"$source`" --yes --no-progress"
    if ($PackageParameters) { $arguments += " --params=`"$PackageParameters`"" }
    $exitCode = Invoke-ChocoWithTimeout $arguments 'real-upgrade'
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    if ($null -eq $exitCode) { $failures.Add("Upgrading from the previous version $Previous did not finish within $TimeoutMinutes minutes; see real-upgrade-timeout.png in the artifact.") }
    elseif ($exitCode -notin $validExitCodes) { $failures.Add("Upgrading from the previous version $Previous failed with exit code $exitCode after $elapsed s.") }
    else {
        Start-Sleep -Seconds 10
        $newApp = Get-AppVersions
        $change = if ($oldApp -or $newApp) { "; the uninstall entry went from ``$oldApp`` to ``$newApp``" } else { '' }
        Write-Summary "- Real upgrade from $Previous ($From): exit code $exitCode after $elapsed s$change"
        if ($oldApp -and $newApp -eq $oldApp -and $newApp -ne $cleanApp) { $failures.Add("The upgrade from $Previous left the old version of the app: $newApp") }
        elseif ($newApp -ne $cleanApp) { Write-Summary "- :warning: After a clean install the uninstall entry is ``$cleanApp``, so the upgrade ended differently" }

        $opened = @(Get-Windows | Where-Object { $_.Handle -notin $windowsBefore.Handle -and $_.Id -notin $processesBefore })
        if ($opened) {
            Save-Screenshot 'after-upgrade.png'
            $names = ($opened | ForEach-Object { "``$($_.Process)`` ($($_.Title))" }) -join ', '
            Write-Summary "- :warning: New windows after the upgrade: $names. See after-upgrade.png."
            Get-Process -Id $opened.Id -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        }
    }

    $exitCode = Invoke-ChocoWithTimeout "uninstall $id --yes --no-progress" 'upgraded-uninstall'
    if ($exitCode -notin $validExitCodes) { $failures.Add("Uninstalling after the upgrade from $Previous failed (exit code $exitCode)."); return }
    $deadline = (Get-Date).AddSeconds(30)
    do {
        Start-Sleep -Seconds 3
        $left = Get-Leftovers $stateBefore
        $warnings = @($left.Warnings | Where-Object { $_ -notin $reported })
    } while (($left.Problems -or $warnings) -and (Get-Date) -lt $deadline)
    $left.Problems | ForEach-Object { $failures.Add("Left behind after upgrading from $Previous and uninstalling: $_") }
    $warnings | ForEach-Object { Write-Summary "- :warning: Left behind after upgrading from $Previous and uninstalling: $_" }
}

function Get-Windows {
    # The visible windows with a title. Get-Process only knows one window per process, but Windows Terminal
    # has the windows of all console programs in one process.
    if (-not ('TestPackage.Windows' -as [type])) {
        Add-Type -TypeDefinition @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
namespace TestPackage {
    public static class Windows {
        delegate bool Callback(IntPtr window, IntPtr data);
        [DllImport("user32.dll")] static extern bool EnumWindows(Callback callback, IntPtr data);
        [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr window, StringBuilder text, int size);
        [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint process);
        public static List<object[]> List() {
            var found = new List<object[]>();
            EnumWindows((window, data) => {
                var title = new StringBuilder(300);
                if (IsWindowVisible(window) && GetWindowText(window, title, 300) > 0) {
                    uint process; GetWindowThreadProcessId(window, out process);
                    found.Add(new object[] { window.ToInt64(), (int) process, title.ToString() });
                }
                return true;
            }, IntPtr.Zero);
            return found;
        }
    }
}
'@
    }
    foreach ($window in [TestPackage.Windows]::List()) {
        [pscustomobject]@{ Handle = $window[0]; Id = $window[1]; Title = $window[2]; Process = (Get-Process -Id $window[1] -ErrorAction SilentlyContinue).ProcessName }
    }
}

function Start-InstalledApp([string[]] $ShortcutsBefore) {
    # Returns a description of what was launched, or $null if there was nothing to launch
    if ($Launch) {
        $target = [Environment]::ExpandEnvironmentVariables($Launch)
        Start-Process -FilePath $target | Out-Null
        return "``$Launch``"
    }

    $newShortcuts = @(Get-Shortcuts | Where-Object { $_ -notin $ShortcutsBefore })
    $shell = New-Object -ComObject WScript.Shell
    foreach ($lnk in $newShortcuts) {
        $target = $shell.CreateShortcut($lnk).TargetPath
        if ("$(Split-Path $lnk -Leaf) $target" -match 'uninst') { continue }

        # Open the shortcut itself, as Explorer would: MSI "advertised" shortcuts report an icon
        # or installer path as their target, and only the shell resolves them to the app.
        Start-Process -FilePath $lnk | Out-Null
        $shown = if ($target -like '*.exe') { " (``$target``)" } else { '' }
        return "the new shortcut ``$(Split-Path $lnk -Leaf)``$shown"
    }
    return $null
}

function Test-ConsoleProgram([string] $Path) {
    # Whether an exe is a console program, from the subsystem in its header (3 is console, 2 is Windows)
    try {
        $stream = [IO.File]::Open($Path, 'Open', 'Read', 'ReadWrite, Delete')
        try {
            $reader = [IO.BinaryReader]::new($stream)
            $stream.Position = 0x3C
            $stream.Position = $reader.ReadInt32() + 0x5C
            return $reader.ReadUInt16() -eq 3
        } finally { $stream.Dispose() }
    } catch { return $false }
}

function Remove-RunnerExtensions {
    # The preinstalled packages that depend on an extension have to go too, or Chocolatey can't
    # resolve their dependencies and refuses every install. choco uninstall would uninstall their
    # software as well, so this only makes Chocolatey forget them. Packages that need them, or an
    # extension, get them installed again as on a clean machine.
    $lib = Join-Path $env:ChocolateyInstall 'lib'
    $installed = @{}
    foreach ($file in Get-ChildItem -Path "$lib\*\*.nuspec") {
        [xml] $spec = Get-Content -Path $file.FullName -Raw
        $installed[$file.Directory.Name] = @($spec.SelectNodes("//*[local-name()='dependency']") | ForEach-Object { $_.id })
    }
    $remove = @($installed.Keys | Where-Object { $_ -like '*.extension' })
    do {
        $dependents = @($installed.Keys | Where-Object { $_ -notin $remove -and ($installed[$_] | Where-Object { $_ -in $remove }) })
        $remove += $dependents
    } while ($dependents)

    foreach ($name in $remove) { Remove-Item (Join-Path $lib $name) -Recurse -Force }
    Get-ChildItem -Path (Join-Path $env:ChocolateyInstall 'extensions') -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
    if ($remove) { Write-Summary "- Made Chocolatey forget the runner's own extensions and the packages that need them: $(($remove | Sort-Object) -join ', ')" }
}

function Invoke-ChocoWithTimeout([string] $Arguments, [string] $Label) {
    Write-Host "choco $Arguments"
    $process = Start-Process -FilePath 'choco' -ArgumentList $Arguments -NoNewWindow -PassThru
    $null = $process.Handle   # Keeps ExitCode available after the process exits
    if (-not $process.WaitForExit($TimeoutMinutes * 60 * 1000)) {
        Save-Screenshot "$Label-timeout.png"
        & taskkill.exe /T /F /PID $process.Id | Out-Null
        return $null
    }
    return $process.ExitCode
}

# --- Find and pack the package ---------------------------------------------------------------
$nuspec = Get-ChildItem -Path $repoRoot -Recurse -Filter "$Package.nuspec" |
    Where-Object FullName -NotMatch '\\\.git\\' | Select-Object -First 1
if (-not $nuspec) { throw "No $Package.nuspec found in the repository" }

[xml] $xml = Get-Content -Path $nuspec.FullName -Raw
$id      = $xml.package.metadata.id
$version = $xml.package.metadata.version
$packDir = Join-Path $OutputDir 'packages'
New-Item -ItemType Directory -Force $packDir | Out-Null

Write-Summary "## Testing ``$id`` $version"
Write-Summary ''
Write-Summary "- Runner: $((Get-CimInstance Win32_OperatingSystem).Caption) ($([Environment]::OSVersion.Version))"
Write-Summary "- Chocolatey: $(choco --version)"
Write-Summary "- Timeout: $TimeoutMinutes minutes for install and for uninstall"

Remove-RunnerExtensions

# Edge's welcome screen covers apps that open a page in the browser
if ($env:GITHUB_ACTIONS) {
    $edge = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'
    if (-not (Test-Path $edge)) { New-Item $edge -Force | Out-Null }
    Set-ItemProperty -Path $edge -Name HideFirstRunExperience -Value 1 -Type DWord
}

# Whether the package says that the app updates itself, or checks for a newer copy
$installScript = Get-Content (Join-Path $nuspec.DirectoryName 'tools\chocolateyInstall.ps1') -Raw -ErrorAction SilentlyContinue
$updatesItself = $installScript -match '-g[et] \[version\]' -or $xml.package.metadata.InnerText -match '\bupdates? itself\b'

choco pack $nuspec.FullName --outputdirectory $packDir --no-progress
if ($LASTEXITCODE -ne 0) { throw "choco pack failed with exit code $LASTEXITCODE" }

$validExitCodes = 0, 1641, 3010
$source = "$packDir;https://community.chocolatey.org/api/v2/"
$installArgs = "install $id --version $version --source=`"$source`" --yes --no-progress"
if ($PackageParameters) { $installArgs += " --params=`"$PackageParameters`"" }

# --- Dependencies -----------------------------------------------------------------------------
# If one can't be installed here, carry on: the package's own install then reports the problem.
foreach ($dependency in $xml.SelectNodes("//*[local-name()='dependency']")) {
    $exitCode = Invoke-ChocoWithTimeout "install $($dependency.id) --yes --no-progress" 'dependency'
    Write-Summary "- Dependency ``$($dependency.id)``: exit code $exitCode"
}

# --- Install ----------------------------------------------------------------------------------
$before = (Get-Process).Id
$stateBefore = Get-InstallState
$started = Get-Date
$exitCode = Invoke-ChocoWithTimeout $installArgs 'install'
$elapsed = [int]((Get-Date) - $started).TotalSeconds

if ($null -eq $exitCode) {
    $failures.Add("Install did not finish within $TimeoutMinutes minutes. The installer is probably waiting on a dialog; see install-timeout.png in the artifact.")
} elseif ($exitCode -notin $validExitCodes) {
    $failures.Add("Install failed with exit code $exitCode after $elapsed s.")
} else {
    Write-Summary "- Install: exit code $exitCode after $elapsed s"
    $cleanApp = Get-AppVersions

    # Give an app that opens itself a moment to show its window
    Start-Sleep -Seconds 20
    $newProcesses = Get-Process | Where-Object { $_.Id -notin $before }
    $windowed = $newProcesses | Where-Object { $_.MainWindowHandle -ne 0 }
    if ($windowed) {
        Save-Screenshot 'after-install.png'
        $names = ($windowed | ForEach-Object { "``$($_.ProcessName)`` ($($_.MainWindowTitle))" }) -join ', '
        Write-Summary "- :warning: New windows after install: $names. The installer may have opened the app; see after-install.png."
    } else {
        Write-Summary '- No new windows after install'
    }
    if ($newProcesses) {
        Write-Summary "- New processes still running: $((($newProcesses | Select-Object -ExpandProperty ProcessName -Unique) | Sort-Object) -join ', ')"
    }

    # --- Launch -----------------------------------------------------------------------------------
    $beforeLaunch = (Get-Process).Id
    $windowsBeforeLaunch = @(Get-Windows)
    $launchFailed = $false
    try {
        $launched = Start-InstalledApp $stateBefore.Shortcuts
    } catch {
        $launched = $null
        $launchFailed = $true
        Write-Summary "- :warning: Could not launch the app: $($_.Exception.Message)"
    }
    if ($launched) {
        Start-Sleep -Seconds $LaunchWaitSeconds
        Save-Screenshot 'launched.png'
        $appProcesses = @(Get-Process | Where-Object { $_.Id -notin $beforeLaunch -and $_.Path -and $_.Path -notlike "$env:SystemRoot\*" })
        $appWindows = @($appProcesses | Where-Object { $_.MainWindowHandle -ne 0 })
        if (-not $appWindows) {
            # A script's window belongs to the program in the Windows folder that runs the script
            $appWindows = @(Get-Process powershell, cmd, wscript, mshta -ErrorAction SilentlyContinue |
                Where-Object { $_.Id -notin $beforeLaunch -and $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle })
        }
        # A console app's window belongs to the terminal. An app with any other program in it should have its own
        $programs = @($appProcesses | Where-Object { $_.ProcessName -notin 'OpenConsole', 'WindowsTerminal' })
        $isConsoleApp = $programs -and -not ($programs | Where-Object { -not (Test-ConsoleProgram $_.Path) })
        $consoleWindows = @(Get-Windows | Where-Object { $_.Handle -notin $windowsBeforeLaunch.Handle -and $_.Process -in 'WindowsTerminal', 'OpenConsole', 'conhost' })
        if ($appWindows) {
            $titles = ($appWindows | ForEach-Object { "``$($_.ProcessName)`` ($($_.MainWindowTitle))" }) -join ', '
            Write-Summary "- Launched $launched; after $LaunchWaitSeconds s it shows: $titles. See launched.png."
        } elseif ($isConsoleApp) {
            Write-Summary "- Launched $launched; after $LaunchWaitSeconds s it is running as a console app: $((($programs | Select-Object -ExpandProperty ProcessName -Unique) | Sort-Object) -join ', '). See launched.png."
        } elseif ($consoleWindows -and -not $programs) {
            $titles = ($consoleWindows | ForEach-Object { "``$($_.Title)``" }) -join ', '
            Write-Summary "- Launched $launched; after $LaunchWaitSeconds s it shows a console window: $titles. See launched.png."
        } elseif ($appProcesses) {
            Write-Summary "- :warning: Launched $launched; after $LaunchWaitSeconds s it is running ($((($appProcesses | Select-Object -ExpandProperty ProcessName -Unique) | Sort-Object) -join ', ')) but shows no window. See launched.png."
        } else {
            Write-Summary "- :warning: Launched $launched, but nothing from it is running after $LaunchWaitSeconds s; it may have crashed. See launched.png."
        }
        # Close it so it can't lock files during the uninstall
        $appProcesses | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 3
    } elseif (-not $launchFailed) {
        Write-Summary '- Nothing to launch: the install added no shortcut. Use the workflow''s launch input to name an exe.'
    }

    # --- Reinstall --------------------------------------------------------------------------------
    $started = Get-Date
    $exitCode = Invoke-ChocoWithTimeout "$installArgs --force" 'reinstall'
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    if ($null -eq $exitCode) {
        $failures.Add("Installing over the existing install did not finish within $TimeoutMinutes minutes, so upgrades may hang too; see reinstall-timeout.png in the artifact.")
    } elseif ($exitCode -notin $validExitCodes) {
        $failures.Add("Installing over the existing install failed with exit code $exitCode after $elapsed s, so upgrades may fail too.")
    } else {
        Write-Summary "- Install over the existing install: exit code $exitCode after $elapsed s"
    }

    # --- Upgrade ----------------------------------------------------------------------------------
    $previous = $null
    if (-not $SkipUpgrade) {
        try {
            $previousFrom = 'from the community repository'
            $previous = Get-GalleryPrevious
            if (-not $previous) {
                $previousFrom = 'this package with the previous release on GitHub'
                $previous = New-GitHubPrevious
            }
        } catch { Write-Summary "- :warning: Looking for the previous version failed: $($_.Exception.Message)" }

        $versions = Get-NearbyVersions $version
        if ($versions.Lower -and $versions.Lower -ne $previous) { Test-Upgrade $versions.Lower 'lower' }
        elseif ($versions.Lower -and $versions.Lower.Split('.').Count -lt 4) { Test-Upgrade "$($versions.Lower).1" 'lower' }   # The number itself is taken
        if (-not $previous) { Test-Upgrade $versions.Higher 'higher' }
    }

    # --- Uninstall --------------------------------------------------------------------------------
    $started = Get-Date
    $exitCode = Invoke-ChocoWithTimeout "uninstall $id --yes --no-progress" 'uninstall'
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    if ($null -eq $exitCode) {
        $failures.Add("Uninstall did not finish within $TimeoutMinutes minutes; see uninstall-timeout.png in the artifact.")
    } elseif ($exitCode -notin $validExitCodes) {
        $failures.Add("Uninstall failed with exit code $exitCode after $elapsed s.")
    } else {
        Write-Summary "- Uninstall: exit code $exitCode after $elapsed s"

        # Some uninstallers finish in the background, so give them up to 30 seconds
        $deadline = (Get-Date).AddSeconds(30)
        do {
            Start-Sleep -Seconds 3
            $left = Get-Leftovers $stateBefore
        } while (($left.Problems -or $left.Warnings) -and (Get-Date) -lt $deadline)
        $left.Problems | ForEach-Object { $failures.Add("Left behind after the uninstall: $_") }
        $left.Warnings | ForEach-Object { Write-Summary "- :warning: Left behind after the uninstall: $_" }
        if (-not $left.Problems -and -not $left.Warnings) { Write-Summary '- Nothing left behind after the uninstall' }

        # --- Real upgrade -------------------------------------------------------------------------
        $reported = @($left.Warnings)
        if ($previous) { Test-RealUpgrade $previous $previousFrom }
        elseif (-not $SkipUpgrade) { Write-Summary '- Real upgrade not tested: no previous version found' }
    }
}

$chocoLog = Join-Path $env:ChocolateyInstall 'logs\chocolatey.log'
if (Test-Path $chocoLog) { Copy-Item $chocoLog $OutputDir }

if ($failures.Count) {
    Write-Summary ''
    $failures | ForEach-Object { Write-Summary "- :x: $_"; Write-Host "::error::$_" }
    exit 1
}
Write-Summary ''
Write-Summary ':white_check_mark: Passed'
