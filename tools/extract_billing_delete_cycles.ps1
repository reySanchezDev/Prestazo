[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/data/repositories/billing_cycle_repository.dart'
$partPath = Join-Path $root 'lib/data/repositories/billing_cycle_active.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Future<int> deleteBillingCyclesByLoan(')
$next = $source.IndexOf('  Future<double> getTotalPendingInterest', $start)
if ($start -lt 0 -or $next -lt $start) { throw 'No se encontró deleteBillingCyclesByLoan.' }
$block = $source.Substring($start, $next - $start).Trim() + "`n"
$updated = $source.Remove($start, $next - $start)
$part = [System.IO.File]::ReadAllText($partPath) -replace "`r`n", "`n"
$partEnd = $part.LastIndexOf("`n}")
$part = $part.Insert($partEnd, "`n$block")
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
