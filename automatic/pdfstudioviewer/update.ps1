$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://download.qoppa.com/pdfstudioviewer/PDFStudioViewer_win64.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same, and only the installer itself has the version. It's a large file, so also
    # take the checksum from this download.
    $exe = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).exe"
    try {
        # The server refuses requests without a user agent
        $client = New-Object Net.WebClient
        $client.Headers['User-Agent'] = 'chocolatey command line'
        $client.DownloadFile($url, $exe)
        # The version text in the installer is garbled, but the numbers are right
        $info = (Get-Item $exe).VersionInfo
        $version = '{0}.{1}.{2}' -f $info.FileMajorPart, $info.FileMinorPart, $info.FileBuildPart
        $checksum = (Get-FileHash $exe -Algorithm SHA256).Hash.ToLower()
    } finally {
        Remove-Item $exe -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version in the installer: $version" }

    @{ URL64 = $url; Version = $version; Checksum64 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
