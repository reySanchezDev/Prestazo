[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/core/widgets/clean_premium_nav_bar.dart'
$partPath = Join-Path $root 'lib/core/widgets/clean_premium_nav_bar_support.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('class _PulsePainter extends CustomPainter')
if ($start -lt 0) { throw 'No se encontró el soporte de CleanPremiumNavBar.' }
$block = $source.Substring($start).Trim() + "`n"
$updated = $source.Substring(0, $start).TrimEnd() + "`n"
$importsEnd = $updated.IndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'clean_premium_nav_bar_support.dart';`n")
$part = "part of 'clean_premium_nav_bar.dart';`n`n$block"
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
