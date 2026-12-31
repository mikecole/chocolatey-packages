$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'stfc-community-mod.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Stable releases are v2.0.0 or v1.1.10.0. A fourth number other than 0 is a development version, also
    # when GitHub doesn't have it as a pre-release (docs/RELEASING.md in the project).
    $release = Invoke-RestMethod 'https://api.github.com/repos/STFC-Mod/mod/releases?per_page=50' | ForEach-Object { $_ } |
        Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v\d+\.\d+\.\d+(\.0)?$' } |
        Sort-Object { [version] ($_.tag_name -replace '^v(\d+\.\d+\.\d+).*$', '$1') } -Descending | Select-Object -First 1
    if (-not $release) { throw 'No stable release found' }
    $version = $release.tag_name -replace '^v(\d+\.\d+\.\d+).*$', '$1'
    $asset = $release.assets | Where-Object { $_.name -eq 'stfc-community-mod.zip' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
