$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://evoluent.com/support/download/'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(-gt \[version\] )'.*?'"         = "`$1'$($Latest.Version)'"
        }
    }
}

function global:au_GetLatest {
    # The page also has the version for VerticalMouse 4 and D, but with another kind of link
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'VerticalMouse 3 and C') { throw "No Mouse Manager for VerticalMouse 3 and C on $page" }
    if ($html -notmatch 'https://evoluent\.com/download/EvoSetup-(\d+(\.\d+)+)\.msi') { throw "No download link on $page" }

    @{ URL32 = $Matches[0]; Version = $Matches[1] }
}

update -ChecksumFor 32
