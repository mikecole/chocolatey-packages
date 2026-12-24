$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://geodesie.ign.fr/circe-v5'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"          = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"     = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'https://www\.ign\.fr/[^"]*/Install_circe_V(\d)(\d)(\d)_service-public\.exe') { throw "No download link on $page" }

    @{ URL32 = $Matches[0]; Version = '{0}.{1}.{2}' -f $Matches[1], $Matches[2], $Matches[3] }
}

update -ChecksumFor 32
