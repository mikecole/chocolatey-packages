$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version -replace '-.*')'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # Granola's guide for administrators gives this link. It leads to the newest installer, which has the version in its name
    $request = [Net.WebRequest]::Create('https://api.granola.ai/v1/download-latest-windows')
    $request.Method = 'HEAD'
    $response = $request.GetResponse()
    $url = $response.ResponseUri.AbsoluteUri
    $response.Close()
    if ($url -notmatch '/Granola-(\d+\.\d+\.\d+)-win-x64\.exe$') { throw "Unexpected download link: $url" }
    @{ Version = $Matches[1]; URL64 = $url }
}

update -ChecksumFor 64
