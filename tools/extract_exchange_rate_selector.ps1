[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/presentation/screens/settings/exchange_rate_form_screen.dart'
$partPath = Join-Path $root 'lib/presentation/screens/settings/exchange_rate_form_selector.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Widget _buildCurrencySelector({')
$classEnd = $source.LastIndexOf("`n}")
if ($start -lt 0 -or $classEnd -lt $start) { throw 'No se encontró _buildCurrencySelector.' }
$block = $source.Substring($start, $classEnd - $start).Trim() + "`n"
$updated = ($source.Remove($start, $classEnd - $start)).TrimEnd() + "`n"
$importsEnd = $updated.IndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'exchange_rate_form_selector.dart';`n")
$part = "part of 'exchange_rate_form_screen.dart';`n`nextension _ExchangeRateCurrencySelector on _ExchangeRateFormScreenState {`n$block`n}`n"
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
