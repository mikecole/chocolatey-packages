$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    $replace = @{}
    foreach ($part in 'server', 'java', 'driver') {
        # Each download has its own block in the install script
        $replace["(?i)(^\s*url64bit\s*=\s*)('.*$($Latest.$part.Pattern)')"] = "`$1'$($Latest.$part.Url)'"
        $replace["(?i)(^\s*checksum64\s*=\s*)('$($Latest.$part.OldChecksum)')"] = "`$1'$($Latest.$part.Checksum)'"
    }
    @{ 'tools\ChocolateyInstall.ps1' = $replace }
}

# GitHub gives the checksum of each file, so nothing has to be downloaded here
function global:Get-Part($repository, $pattern) {
    $release = Invoke-RestMethod "https://api.github.com/repos/$repository/releases/latest"
    $asset = @($release.assets) | Where-Object { $_.name -match "^$pattern$" } | Select-Object -First 1
    if (-not $asset) { throw "No $pattern in release $($release.tag_name) of $repository" }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No checksum for $($asset.name) in $repository" }
    $checksum = $Matches[1]

    $script = Get-Content (Join-Path $PSScriptRoot 'tools\ChocolateyInstall.ps1') -Raw
    if ($script -notmatch "url64bit\s*=\s*'[^']*/$pattern'\s+checksum64\s*=\s*'([0-9a-f]{64})'") { throw "$pattern not found in the install script" }

    @{ Tag = $release.tag_name; Url = $asset.browser_download_url; Checksum = $checksum; OldChecksum = $Matches[1]; Pattern = $pattern }
}

function global:au_GetLatest {
    $server = Get-Part 'SlimeVR/SlimeVR-Server' 'SlimeVR-win64\.zip'
    # The publisher's installer uses Java 17 too
    $java = Get-Part 'adoptium/temurin17-binaries' 'OpenJDK17U-jre_x64_windows_hotspot_[\d._]+\.zip'
    $driver = Get-Part 'SlimeVR/SlimeVR-OpenVR-Driver' 'slimevr-openvr-driver-win64\.zip'

    @{ URL64 = $server.Url; Version = $server.Tag.TrimStart('v'); server = $server; java = $java; driver = $driver }
}

update -NoCheckUrl -ChecksumFor none
