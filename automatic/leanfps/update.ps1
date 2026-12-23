$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# LeanFPS doesn't publish its builds on GitHub
$downloadPage = 'https://leanfps.com/download/'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest $downloadPage -UseBasicParsing).Content
    if ($page -notmatch 'https://dl\.leanfps\.com/windows/(?<version>\d+(\.\d+)+)/LeanFPS-Setup-\k<version>\.exe') {
        throw "No Windows installer link in $downloadPage"
    }

    @{ URL64 = $Matches[0]; Version = $Matches['version'] }
}

update -NoCheckUrl -ChecksumFor 64
