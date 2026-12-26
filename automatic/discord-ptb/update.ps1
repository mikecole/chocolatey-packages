$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# There are new builds every few days, and the app updates itself, so only publish one in ten
$minimumStep = 10

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'"   = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $request = [Net.WebRequest]::Create('https://discord.com/api/downloads/distributions/app/installers/latest?channel=ptb&platform=win&arch=x64')
    $request.AllowAutoRedirect = $false
    $response = $request.GetResponse()
    $url = $response.Headers['Location']
    $response.Close()
    if ($url -notmatch '/win/x64/(1\.0\.(\d+))/DiscordPTBSetup\.exe$') { throw "Unexpected installer link: $url" }
    $version = $Matches[1]
    $build = [int] $Matches[2]

    [xml] $nuspec = Get-Content "$PSScriptRoot\discord-ptb.nuspec"
    $current = [version] $nuspec.package.metadata.version
    if ([version] $version -gt $current -and $current.Minor -eq 0 -and $build - $current.Build -lt $minimumStep) {
        Write-Host "Build $build is less than $minimumStep builds newer than $($current.Build)"
        $url = $url.Replace("/$version/", "/$current/")
        $version = "$current"
    }

    @{ URL64 = $url; Version = $version; AppVersion = $version }
}

update -ChecksumFor 64
