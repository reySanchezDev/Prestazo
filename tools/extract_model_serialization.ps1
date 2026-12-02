[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Move-ModelSerialization {
    param(
        [Parameter(Mandatory)] [string]$ModelPath,
        [Parameter(Mandatory)] [string]$PartPath,
        [Parameter(Mandatory)] [string]$ModelName,
        [Parameter(Mandatory)] [string]$StartMarker,
        [Parameter(Mandatory)] [string]$EndMarker
    )

    $modelFile = Join-Path $root $ModelPath
    $partFile = Join-Path $root $PartPath
    $source = [System.IO.File]::ReadAllText($modelFile) -replace "`r`n", "`n"
    if ($source.Contains("part '$([System.IO.Path]::GetFileName($PartPath))';")) {
        return
    }

    $start = $source.IndexOf($StartMarker)
    $end = $source.IndexOf($EndMarker, $start)
    if ($start -lt 0 -or $end -lt 0) {
        throw "No se encontró el bloque de serialización en $ModelPath."
    }

    $block = $source.Substring($start, $end - $start).TrimEnd()
    $updated = $source.Remove($start, $end - $start)
    $importEnd = $updated.IndexOf("\n", $updated.IndexOf("import "))
    $partDirective = "part '$([System.IO.Path]::GetFileName($PartPath))';"
    $updated = $updated.Insert($importEnd + 1, "$partDirective`n")

    $extension = "part of '$([System.IO.Path]::GetFileName($ModelPath))';`n`nextension ${ModelName}Serialization on $ModelName {`n$block`n}`n"
    [System.IO.File]::WriteAllText($modelFile, $updated, $utf8)
    [System.IO.File]::WriteAllText($partFile, $extension, $utf8)
}

Move-ModelSerialization `
    -ModelPath 'lib/data/models/payment.dart' `
    -PartPath 'lib/data/models/payment_serialization.dart' `
    -ModelName 'Payment' `
    -StartMarker '  /// Convert to database map' `
    -EndMarker "  @override`n  List<Object?> get props"

Move-ModelSerialization `
    -ModelPath 'lib/data/models/loan.dart' `
    -PartPath 'lib/data/models/loan_serialization.dart' `
    -ModelName 'Loan' `
    -StartMarker '  /// Convert to database map' `
    -EndMarker "  @override`n  List<Object?> get props"
