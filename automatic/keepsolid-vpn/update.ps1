$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestDownload = 'https://www.vpnunlimited.com/api/keepsolid/vpn-download?platform=windows'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The download link redirects to the newest version
    $request = [Net.WebRequest]::Create($latestDownload)
    $request.AllowAutoRedirect = $false
    $response = $request.GetResponse()
    $url = $response.Headers['Location']
    $response.Close()
    if ($url -notmatch '/VPN_Unlimited_v?(\d+([._]\d+)+)\.exe$') { throw "Unexpected download link: $url" }

    @{ URL64 = $url; Version = $Matches[1] -replace '_', '.' }
}

update -ChecksumFor 64
