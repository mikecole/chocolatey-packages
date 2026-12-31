$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'joystick-gremlin.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/WhiteMagic/JoystickGremlin/releases/latest'
    if ($release.tag_name -notmatch '^Release_(\d+(?:\.\d+){0,2})$') { throw "Unexpected tag: $($release.tag_name)" }
    # Tags can be Release_16, Release_16.2 or Release_16.2.1
    $version = $Matches[1]
    while ($version.Split('.').Count -lt 3) { $version += '.0' }
    $asset = $release.assets | Where-Object { $_.name -match '^Joystick\.Gremlin\.R[\d.]+\.zip$' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
