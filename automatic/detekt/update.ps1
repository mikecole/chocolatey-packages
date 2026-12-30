$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
        }
        'detekt.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_BeforeUpdate { $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32 }

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/detekt/detekt/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 32 = "detekt-cli-${version}.zip" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if (-not $asset) { throw "No $($file.Value) in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
    }
    $latest
}

update -ChecksumFor none
