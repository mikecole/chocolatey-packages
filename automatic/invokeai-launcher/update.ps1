$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'invokeai-launcher.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/invoke-ai/launcher/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)(-post(\.\d+))?$') { throw "Unexpected tag: $($release.tag_name)" }
    # 1.9.0-post.1 comes after 1.9.0, but Chocolatey would take it for a prerelease, so it becomes 1.9.0.1
    $version = $Matches[1] + $Matches[3]
    $asset = $release.assets | Where-Object { $_.name -eq 'Invoke.Community.Edition.Setup.latest.exe' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No installer with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
