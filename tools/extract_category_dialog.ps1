[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/presentation/screens/settings/customer_categories_screen.dart'
$partPath = Join-Path $root 'lib/presentation/screens/settings/customer_categories_dialog.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Future<void> _showCategoryDialog(')
$end = $source.IndexOf('  Future<void> _confirmDelete(', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'No se encontró _showCategoryDialog.' }
$block = $source.Substring($start, $end - $start).Trim() + "`n"
$updated = $source.Remove($start, $end - $start)
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'customer_categories_dialog.dart';`n")
$part = "part of 'customer_categories_screen.dart';`n`n// Methods remain in the same library to preserve private state access.`n// ignore_for_file: invalid_use_of_protected_member`nexttension _CustomerCategoryDialog on _CustomerCategoriesScreenState {`n$block`n}`n"
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
