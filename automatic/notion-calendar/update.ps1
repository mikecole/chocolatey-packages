$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The feed for the app's own updater
$site = 'https://calendar-desktop-release.notion-static.com'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $feed = (Invoke-WebRequest "$site/latest.yml" -UseBasicParsing).Content
    if ($feed -is [byte[]]) { $feed = [Text.Encoding]::UTF8.GetString($feed) }
    if ($feed -notmatch '(?m)^version: (\d+(\.\d+)+)\r?$') { throw 'No version in the Notion Calendar feed' }
    $version = $Matches[1]
    if ($feed -notmatch '(?m)^path: (Notion Calendar Setup [\d.]+\.exe)\r?$') { throw 'No installer in the Notion Calendar feed' }

    @{ URL64 = "$site/$([uri]::EscapeDataString($Matches[1]))"; Version = $version }
}

update -ChecksumFor 64
