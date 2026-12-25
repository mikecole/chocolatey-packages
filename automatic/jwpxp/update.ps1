$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://mijet.eludevisibility.org/JWPxp/JWPxp.html'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same. Only the page has the version.
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'Version\s+(\d+(?:\.\d+)+)\s+has been released') { throw "No version on $page" }

    @{ URL32 = 'https://mijet.eludevisibility.org/JWPxp/JWPxp.zip'; Version = $Matches[1] }
}

# The site refuses the archive to some of GitHub's machines, so don't check the link on every run
update -NoCheckUrl -ChecksumFor 32
