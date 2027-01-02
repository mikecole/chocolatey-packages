$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'openhantek6022.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_BeforeUpdate {
    # GitHub has no checksums for files from before the middle of 2025
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

function global:au_GetLatest {
    # The release that GitHub calls the latest can be a test version
    $release = (Invoke-RestMethod 'https://api.github.com/repos/OpenHantek/OpenHantek6022/releases?per_page=50') |
      Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v?\d+(\.\d+)+$' } |
      Sort-Object { [version] $_.tag_name.TrimStart('v') } -Descending | Select-Object -First 1
    $tag = $release.tag_name
    if ($tag -notmatch '^v?(\d+\.\d+(?:\.\d+)*)$') { throw "Unexpected tag: $tag" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = "openhantek_${version}_msvc_x64.zip" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if (-not $asset) { throw "No $($file.Value) in $tag, only: $($release.assets.name -join ', ')" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
    }
    $latest
}

update -ChecksumFor none
