$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://storage.googleapis.com/soundlyapp/soundly-setup.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"   = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same, and only the installer itself has the version. It's a large file, so also
    # take the checksum from this download.
    $exe = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).exe"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $exe)
        $version = (Get-Item $exe).VersionInfo.FileVersion.Trim()
        $checksum = (Get-FileHash $exe -Algorithm SHA256).Hash.ToLower()
    } finally {
        Remove-Item $exe -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version in the installer: $version" }

    @{ URL32 = $url; Version = $version; Checksum32 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
