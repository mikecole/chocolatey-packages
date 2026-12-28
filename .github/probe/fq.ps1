Copy-Item "$PSScriptRoot\..\..\icons\8bitdoultimatesoftware.png" picture.png
Run 'version' { fq --version }
Run 'all fields' { fq d picture.png | Select-Object -First 25 }
Run 'part' { fq ".chunks[0]" picture.png }
Run 'length' { fq -r ".chunks | length" picture.png }
