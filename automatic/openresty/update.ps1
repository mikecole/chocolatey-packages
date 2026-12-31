$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'openresty.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Not every release has a Windows download
    $releases = Invoke-RestMethod 'https://api.github.com/repos/openresty/openresty/releases?per_page=50'
    $release = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v\d+(\.\d+){3}$' -and $_.assets.name -contains 'openresty-windows-x86_64.zip' } | Select-Object -First 1
    if (-not $release) { throw 'No release with a Windows download' }
    $asset = $release.assets | Where-Object { $_.name -eq 'openresty-windows-x86_64.zip' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No checksum for the Windows download in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $release.tag_name.TrimStart('v'); ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
