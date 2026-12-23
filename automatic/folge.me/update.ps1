$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$changelog = 'https://folge.me/changelog'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest $changelog -UseBasicParsing).Content
    $versions = [regex]::Matches($page, '\bv(\d+\.\d+\.\d+)\b') | ForEach-Object { [version] $_.Groups[1].Value }
    $version = $versions | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw 'No version on the Folge changelog page' }

    @{ URL64 = "https://cdn.folge.me/Folge-$version.exe"; Version = "$version" }
}

update -ChecksumFor 64
