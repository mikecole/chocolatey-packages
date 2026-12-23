$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The feed Outline Client's own updater reads. The GitHub releases stopped at 1.9.1.
$feed = 'https://s3.amazonaws.com/outline-releases/client/windows/latest.yml'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # S3 serves the file as binary, so Content may be a byte array
    $content = (Invoke-WebRequest $feed -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }

    if ($content -notmatch '(?m)^version:\s*(\d+(\.\d+)+)\s*$') { throw "No version in $feed" }
    $version = $Matches[1]
    if ($content -notmatch '(?m)^path:\s*(https://s3\.amazonaws\.com/outline-releases/\S+\.exe)\s*$') { throw "No installer link in $feed" }
    $url = $Matches[1]
    if ($url -notlike "*/$version/*") { throw "$feed says $version but links to $url" }

    @{ URL32 = $url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 32
