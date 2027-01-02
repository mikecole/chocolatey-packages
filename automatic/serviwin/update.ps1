$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://www.nirsoft.net/utils'

function global:au_SearchReplace {
    @{
        'tools\VERIFICATION.txt' = @{
            "(?i)(^\s*Version:\s*)(.*)"    = "`${1}$($Latest.Version)"
            "(?i)(^\s*checksum32:\s*)(.*)" = "`${1}$($Latest.Checksum32)"
            "(?i)(^\s*checksum64:\s*)(.*)" = "`${1}$($Latest.Checksum64)"
        }
    }
}

# The download links are always the same, so the package includes the files
function global:au_BeforeUpdate {
    foreach ($bits in '32', '64') {
        $url = $Latest."URL$bits"
        $zip = Join-Path $PSScriptRoot "tools\$(Split-Path -Leaf $url)"
        Invoke-WebRequest $url -OutFile $zip -UseBasicParsing
        $Latest."Checksum$bits" = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest "$downloads/serviwin.html" -UseBasicParsing
    if ($page.Content -notmatch 'ServiWin v(\d+\.\d+)') { throw 'No version on the ServiWin page' }

    @{ URL32 = "$downloads/serviwin.zip"; URL64 = "$downloads/serviwin-x64.zip"; Version = $Matches[1] }
}

update -ChecksumFor none
