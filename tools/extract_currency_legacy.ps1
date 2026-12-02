[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/services/currency_service.dart'
$partPath = Join-Path $root 'lib/services/currency_legacy.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  // LEGACY METHODS')
$classEnd = $source.LastIndexOf("`n}")
if ($start -lt 0 -or $classEnd -lt $start) { throw 'No se encontraron los métodos legacy de CurrencyService.' }
$block = $source.Substring($start, $classEnd - $start).Trim() + "`n"
$updated = ($source.Remove($start, $classEnd - $start)).TrimEnd() + "`n"
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'currency_legacy.dart';`n")
$part = "part of 'currency_service.dart';`n`n/// Compatibilidad de tasas y agregación multi-moneda.`nmixin CurrencyLegacyMethods {`n  ExchangeRateRepository get _exchangeRateRepo;`n  AppSettings get _settings;`n  Future<({double rate, bool isDirect})?> getTodayRateWithDirection(String source, String target);`n`n$block`n}`n"
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
