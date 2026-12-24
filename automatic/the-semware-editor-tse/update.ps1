$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$homepage = 'https://semware.com/'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The page lists the stable versions first, then the "bleeding edge" ones
    $html = (Invoke-WebRequest $homepage -UseBasicParsing).Content
    if ($html -notmatch '(?s)latest stable versions(.*?)bleeding edge versions') { throw "No stable versions on $homepage" }
    if ($Matches[1] -notmatch 'href="([^"]+/tse-setup-([\d.]+)\.zip)"') { throw "No Windows setup in the stable versions on $homepage" }

    @{ URL32 = $Matches[1]; Version = $Matches[2] }
}

update -ChecksumFor 32
