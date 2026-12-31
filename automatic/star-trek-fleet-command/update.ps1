$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# What the small installer from the website downloads and runs
$url = 'https://installer.launcher.xsolla.com/xlauncher-builds/launcher_builds/12715/7082/prod/installer.exe'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The link is always the same, and only the launcher's changelog in the installer has the version.
    # It's a large file, so also take the checksum from this download.
    $folder = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid())"
    New-Item $folder -ItemType Directory | Out-Null
    try {
        $installer = Join-Path $folder 'installer.exe'
        (New-Object Net.WebClient).DownloadFile($url, $installer)
        & "$env:ChocolateyInstall\tools\7z.exe" e $installer "-o$folder" Changelog.txt -y | Out-Null
        $changelog = Get-Content (Join-Path $folder 'Changelog.txt') -Raw
        $checksum = (Get-FileHash $installer -Algorithm SHA256).Hash.ToLower()
    } finally { Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue }
    if ($changelog -notmatch '(?m)^## \[(\d+(\.\d+)+)\]') { throw "No version in the launcher's changelog" }

    @{ URL32 = $url; Version = $Matches[1]; Checksum32 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
