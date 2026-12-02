[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sourcePath = Join-Path $root 'lib/core/widgets/arc_sidebar.dart'
$partPath = Join-Path $root 'lib/core/widgets/arc_sidebar_support.dart'
$source = [System.IO.File]::ReadAllText($sourcePath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Widget _buildMenuItem(')
$end = $source.IndexOf("`n}`n`n/// Elemento de men", $start)
if ($start -lt 0 -or $end -lt $start) { throw 'No se encontró el bloque auxiliar de ArcSideBar.' }
$method = $source.Substring($start, $end - $start).Trim() + "`n"
$tail = $source.Substring($end + 3).Trim() + "`n"
$updated = ($source.Remove($start, $end - $start)).TrimEnd() + "`n"
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'arc_sidebar_support.dart';`n")
$part = "part of 'arc_sidebar.dart';`n`nextension _ArcSidebarMenu on ArcSideBarState {`n$method`n}`n`n$tail"
[System.IO.File]::WriteAllText($sourcePath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
