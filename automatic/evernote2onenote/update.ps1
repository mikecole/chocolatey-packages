$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The repository has another program too, so look for the releases of this one
    $releases = Invoke-RestMethod 'https://api.github.com/repos/stefankueng/EvImSync/releases'
    $release = $releases |
        Where-Object { -not $_.prerelease -and $_.tag_name -match '^evernote2onenote-\d+(\.\d+)+$' } |
        Sort-Object { [version] ($_.tag_name -replace '^.*-') } -Descending | Select-Object -First 1
    if (-not $release) { throw 'No release of Evernote2Onenote found' }

    $asset = $release.assets | Where-Object { $_.name -match '^Evernote2Onenote-[\d.]+\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw "No zip file in release $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $release.tag_name -replace '^.*-' }
}

update -ChecksumFor 32
