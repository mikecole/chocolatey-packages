$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://macroplant.com'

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
    $page = Invoke-WebRequest "$site/downloads" -UseBasicParsing
    $version = [regex]::Matches($page.Content, '/iexplorer/download/pc/complete/(5(?:\.\d+)+)"') |
        ForEach-Object { [version] $_.Groups[1].Value } | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw 'No version 5 of iExplorer for Windows on the downloads page' }

    @{ URL64 = "$site/iexplorer/download/pc/$version"; Version = "$version"; AppVersion = "$version" }
}

update -ChecksumFor 64
