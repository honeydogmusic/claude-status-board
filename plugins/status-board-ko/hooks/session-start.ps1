# SessionStart hook (Windows PowerShell 5.1+ / PowerShell 7).
# Looks for the status board up to 3 levels above the project folder and prints
# rules-board.md (+ board path) or rules-none.md as additionalContext JSON. Always exits 0.
# This file is ASCII only: Windows PowerShell 5.1 reads BOM-less scripts in the system code page.
# Non-ASCII text is emitted as \uXXXX escapes, so the output does not depend on console encoding.

# _admin\<status folder>\<board file>  (Korean names built from code points)
$BoardRel = '_admin\' + [string][char]0xD604 + [char]0xD669 + '\' + [char]0xD604 + [char]0xD669 + [char]0xD310 + '.md'

function ConvertTo-JsonString([string]$s) {
    $sb = New-Object System.Text.StringBuilder
    foreach ($ch in $s.ToCharArray()) {
        $c = [int]$ch
        if ($ch -eq '"') { [void]$sb.Append('\"') }
        elseif ($ch -eq '\') { [void]$sb.Append('\\') }
        elseif ($c -eq 10) { [void]$sb.Append('\n') }
        elseif ($c -eq 13) { [void]$sb.Append('\r') }
        elseif ($c -eq 9) { [void]$sb.Append('\t') }
        elseif ($c -lt 32 -or $c -gt 126) { [void]$sb.Append(('\u{0:x4}' -f $c)) }
        else { [void]$sb.Append($ch) }
    }
    return $sb.ToString()
}

try {
    $here = $PSScriptRoot
    $dir = $env:CLAUDE_PROJECT_DIR
    if (-not $dir) { $dir = (Get-Location).ProviderPath }

    $found = $null
    $d = $dir
    for ($i = 0; $i -le 3 -and $d; $i++) {
        $candidate = Join-Path $d $BoardRel
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $found = $candidate; break }
        $parent = Split-Path -Parent $d
        if (-not $parent -or $parent -eq $d) { break }
        $d = $parent
    }

    if ($found) { $rulesFile = Join-Path $here 'rules-board.md' } else { $rulesFile = Join-Path $here 'rules-none.md' }
    if (-not (Test-Path -LiteralPath $rulesFile -PathType Leaf)) { exit 0 }

    $text = [System.IO.File]::ReadAllText($rulesFile, (New-Object System.Text.UTF8Encoding($false)))
    $text = $text -replace "`r`n", "`n"
    if ($found) { $text = $text.Replace('{{BOARD}}', $found) }

    $json = '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"' + (ConvertTo-JsonString $text) + '"}}'
    [Console]::Out.WriteLine($json)
} catch {
}
exit 0
