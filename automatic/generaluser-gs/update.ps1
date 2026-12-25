$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$repo = 'mrbumpy409/GeneralUser-GS'
$file = 'GeneralUser-GS.sf2'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # There are no releases or tags: use the commit that last changed the file, and the version in its documentation
    $commit = @(Invoke-RestMethod "https://api.github.com/repos/$repo/commits?path=$file&per_page=1")[0].sha
    $readme = Invoke-RestMethod "https://raw.githubusercontent.com/$repo/$commit/documentation/README.md"
    if ($readme -notmatch 'version (\d+(\.\d+)+)') { throw "No version in the documentation of commit $commit" }

    @{ URL32 = "https://raw.githubusercontent.com/$repo/$commit/$file"; Version = $Matches[1] }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 32 would leave the download in the tools folder, and so in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
