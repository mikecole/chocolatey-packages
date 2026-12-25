$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://registry.npmjs.org/@zowe/cli/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'zowe-cli.nuspec' = @{
            '(<dependency id="nodejs" version=")[^"]*' = "`${1}$($Latest.Node)"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.engines.node -notmatch '^>=\s*(\d+(\.\d+)*)$') { throw "Unexpected Node.js requirement: $($release.engines.node)" }
    $node = $Matches[1]

    @{ URL32 = $release.dist.tarball; Version = $release.version; Node = $node }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 32 would leave the download in the tools folder, and so in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
