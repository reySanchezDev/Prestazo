[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/data/repositories/billing_cycle_repository.dart'
$partPath = Join-Path $root 'lib/data/repositories/billing_cycle_active.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Future<BillingCycle?> getCurrentCycle(')
$classEnd = $source.LastIndexOf("`n}")
if ($start -lt 0 -or $classEnd -lt $start) { throw 'No se encontró getCurrentCycle.' }
$block = $source.Substring($start, $classEnd - $start).Trim() + "`n"
$updated = ($source.Remove($start, $classEnd - $start)).TrimEnd() + "`n"
$part = [System.IO.File]::ReadAllText($partPath) -replace "`r`n", "`n"
$partEnd = $part.LastIndexOf("`n}")
$part = $part.Insert($partEnd, "`n$block")
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
