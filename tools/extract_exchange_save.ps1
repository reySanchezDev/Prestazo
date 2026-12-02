[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/presentation/screens/settings/exchange_rate_form_screen.dart'
$partPath = Join-Path $root 'lib/presentation/screens/settings/exchange_rate_form_selector.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Future<void> _save() async {')
$end = $source.IndexOf('  @override', $start)
if ($start -lt 0 -or $end -lt 0) { throw 'No se encontró _save en exchange_rate_form_screen.dart.' }
$block = $source.Substring($start, $end - $start).Trim() + "`n"
$updated = $source.Remove($start, $end - $start)
$part = [System.IO.File]::ReadAllText($partPath) -replace "`r`n", "`n"
$partEnd = $part.LastIndexOf("`n}")
$part = $part.Insert($partEnd, "`n$block")
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
