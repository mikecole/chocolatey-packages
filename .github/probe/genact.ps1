Run 'version' { genact --version }
Run 'list' { genact --list-modules }
Run 'time limit' { cmd /c "genact -m cargo -m terraform --exit-after-time 3s >out.txt" }
Get-Content out.txt -Tail 3 | Write-Host
$p = Background genact @()
