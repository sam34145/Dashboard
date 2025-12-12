# Quick fix for the null reference error
$htmlFile = "index.html"
$content = Get-Content $htmlFile -Raw -Encoding UTF8

# Wrap the exportPdf event listener in a null check
$oldCode = "document.getElementById('exportPdf').addEventListener('click', async () => {"
$newCode = "const exportPdfBtn = document.getElementById('exportPdf');`n    if (exportPdfBtn) {`n      exportPdfBtn.addEventListener('click', async () => {"

$content = $content -replace [regex]::Escape($oldCode), $newCode

# Close the if block at the end of the export PDF handler
$oldEnd = "      btn.innerHTML = oldText;`r`n    });"
$newEnd = "        btn.innerHTML = oldText;`r`n      });`r`n    }"

$content = $content -replace [regex]::Escape($oldEnd), $newEnd

# Save
[System.IO.File]::WriteAllText("$PWD\index.html", $content, [System.Text.UTF8Encoding]::new($false))

Write-Host "✅ Fixed null reference error"
