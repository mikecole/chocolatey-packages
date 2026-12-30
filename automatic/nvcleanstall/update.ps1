$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# TechPowerUp's own pages have a bot check, so look up the newest version in winget's public manifests
$manifests = 'https://api.github.com/repos/microsoft/winget-pkgs/contents/manifests/t/TechPowerUp/NVCleanstall'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_BeforeUpdate {
    # The link only works with the user agent in the install script, which Chocolatey-AU's own download doesn't use
    $script = Get-Content "$PSScriptRoot\tools\chocolateyInstall.ps1" -Raw
    if ($script -notmatch "'User-Agent' = '([^']+)'") { throw 'No user agent in the install script' }
    $file = [IO.Path]::GetTempFileName()
    $client = New-Object System.Net.WebClient
    try {
        $client.Headers['User-Agent'] = $Matches[1]
        $client.DownloadFile($Latest.URL32, $file)
        $Latest.Checksum32 = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    } finally {
        $client.Dispose()
        Remove-Item $file -ErrorAction SilentlyContinue
    }
}

function global:au_GetLatest {
    $version = Invoke-RestMethod $manifests | ForEach-Object { $_ } | Where-Object { $_.type -eq 'dir' -and $_.name -match '^\d+(\.\d+)+$' } |
        ForEach-Object { [version] $_.name } | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No version in $manifests" }

    @{ URL32 = "https://closest-dl.techpowerup.com/files/NVCleanstall_$version.exe"; Version = "$version" }
}

# Chocolatey-AU checks links with its own user agent, which this one refuses; au_BeforeUpdate downloads the file anyway
update -ChecksumFor none -NoCheckUrl
