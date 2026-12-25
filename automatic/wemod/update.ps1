$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$download = 'https://api.wemod.com/client/download'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'"   = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The download link of the website redirects to the installer of the newest version
    $request = [Net.WebRequest]::Create($download)
    $request.Method = 'HEAD'
    $request.AllowAutoRedirect = $false
    $response = $request.GetResponse()
    $url = $response.Headers['Location']
    $response.Close()
    if ($url -notmatch '^https://storage-cdn\.wemod\.com/.+-(\d+\.\d+\.\d+)\.exe$') { throw "Unexpected download link: $url" }

    @{ URL64 = $url; Version = $Matches[1]; AppVersion = $Matches[1] }
}

update -ChecksumFor 64
