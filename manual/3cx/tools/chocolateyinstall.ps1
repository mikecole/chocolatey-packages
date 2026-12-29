$ErrorActionPreference = 'Stop'

$version = [version]'20.0.1284.0'
$appName = '3CXDMCC.3CX'

$os = [Environment]::OSVersion.Version
if ($os -lt [version]'10.0.17763' -or -not [Environment]::Is64BitOperatingSystem) {
    throw 'The 3CX app needs a 64-bit version of Windows 10 1809, Windows Server 2019 or later.'
}

# Server Core lacks the Windows components that install desktop MSIX apps
$edition = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').InstallationType
if ($edition -eq 'Server Core') {
    throw 'The 3CX app does not support Server Core. Install it on Windows 10/11, or Windows Server with Desktop Experience.'
}

# The Microsoft Store can update the app, so a newer version may already be there
$installed = Get-AppxPackage -Name $appName -AllUsers | Sort-Object { [version]$_.Version } | Select-Object -Last 1
if ($installed -and [version]$installed.Version -gt $version) {
    Write-Warning "3CX $($installed.Version) is already installed, which is newer than this package ($version). Nothing was changed."
    return
}

# Before Windows 10 2004 (which includes Server 2019), sideloading can be off, and then
# neither the Windows App Runtime nor the app installs (error 0x80073CFF)
if ($os.Build -lt 19041) {
    $policy = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Appx' -ErrorAction SilentlyContinue).AllowAllTrustedApps
    $setting = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' -ErrorAction SilentlyContinue
    # A Group Policy value overrides the setting on the computer
    if ($null -ne $policy) {
        $sideloading = $policy -eq 1
    } else {
        $sideloading = $setting.AllowAllTrustedApps -eq 1 -or $setting.AllowDevelopmentWithoutDevLicense -eq 1
    }
    if (-not $sideloading) {
        throw ('The 3CX app needs sideloading, which is turned off on this computer. ' +
            'Turn on the Group Policy "Allow all trusted apps to install" (Computer Configuration > Administrative Templates > ' +
            'Windows Components > App Package Deployment), then install again.')
    }
}

# The app needs the Windows App Runtime. Windows accepts the app without it, but users then don't get the app.
$runtime = Get-AppxPackage -Name 'Microsoft.WindowsAppRuntime.2' -AllUsers |
    Where-Object { "$($_.Architecture)" -eq 'X64' -and [version]$_.Version -ge [version]'2.3.1.0' }
if (-not $runtime) {
    $runtimeArgs = @{
        packageName    = 'Windows App Runtime 2.3'
        fileType       = 'exe'
        url64bit       = 'https://download.microsoft.com/download/cbb0f858-7923-48f0-bc2e-ba8ae187b65c/WindowsAppRuntimeInstall-x64.exe'
        checksum64     = '4011748ddf472b7e856d909fdfb4e9b19c3d23fcd8121039ac91f99d5ffa65db'
        checksumType64 = 'sha256'
        silentArgs     = '--quiet'
        validExitCodes = @(0)
    }
    Install-ChocolateyPackage @runtimeArgs
}

$cacheDir = Join-Path $env:TEMP "$env:ChocolateyPackageName\$env:ChocolateyPackageVersion"
New-Item -ItemType Directory -Path $cacheDir -Force | Out-Null
$msix = Join-Path $cacheDir '3CX.msix'
$downloadArgs = @{
    packageName    = $env:ChocolateyPackageName
    fileFullPath   = $msix
    url64bit       = 'https://downloads-global.3cx.com/downloads/3cxsoftphone/3CX.msix'
    checksum64     = 'd2756f8449201c218378da2b502e681817f1d8e6c28006478b64c239b0309930'
    checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @downloadArgs

# Makes the app available to every user of this computer. Users who are signed in get it at their next sign-in.
Add-AppxProvisionedPackage -Online -PackagePath $msix -SkipLicense | Out-Null

# Gives the app to the current user right away. The SYSTEM account can't have apps.
if (-not [Security.Principal.WindowsIdentity]::GetCurrent().IsSystem) {
    $mine = Get-AppxPackage -Name $appName | Where-Object { [version]$_.Version -ge $version }
    if (-not $mine) {
        Add-AppxPackage -Path $msix -ForceApplicationShutdown
    }
}
