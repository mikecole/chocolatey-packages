$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'browseros.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Releases of other programs and extensions are in the same list, so take the newest one with the browser's installer
    $release = 1..5 | ForEach-Object { Invoke-RestMethod "https://api.github.com/repos/browseros-ai/BrowserOS/releases?per_page=100&page=$_" } |
      ForEach-Object { $_ } |
      Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v\d+\.\d+\.\d+$' -and $_.assets.name -match '^BrowserOS_v[\d.]+_x64_installer\.exe$' } |
      Sort-Object { [version] $_.tag_name.TrimStart('v') } -Descending | Select-Object -First 1
    if (-not $release) { throw 'No release with the installer of BrowserOS found' }
    $tag = $release.tag_name
    if ($tag -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $tag" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = "BrowserOS_v${version}_x64_installer.exe" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $tag, only: $($release.assets.name -join ', ')" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
