Copy-Item "$PSScriptRoot\..\..\icons\mayo.png", "$PSScriptRoot\..\..\icons\actual-budget.png" .
Run 'version' { pdfcpu version }
Run 'import' { pdfcpu import one.pdf mayo.png; pdfcpu import two.pdf actual-budget.png }
Run 'merge' { pdfcpu merge all.pdf one.pdf two.pdf }
Run 'info' { pdfcpu info all.pdf }
New-Item pages -ItemType Directory | Out-Null
Run 'split' { pdfcpu split all.pdf pages }
Check 'two pages' { @(Get-ChildItem pages).Count -eq 2 }
Run 'optimize' { pdfcpu optimize all.pdf small.pdf }
Run 'help' { pdfcpu help | Select-Object -First 60 }
Check 'settings folder' { Test-Path "$env:APPDATA\pdfcpu" }
