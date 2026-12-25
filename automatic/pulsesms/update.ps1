$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/maplemedia/pulse-sms-desktop/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    $version = $release.tag_name.TrimStart('v')
    $urls = foreach ($architecture in 'ia32', 'x64') {
        $asset = @($release.assets) | Where-Object { $_.name -eq "pulse-sms-$version-$architecture.exe" }
        if (-not $asset) { throw "No $architecture installer in release $($release.tag_name)" }
        $asset.browser_download_url
    }

    @{ URL32 = $urls[0]; URL64 = $urls[1]; Version = $version }
}

update -NoCheckUrl
