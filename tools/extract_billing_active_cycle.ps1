[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/data/repositories/billing_cycle_repository.dart'
$partPath = Join-Path $root 'lib/data/repositories/billing_cycle_active.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Future<BillingCycle?> getActiveCycle(')
$classEnd = $source.LastIndexOf("`n}")
if ($start -lt 0 -or $classEnd -lt $start) { throw 'No se encontró getActiveCycle.' }
$block = $source.Substring($start, $classEnd - $start).Trim() + "`n"
$updated = ($source.Remove($start, $classEnd - $start)).TrimEnd() + "`n"
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'billing_cycle_active.dart';`n")
$part = "part of 'billing_cycle_repository.dart';`n`n/// Consulta del ciclo activo de un préstamo.`nextension BillingCycleActive on BillingCycleRepository {`n$block`n}`n"
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
