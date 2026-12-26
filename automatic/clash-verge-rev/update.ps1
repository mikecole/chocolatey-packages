$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*\`$urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.UrlArm64)'"
            "(?i)(^\s*\`$checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumArm64)'"
            "(-ge \[version\] )('[\d.]+')"            = "`$1'$($Latest.AppVersion)'"
        }
        'clash-verge-rev.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/clash-verge-rev/clash-verge-rev/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]

    # GitHub gives the checksums, so there is no need to download the files
    $files = foreach ($arch in 'x64', 'arm64') {
        $asset = $release.assets | Where-Object { $_.name -eq "Clash.Verge_${version}_$arch-setup.exe" }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $arch installer with a checksum in $($release.tag_name)" }
        @{ Url = $asset.browser_download_url; Checksum = $Matches[1] }
    }

    @{
        URL64 = $files[0].Url; Checksum64 = $files[0].Checksum
        UrlArm64 = $files[1].Url; ChecksumArm64 = $files[1].Checksum
        Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor none
