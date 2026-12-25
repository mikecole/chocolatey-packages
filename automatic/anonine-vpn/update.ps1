$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$download = 'https://anonine.com/download-client?platform=win'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The download link redirects to a file with the version in its name
    $request = [Net.WebRequest]::Create($download)
    $request.UserAgent = 'chocolatey command line'
    $response = $request.GetResponse()
    $url = $response.ResponseUri.AbsoluteUri
    $response.Close()
    if ($url -notmatch '/anonine-(\d+(\.\d+)+)\.exe$') { throw "Unexpected download: $url" }

    @{ URL32 = $url; Version = $Matches[1] }
}

update -NoCheckUrl -ChecksumFor 32
