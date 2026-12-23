$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Cap's Windows installer isn't on GitHub. This address redirects to the newest release's own file,
# https://cdn.crabnebula.app/asset/<id>, which is served as Cap_<version>_x64-setup.exe.
$latestInstaller = 'https://cdn.crabnebula.app/download/cap/cap/latest/platform/nsis-x86_64'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $request = [Net.WebRequest]::Create($latestInstaller)
    $request.Method = 'HEAD'
    $response = $request.GetResponse()
    try {
        $url = $response.ResponseUri.GetLeftPart([UriPartial]::Path)
        $fileName = $response.Headers['Content-Disposition']
    } finally { $response.Close() }

    if ($url -notmatch '^https://cdn\.crabnebula\.app/asset/\w+$') { throw "Unexpected Cap download address: $url" }
    if ($fileName -notmatch 'Cap_(\d+(\.\d+)+)_x64-setup\.exe') { throw "Unexpected Cap installer name: $fileName" }

    @{ URL64 = $url; Version = $Matches[1] }
}

update -NoCheckUrl -ChecksumFor 64
