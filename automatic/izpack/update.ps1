$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$repository = 'https://repo1.maven.org/maven2/org/codehaus/izpack/izpack-dist'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_BeforeUpdate {
    # Not with -ChecksumFor, which would leave the installer in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

function global:au_GetLatest {
    $metadata = [xml] (Invoke-WebRequest "$repository/maven-metadata.xml" -UseBasicParsing).Content
    $version = @($metadata.metadata.versioning.versions.version) | Where-Object { $_ -match '^\d+(\.\d+)+$' } |
        Sort-Object { [version] $_ } -Descending | Select-Object -First 1
    if (-not $version) { throw 'No version found' }

    @{ URL32 = "$repository/$version/izpack-dist-$version-installer.jar"; Version = $version }
}

update -ChecksumFor none
