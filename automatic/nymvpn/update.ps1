$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The feed for the app's own updater. Not the latest GitHub release, because some are only for other systems.
$feed = 'https://raw.githubusercontent.com/nymtech/nym-vpn-client/refs/heads/develop/.pkg/tauri-updater/stable.json'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $latest = Invoke-RestMethod $feed
    $url = $latest.platforms.'windows-x86_64'.url
    if ($url -notlike 'https://github.com/nymtech/nym-vpn-client/releases/download/*_x64-setup.exe') { throw "Unexpected NymVPN download: $url" }

    @{ URL64 = $url; Version = $latest.version }
}

update -ChecksumFor 64
