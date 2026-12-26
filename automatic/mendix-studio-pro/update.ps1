$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$releaseNotes = 'https://docs.mendix.com/releasenotes/studio-pro'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1'   = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'tools\ChocolateyUninstall.ps1' = @{
            "(\`$version = )'.*'" = "`$1'$($Latest.AppVersion)'"
        }
        'mendix-studio-pro.nuspec'      = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # The download page needs an account, so the version comes from the release notes
    $index = (Invoke-WebRequest "$releaseNotes/" -UseBasicParsing).Content
    $minor = [regex]::Matches($index, '/releasenotes/studio-pro/(\d+\.\d+)/') | ForEach-Object { [version] $_.Groups[1].Value } | Sort-Object | Select-Object -Last 1
    if (-not $minor) { throw 'No versions in the release notes' }

    $page = (Invoke-WebRequest "$releaseNotes/$minor/" -UseBasicParsing).Content
    $version = [regex]::Matches($page, '<h2[^>]*>\s*(\d+\.\d+\.\d+)\s*<') | ForEach-Object { [version] $_.Groups[1].Value } | Sort-Object | Select-Object -Last 1
    if (-not $version) { throw "No version in the release notes of $minor" }

    @{
        URL64        = "https://artifacts.rnd.mendix.com/modelers/Mendix-$version-Setup.exe"
        Version      = "$version"
        AppVersion   = "$version"
        ReleaseNotes = "$releaseNotes/$minor/"
    }
}

update -ChecksumFor 64
