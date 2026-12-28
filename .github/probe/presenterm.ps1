Copy-Item "$PSScriptRoot\slides.md" .
Run 'version' { presenterm --version }
Run 'help' { presenterm --help }
Run 'themes' { cmd /c "presenterm --current-theme 2>&1" }
