[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/services/payment_service.dart'
$partPath = Join-Path $root 'lib/services/payment_allocations.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  /// Calculate suggested allocations for a payment amount')
$end = $source.IndexOf('  /// Process a capital recovery payment', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'No se encontró calculateAllocations.' }
$block = $source.Substring($start, $end - $start).Trim() + "`n"
$updated = $source.Remove($start, $end - $start)
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'payment_allocations.dart';`n")
$part = "part of 'payment_service.dart';`n`n/// Algoritmo de asignación de pagos y sus dependencias de dominio.`nextension PaymentServiceAllocations on PaymentService {`n$block`n}`n"
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
