$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$page = 'https://www.tobias-erichsen.de/software/loopmidi.html'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest $page -UseBasicParsing).Content
    if ($html -notmatch 'https://[^"]+/loopMIDISetup_(\d+(_\d+)+)\.zip') { throw "No download link on $page" }

    @{ URL32 = $Matches[0]; Version = $Matches[1].Replace('_', '.') }
}

update -ChecksumFor 32
