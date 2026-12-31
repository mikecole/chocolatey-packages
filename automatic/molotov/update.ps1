$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$folder = 'https://desktop-app.molotov.tv/stable/win32/x64'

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
    # The file that the app itself checks for updates. Each line is: <sha1> Molotov-<version>-full.nupkg <size>
    $content = (Invoke-WebRequest "$folder/RELEASES" -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }
    $version = [regex]::Matches($content, 'Molotov-(\d+(?:\.\d+)+)-full\.nupkg') | ForEach-Object { $_.Groups[1].Value } |
        Sort-Object { [version] $_ } | Select-Object -Last 1
    if (-not $version) { throw "No version in $folder/RELEASES" }

    @{ URL64 = "$folder/Molotov-$version%20Setup.exe"; Version = $version; AppVersion = $version }
}

update -ChecksumFor 64
