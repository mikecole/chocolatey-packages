# AU Packages Template: https://github.com/majkinetor/au-packages-template

param([string[]] $Name, [string] $ForcedPackages, [string] $Root = "$PSScriptRoot\automatic")

Import-Module Chocolatey-AU

if (Test-Path $PSScriptRoot/update_vars.ps1) { . $PSScriptRoot/update_vars.ps1 }

$Options = [ordered]@{
    Timeout       = 100                                     #Connection timeout in seconds
    UpdateTimeout = if ($Name) { 5400 } else { 1200 }       #Update timeout in seconds. Longer for a run of only some packages, because obinskit's downloads are very slow
    Threads       = 10                                      #Number of background jobs to use
    Push          = $Env:au_Push -eq 'true'                 #Push to chocolatey
    PluginPath    = ''                                      #Path to user plugins
    IgnoreOn      = @(                                      #Error message parts to set the package ignore status
      'Could not create SSL/TLS secure channel'
      'Could not establish trust relationship'
      'The operation has timed out'
      'Internal Server Error'
      'Service Temporarily Unavailable'
    )
    RepeatOn      = @(                                      #Error message parts on which to repeat package updater
      'Could not create SSL/TLS secure channel'
      'Could not establish trust relationship'
      'Unable to connect'
      'The remote name could not be resolved'
      'Choco pack failed with exit code 1'
      'The operation has timed out'
      'Internal Server Error'
      'An exception occurred during a WebClient request'
      'remote session failed with an unexpected state'
    )
    #RepeatSleep   = 250                                    #How much to sleep between repeats in seconds, by default 0
    #RepeatCount   = 2                                      #How many times to repeat on errors, by default 1

    Report = @{
        Type = 'markdown'                                   #Report type: markdown or text
        Path = "$PSScriptRoot\Update-AUPackages.md"         #Path where to save the report
        Params= @{                                          #Report parameters:
            Github_UserRepo = $Env:github_user_repo         #  Markdown: shows user info in upper right corner
            NoAppVeyor  = $true                             #  Markdown: do not show AppVeyor build shield
            UserMessage = "[History](#update-history)"       #  Markdown, Text: Custom user message to show
            NoIcons     = $false                            #  Markdown: don't show icon
            IconSize    = 32                                #  Markdown: icon size
            Title       = ''                                #  Markdown, Text: TItle of the report, by default 'Update-AUPackages'
        }
    }

    History = @{
        Lines = 30                                          #Number of lines to show
        Github_UserRepo = $Env:github_user_repo             #User repo to be link to commits
        Path = "$PSScriptRoot\Update-History.md"            #Path where to save history
    }

    Gist = if ($Env:gist_id) {                              #Skipped when gist_id is empty (GitHub Actions dry runs)
        @{
            Id     = $Env:gist_id                           #Your gist id
            ApiKey = $Env:github_api_key                    #Your github api key, with the gist scope
            Path   = "$PSScriptRoot\Update-AUPackages.md", "$PSScriptRoot\Update-History.md"       #List of files to add to the gist
        }
    } else {}

    Git = @{
        User     = ''                                       #Empty: push with the credentials git already has
        Password = ''                                       #(on GitHub Actions, the token actions/checkout set up)
    }

    RunInfo = @{
        Exclude = 'password', 'apikey'                      #Option keys which contain those words will be removed
        Path    = "$PSScriptRoot\update_info.xml"           #Path where to save the run info
    }

    ForcedPackages = $ForcedPackages -split ' '
    BeforeEach = {
        param($PackageName, $Options )

        # Log in to GitHub's API, which allows few requests per hour without a login. This runs in
        # the job of each package, so update.ps1 can just call Invoke-RestMethod.
        # The token only goes to api.github.com, never to the other sites the scripts use.
        if ($Env:github_api_token) {
            function global:Invoke-RestMethod {
                $login = @{}
                $url = @($args | ? { "$_" -match '^https?://' })[0]
                if ("$url" -match '^https://api\.github\.com/' -and $args -notcontains '-Headers') {
                    $login.Headers = @{ Authorization = "Bearer $Env:github_api_token" }
                }
                Microsoft.PowerShell.Utility\Invoke-RestMethod @args @login
            }
        }

        # Chocolatey refuses updates (403) of a package until its first version is approved, so don't push
        # those: AU then lists the package as ignored, and a later run pushes the newest version.
        # update.ps1 changes the nuspec, so get the version that was submitted now.
        $global:au_SubmittedVersion = ([xml](Get-Content "$PackageName.nuspec" -Raw -Encoding UTF8)).package.metadata.version
        function global:Push-UnlessInFirstModeration {
            $id = Split-Path $PWD -Leaf
            $waiting = $false
            try {
                $gallery = 'https://community.chocolatey.org/api/v2'
                $web = @{ UseBasicParsing = $true; TimeoutSec = 60; ErrorAction = 'Stop' }
                # This list only has approved versions
                $approved = [xml](Invoke-WebRequest "$gallery/FindPackagesById()?id='$id'" @web).Content
                if (!$approved.feed) { throw 'unexpected answer from the gallery' }
                if (!$approved.feed.entry) {
                    $submitted = [xml](Invoke-WebRequest "$gallery/Packages(Id='$id',Version='$au_SubmittedVersion')" @web).Content
                    $waiting = $submitted.entry.properties.PackageStatus -eq 'Submitted'
                }
            } catch {
                # Such as a 404 for a package that was never pushed. If it is in moderation after all, the push fails.
                Write-Host "Couldn't check if $id is in moderation: $_"
            }
            if ($waiting) {
                Write-Host "Waiting for moderation: the first version, $au_SubmittedVersion, isn't approved yet, so the update wasn't pushed"
                $global:LASTEXITCODE = 0   # AU takes anything else as a failed push
                return 'ignore'
            }
            Chocolatey-AU\Push-Package @args
        }
        # An alias, because importing Chocolatey-AU in update.ps1 would replace a function
        Set-Alias Push-Package Push-UnlessInFirstModeration -Scope Global

        $p = $Options.ForcedPackages | ? { $_ -match "^${PackageName}(?:\:(.+))*$" }
        if (!$p) { return }

        $global:au_Force   = $true
        $global:au_Version = ($p -split ':')[1]
    }
}

if ($ForcedPackages) { Write-Host "FORCED PACKAGES: $ForcedPackages" }
$global:au_Root = $Root                                    #Path to the AU packages
# updateall returns the AUPackage results (one per package, failures have .Error set),
# not AU's info object: that only goes to plugins and update_info.xml.
$global:au_Results = updateall -Name $Name -Options $Options

