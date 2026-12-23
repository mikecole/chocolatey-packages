$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/nix-community/NixOS-WSL/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.tag_name -notmatch '^\d+\.\d+\.\d+$') { throw "Unexpected NixOS-WSL release tag '$($release.tag_name)'" }
    $asset = @($release.assets) | Where-Object { $_.name -eq 'nixos.wsl' } | Select-Object -First 1
    $sumAsset = @($release.assets) | Where-Object { $_.name -eq 'nixos.wsl.sha256' } | Select-Object -First 1
    if (-not $asset -or -not $sumAsset) { throw "No nixos.wsl with a .sha256 in NixOS-WSL release $($release.tag_name)" }

    # Use the published checksum, rather than downloading 600 MB to calculate it
    $sum = (Invoke-WebRequest $sumAsset.browser_download_url -UseBasicParsing).Content
    if ($sum -is [byte[]]) { $sum = [Text.Encoding]::UTF8.GetString($sum) }
    if ($sum -notmatch '^\s*([0-9a-fA-F]{64})\b') { throw "Unexpected contents in $($sumAsset.browser_download_url)" }

    @{ URL64 = $asset.browser_download_url; Version = $release.tag_name; Checksum64 = $Matches[1].ToLower(); ChecksumType64 = 'sha256' }
}

update -NoCheckUrl -ChecksumFor none
