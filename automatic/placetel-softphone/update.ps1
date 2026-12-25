$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$download = 'https://cisco.softversion.de/softphones/placetel_standard_pro_cti.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same, and only the file itself has the version
    $file = Join-Path ([IO.Path]::GetTempPath()) 'placetel_standard_pro_cti.exe'
    try {
        (New-Object Net.WebClient).DownloadFile($download, $file)
        $version = "$((Get-Item $file).VersionInfo.FileVersion)".Trim()
        $checksum = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    }
    finally {
        Remove-Item $file -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+){3}$') { throw "Unexpected version '$version' in the installer" }

    @{ URL32 = $download; Version = $version; Checksum32 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
