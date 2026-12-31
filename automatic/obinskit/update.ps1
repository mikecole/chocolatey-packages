$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://www.hexcore.xyz'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*\`$version\s*=\s*)('.*')"    = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*\`$url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*\`$checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*\`$url64\s*=\s*)('.*')"      = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*\`$checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

# The checksums on the page don't match the files, so download them and check their signature instead.
# This can take longer than the daily run allows for one package. If it fails with a timeout, start the Update packages
# workflow with only_packages set to obinskit, which allows more.
function global:au_BeforeUpdate {
    . "$PSScriptRoot\tools\helpers.ps1"
    foreach ($bits in '32', '64') {
        $file = Join-Path ([IO.Path]::GetTempPath()) "obinskit-$($Latest.AppVersion)-$bits.exe"
        Save-SlowDownload $Latest."URL$bits" $file
        $signature = Get-AuthenticodeSignature $file
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Taicang Zhigengniao') {
            throw "The signature of $($Latest."URL$bits") is $($signature.Status), by $($signature.SignerCertificate.Subject)"
        }
        $Latest."Checksum$bits" = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
        Write-Host "$($bits)-bit: signature valid, checksum $($Latest."Checksum$bits")"
        Remove-Item $file -Force
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest "$site/obinskit/releases" -UseBasicParsing).Content
    if ($page -notmatch '(?s)<script id="__NEXT_DATA__"[^>]*>(.+?)</script>') { throw 'No release data on the releases page' }
    $release = ($Matches[1] | ConvertFrom-Json).props.pageProps.releases |
        Where-Object { $_.version -match '^\d+(\.\d+)+$' -and $_.windows } | Sort-Object { [version] $_.version } -Descending | Select-Object -First 1
    if (-not $release) { throw 'No Windows release on the releases page' }

    $x86 = $release.windows.'32bit'
    $x64 = $release.windows.'64bit'
    if ($x86.url -notlike '*.exe' -or $x64.url -notlike '*.exe') { throw "ObinsKit $($release.version) has no 32-bit or no 64-bit installer" }

    @{
        AppVersion = $release.version
        Version    = $release.version
        URL32      = "$site/occ/$($x86.url)"
        URL64      = "$site/occ/$($x64.url)"
    }
}

# au_BeforeUpdate downloads the files, because Chocolatey-AU's own download can't continue after a lost connection
update -ChecksumFor none
