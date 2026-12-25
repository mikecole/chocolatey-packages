$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://droidcam.app/obs/'

# One link for each supported OBS Studio version, with "(OBS 33)" in its text. The file name is
# DroidCamOBS.Setup.2.5.1.exe, or DroidCamOBS.Setup.2.5.1.obs33_1.exe for a build added after the release.
$linkPattern = '(?s)<a\s[^>]*href="(?<url>[^"]+/DroidCamOBS\.Setup\.(?<version>\d+(?:\.\d+){1,2})(?:\.obs\d+_(?<build>\d+))?\.exe)"[^>]*>(?:(?!</a>).)*\(OBS (?<obs>\d+(?:\.\d+)?)\+?\)'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'droidcamobs.nuspec' = @{
            '(<dependency id="obs-studio" version=")[^"]*' = "`${1}$($Latest.ObsVersion)"
        }
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest $downloads -UseBasicParsing).Content
    $newest = [regex]::Matches($page, $linkPattern) | ForEach-Object {
        $obs = $_.Groups['obs'].Value
        if ($obs -notmatch '\.') { $obs += '.0' }
        $version = $_.Groups['version'].Value
        if ($_.Groups['build'].Success) {
            # A new build of the same release needs a higher package version: 2.5.1.obs33_1 becomes 2.5.1.3301
            $parts = @($version -split '\.') + '0' | Select-Object -First 3
            $version = '{0}.{1}{2:00}' -f ($parts -join '.'), ([version] $obs).Major, [int] $_.Groups['build'].Value
        }
        [pscustomobject] @{ Url = $_.Groups['url'].Value; Version = $version; Obs = [version] $obs }
    } | Sort-Object Obs, { [version] $_.Version } -Descending | Select-Object -First 1
    if (-not $newest) { throw "No Windows installer with an OBS version on $downloads" }

    @{ URL64 = $newest.Url; Version = $newest.Version; ObsVersion = "$($newest.Obs).0" }
}

update -NoCheckUrl -ChecksumFor 64
