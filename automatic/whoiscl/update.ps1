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
    $page = Invoke-WebRequest 'https://www.nirsoft.net/utils/whoiscl.html' -UseBasicParsing
    if ($page.Content -notmatch 'WhoisCL v(\d+\.\d+)') { throw 'No version on the WhoisCL page' }

    @{
        URL32   = 'https://www.nirsoft.net/utils/whoiscl.zip'
        Version = $Matches[1]
    }
}

update -ChecksumFor 32
