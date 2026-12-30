$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/requarks/wiki/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'wikijs.nuspec' = @{
            '(<releaseNotes>.*/tag/)[^<]*(</releaseNotes>)' = "`${1}$($Latest.Tag)`${2}"
        }
    }
}

function global:au_BeforeUpdate {
    # The dependency and the description name these versions, so new ones need a look first
    $source = "https://raw.githubusercontent.com/requarks/wiki/$($Latest.Tag)"
    $node = (Invoke-RestMethod "$source/backend/package.json").engines.node
    if ($node -ne '>=26.0') { throw "Wiki.js $($Latest.Version) needs Node.js ${node}: update the dependency and the description" }
    $sample = Invoke-RestMethod "$source/config.sample.yml"
    if ($sample -notmatch 'PostgreSQL 17 or later required') { throw "Wiki.js $($Latest.Version) has other PostgreSQL requirements: update the description" }

    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    $asset = $release.assets | Where-Object { $_.name -eq 'wiki-js.tar.gz' }
    if (-not $asset) { throw "No wiki-js.tar.gz in release $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $release.tag_name.TrimStart('v'); Tag = $release.tag_name }
}

# Not -ChecksumFor 32: that runs the install script, which would install the libraries as well
update -ChecksumFor none
