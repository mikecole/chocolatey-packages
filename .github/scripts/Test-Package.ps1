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
      6. Uninstalls the package, with the same timeout.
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
    [string] $OutputDir = (Join-Path ([IO.Path]::GetTempPath()) 'test-package')
)

$ErrorActionPreference = 'Stop'
$repoRoot  = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$summary   = $env:GITHUB_STEP_SUMMARY
$failures  = [System.Collections.Generic.List[string]]::new()
New-Item -ItemType Directory -Force $OutputDir | Out-Null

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
        $shortcut = $shell.CreateShortcut($lnk)
        $target = $shortcut.TargetPath
        if (-not $target -or -not (Test-Path $target)) { continue }
        if ((Split-Path $target -Leaf) -match 'uninst') { continue }

        $startArgs = @{ FilePath = $target }
        if ($shortcut.Arguments) { $startArgs.ArgumentList = $shortcut.Arguments }
        if ($shortcut.WorkingDirectory -and (Test-Path $shortcut.WorkingDirectory)) { $startArgs.WorkingDirectory = $shortcut.WorkingDirectory }
        Start-Process @startArgs | Out-Null
        return "the new shortcut ``$(Split-Path $lnk -Leaf)`` (``$target``)"
    }
    return $null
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

choco pack $nuspec.FullName --outputdirectory $packDir --no-progress
if ($LASTEXITCODE -ne 0) { throw "choco pack failed with exit code $LASTEXITCODE" }

$validExitCodes = 0, 1641, 3010
$source = "$packDir;https://community.chocolatey.org/api/v2/"
$installArgs = "install $id --version $version --source=`"$source`" --yes --no-progress"
if ($PackageParameters) { $installArgs += " --params=`"$PackageParameters`"" }

# --- Install ----------------------------------------------------------------------------------
$before = (Get-Process).Id
$shortcutsBefore = Get-Shortcuts
$started = Get-Date
$exitCode = Invoke-ChocoWithTimeout $installArgs 'install'
$elapsed = [int]((Get-Date) - $started).TotalSeconds

if ($null -eq $exitCode) {
    $failures.Add("Install did not finish within $TimeoutMinutes minutes. The installer is probably waiting on a dialog; see install-timeout.png in the artifact.")
} elseif ($exitCode -notin $validExitCodes) {
    $failures.Add("Install failed with exit code $exitCode after $elapsed s.")
} else {
    Write-Summary "- Install: exit code $exitCode after $elapsed s"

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
    $launchFailed = $false
    try {
        $launched = Start-InstalledApp $shortcutsBefore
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
        if ($appWindows) {
            $titles = ($appWindows | ForEach-Object { "``$($_.ProcessName)`` ($($_.MainWindowTitle))" }) -join ', '
            Write-Summary "- Launched $launched; after $LaunchWaitSeconds s it shows: $titles. See launched.png."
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
