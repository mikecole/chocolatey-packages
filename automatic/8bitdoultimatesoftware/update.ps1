$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://download.8bitdo.com/Ultimate-Software/8BitDo-Ultimate-Software-for-Windows.zip'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same. Only the folder in the archive has the version.
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).zip"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $zip)
        $archive = [IO.Compression.ZipFile]::OpenRead($zip)
        try { $entries = @($archive.Entries.FullName) } finally { $archive.Dispose() }
    } finally {
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
    }
    if ("$($entries[0])" -notmatch 'V(\d+(\.\d+)+)[\\/]') { throw "No version in the archive's folder name: $($entries[0])" }

    @{ URL32 = $url; Version = $Matches[1] }
}

update -ChecksumFor 32
