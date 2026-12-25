$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://hyperos.mi.com/font-download/MiSans.zip'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # Neither the link nor the site has a version, so use the archive's date
    $request = [Net.WebRequest]::Create($url)
    $request.Method = 'HEAD'
    $response = $request.GetResponse()
    $date = $response.Headers['Last-Modified']
    $response.Close()
    if (-not $date) { throw "No date for $url" }
    $version = [DateTimeOffset]::Parse($date, [Globalization.CultureInfo]::InvariantCulture).UtcDateTime.ToString('yyyy.M.d')

    @{ URL32 = $url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 32
