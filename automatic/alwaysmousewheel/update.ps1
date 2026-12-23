$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$site = 'https://www.softwareok.com'
$name = 'AlwaysMouseWheel'

function global:au_SearchReplace {
    @{
        'tools\VERIFICATION.txt' = @{
            "(?i)(^\s*Version:\s*)(.*)"     = "`${1}$($Latest.Version)"
            "(?i)(^\s*checksum32:\s*)(.*)"  = "`${1}$($Latest.Checksum32)"
            "(?i)(^\s*checksum64:\s*)(.*)"  = "`${1}$($Latest.Checksum64)"
        }
    }
}

# The download links are always the same, so the package includes the files
function global:au_BeforeUpdate {
    foreach ($bits in '32', '64') {
        $zip = Join-Path $PSScriptRoot "tools\$($name)$(if ($bits -eq '64') { '_x64' }).zip"
        Invoke-WebRequest $Latest."URL$bits" -OutFile $zip -UseBasicParsing
        $Latest."Checksum$bits" = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    }
}

function global:au_GetLatest {
    $page = (Invoke-WebRequest "$site/?seite=Microsoft/$name" -UseBasicParsing).Content
    if ($page -notmatch 'New in version\s+(\d+(\.\d+)+)') { throw "No version on the $name page" }

    @{ URL32 = "$site/Download/$name.zip"; URL64 = "$site/Download/$($name)_x64.zip"; Version = $Matches[1] }
}

# The download itself is the check. The site sometimes answers 503 to a request right before it.
update -NoCheckUrl -ChecksumFor none
