$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest 'https://aluigi.altervista.org/quickbms.htm' -UseBasicParsing
    # The link to the program has no version, but the one to its source code does
    if ($page.Content -notmatch 'href="papers/quickbms-src-(\d+\.\d+\.\d+)\.zip"') { throw 'No version found on the page' }
    @{
        Version = $Matches[1]
        URL32   = 'https://aluigi.altervista.org/papers/quickbms.zip'
    }
}

# The server refuses AU's link check, because that doesn't name a program. The download for the checksum works.
update -ChecksumFor 32 -NoCheckUrl
