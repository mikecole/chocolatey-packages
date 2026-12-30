$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestDownload = 'https://folge.me/get-windows-release'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The download link redirects to the setup. Its name can have a suffix after the version, as in Folge-2.0.0-52f23.exe
    $request = [Net.WebRequest]::Create($latestDownload)
    $request.AllowAutoRedirect = $false
    $response = $request.GetResponse()
    $url = $response.Headers['Location']
    $response.Close()
    if ($url -notmatch '/Folge-(\d+\.\d+\.\d+)(-[0-9a-z]+)?\.exe$') { throw "Unexpected download link: $url" }

    @{ URL64 = $url; Version = $Matches[1] }
}

update -ChecksumFor 64
