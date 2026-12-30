$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'staticcheck.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Tags for other parts of the project have another form
    $release = Invoke-RestMethod 'https://api.github.com/repos/dominikh/go-tools/releases?per_page=50' | ForEach-Object { $_ } |
        Where-Object { -not $_.prerelease -and -not $_.draft -and $_.tag_name -match '^(20\d\d\.\d+(?:\.\d+)?)$' } |
        Select-Object -First 1
    if ("$($release.tag_name)" -notmatch '^(20\d\d\.\d+(?:\.\d+)?)$') { throw 'No release found' }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = 'staticcheck_windows_amd64.tar.gz'; 32 = 'staticcheck_windows_386.tar.gz' }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
