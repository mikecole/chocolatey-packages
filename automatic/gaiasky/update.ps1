$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$releases = 'https://gaia.ari.uni-heidelberg.de/gaiasky/releases'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest "$releases/latest/" -UseBasicParsing).Content
    if ($page -notmatch 'href="(gaiasky_windows-x64_(\d+(_\d+)+)\.exe)"') { throw "No Windows installer in $releases/latest/" }
    $file = $Matches[1]
    $version = $Matches[2].Replace('_', '.')

    # The files in "latest" are replaced by each release, so link to the version's own folder, which is
    # named like the source archive: gaiasky-4.0.2.c3ba10af6.tar.gz
    if ($page -notmatch "href=""gaiasky-($([regex]::Escape($version))\.[0-9a-f]+)\.tar\.gz""") { throw "Can't tell the release folder of $version" }

    @{ URL64 = "$releases/$($Matches[1])/$file"; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
