$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')" = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $folder = 'https://www.spice-space.org/download/windows/spice-webdavd/'
    $page = Invoke-WebRequest $folder -UseBasicParsing
    $version = [regex]::Matches($page.Content, 'href="spice-webdavd-x64-(\d+(?:\.\d+)+)\.msi"') | ForEach-Object { [version] $_.Groups[1].Value } |
        Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw 'No installers in the folder' }
    @{ Version = "$version"; URL32 = "${folder}spice-webdavd-x86-$version.msi"; URL64 = "${folder}spice-webdavd-x64-$version.msi" }
}

update
