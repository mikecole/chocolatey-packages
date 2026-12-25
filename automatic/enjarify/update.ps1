$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = )'.*'"             = "`$1'$($Latest.Tag)'"
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The project has version tags, but no releases
    $tags = Invoke-RestMethod 'https://api.github.com/repos/Storyyeller/enjarify/tags?per_page=100'
    $tag = $tags.name | Where-Object { $_ -match '^\d+(\.\d+)+$' } | Sort-Object { [version] $_ } | Select-Object -Last 1
    if (-not $tag) { throw 'No version tags' }

    @{ URL32 = "https://github.com/Storyyeller/enjarify/archive/refs/tags/$tag.zip"; Version = $tag; Tag = $tag }
}

update -NoCheckUrl -ChecksumFor 32
