$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'xcp-ng-center.nuspec' = @{
            '(<releaseNotes>)[^<]*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`${2}"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/xcp-ng/xenadmin/releases/latest'
    $msi = $release.assets | Where-Object { $_.name -like '*.msi' } | Select-Object -First 1
    if (-not $msi) { throw "No MSI in release $($release.tag_name)" }

    # Only the name of the release has the build number, such as "XCP-ng Center v25.04 Build 25119"
    if ($release.name -notmatch 'v(\d+)\.(\d+) Build (\d+)') { throw "Unexpected release name '$($release.name)'" }

    @{
        URL32        = $msi.browser_download_url
        Version      = "$([int] $Matches[1]).$([int] $Matches[2]).$($Matches[3])"
        ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor 32
