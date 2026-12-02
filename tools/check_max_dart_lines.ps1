[CmdletBinding()]
param([int]$MaximumLines = 300)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$violations = @(
    Get-ChildItem (Join-Path $projectRoot 'lib') -Recurse -Filter '*.dart' |
        Where-Object { $_.FullName -notmatch '\\l10n\\' } |
        ForEach-Object {
            $lineCount = (Get-Content -LiteralPath $_.FullName).Count
            if ($lineCount -gt $MaximumLines) {
                [pscustomobject]@{
                    Lines = $lineCount
                    File = $_.FullName.Substring($projectRoot.Length + 1)
                }
            }
        }
)

if ($violations.Count -gt 0) {
    $violations | Sort-Object Lines -Descending | Format-Table -AutoSize
    throw "Se encontraron $($violations.Count) archivos sobre $MaximumLines líneas."
}

Write-Host "OK: ningún archivo Dart mantenible supera $MaximumLines líneas." -ForegroundColor Green
