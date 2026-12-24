$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestDownload = 'https://account.duetdisplay.com/api/download/windows'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"     = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The download link redirects to the setup. While Duet rolls out a new version, a cookie decides who gets it,
    # so ask for both groups and take the older version: the newer one follows once everyone gets it.
    $setups = foreach ($group in 0, 1) {
        $request = [Net.WebRequest]::Create($latestDownload)
        $request.AllowAutoRedirect = $false
        $request.Headers['Cookie'] = "duet_download_group_windows=$group"
        $response = $request.GetResponse()
        $url = $response.Headers['Location']
        $response.Close()
        if ($url -notmatch '/DuetDisplay-(\d+(-\d+)+)\.exe$') { throw "Unexpected download link: $url" }
        @{ URL64 = $url; Version = $Matches[1] -replace '-', '.' }
    }

    $setups | Sort-Object { [version] $_.Version } | Select-Object -First 1
}

update -ChecksumFor 64
