$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/yokoffing/Betterfox/releases/latest'
$files = [ordered] @{ firefox = 'user.js'; zen = 'zen/user.js'; waterfox = 'waterfox/user.js' }

function global:au_SearchReplace {
    $verification = @{ '(yokoffing/Betterfox/)[^/]+(/(?:zen/|waterfox/)?user\.js)' = "`${1}$($Latest.Tag)`${2}" }
    foreach ($name in $files.Keys) { $verification["(?i)(^\s*$name checksum:\s*).*"] = "`${1}$($Latest.Hashes[$name])" }
    @{
        'tools\VERIFICATION.txt' = $verification
        'betterfox.nuspec'       = @{ '(<releaseNotes>.*/tag/)[^<]*(</releaseNotes>)' = "`${1}$($Latest.Tag)`${2}" }
    }
}

# The package includes the files
function global:au_BeforeUpdate {
    $Latest.Hashes = @{}
    foreach ($name in $files.Keys) {
        $file = "$PSScriptRoot\tools\$name.user.js"
        Invoke-WebRequest "https://raw.githubusercontent.com/yokoffing/Betterfox/$($Latest.Tag)/$($files[$name])" -OutFile $file -UseBasicParsing
        if ((Get-Content $file -Raw) -notmatch 'user_pref\(') { throw "No settings in $($files[$name]) of $($Latest.Tag)" }
        $Latest.Hashes[$name] = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    }
}

function global:au_GetLatest {
    $tag = (Invoke-RestMethod $latestRelease).tag_name
    if ($tag -notmatch '^v?(\d+(\.\d+)+)$') { throw "Unexpected version: $tag" }

    @{ Version = $Matches[1]; Tag = $tag }
}

update -ChecksumFor none
