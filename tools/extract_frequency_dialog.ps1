[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/presentation/screens/settings/payment_frequencies_screen.dart'
$partPath = Join-Path $root 'lib/presentation/screens/settings/payment_frequency_dialog.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('class _FrequencyDialog extends ConsumerStatefulWidget')
if ($start -lt 0) { throw 'No se encontró _FrequencyDialog.' }
$block = $source.Substring($start).Trim() + "`n"
$updated = $source.Substring(0, $start).TrimEnd() + "`n"
$importsEnd = $updated.IndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'payment_frequency_dialog.dart';`n")
$part = "part of 'payment_frequencies_screen.dart';`n`n$block"
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
