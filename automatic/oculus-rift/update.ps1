$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$download = 'https://www.oculus.com/download_app/?id=1582076955407037'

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
    # The download link redirects to a file with its own id, which always stays the same version
    $request = [Net.HttpWebRequest]::Create($download)
    $request.AllowAutoRedirect = $false
    $request.UserAgent = 'Mozilla/5.0'
    $response = $request.GetResponse()
    $location = $response.Headers['Location']
    $response.Close()
    if ($location -notmatch '/binaries/download/\?id=(\d+)') { throw 'No file id behind the download link' }
    $url = "https://securecdn.oculus.com/binaries/download/?id=$($Matches[1])"

    # No page shows the version, so read it from the installer
    $file = Join-Path ([IO.Path]::GetTempPath()) 'oculus-setup.exe'
    (New-Object Net.WebClient).DownloadFile($url, $file)
    $version = [version] (Get-Item $file).VersionInfo.FileVersion
    Remove-Item $file
    if (-not $version -or $version.Major -lt 1) { throw 'No version in the installer' }

    $version = $version.ToString(3)
    @{ URL64 = $url; Version = $version; AppVersion = $version }
}

update -ChecksumFor 64
