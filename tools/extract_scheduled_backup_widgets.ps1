[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$screenPath = Join-Path $root 'lib/presentation/screens/settings/scheduled_backup_screen.dart'
$partPath = Join-Path $root 'lib/presentation/screens/settings/scheduled_backup_widgets.dart'
$source = [System.IO.File]::ReadAllText($screenPath) -replace "`r`n", "`n"
$start = $source.IndexOf('  Widget _buildSectionTitle(')
$classEnd = $source.LastIndexOf("`n}")
if ($start -lt 0 -or $classEnd -lt $start) { throw 'No se encontraron helpers de ScheduledBackupScreen.' }
$block = $source.Substring($start, $classEnd - $start).Trim() + "`n"
$updated = ($source.Remove($start, $classEnd - $start)).TrimEnd() + "`n"
$importsEnd = $updated.LastIndexOf("`n", $updated.IndexOf('import '))
$updated = $updated.Insert($importsEnd + 1, "part 'scheduled_backup_widgets.dart';`n")
$part = "part of 'scheduled_backup_screen.dart';`n`n/// Widgets auxiliares del respaldo programado.`nextension _ScheduledBackupWidgets on _ScheduledBackupScreenState {`n$block`n}`n"
[System.IO.File]::WriteAllText($screenPath, $updated, $utf8)
[System.IO.File]::WriteAllText($partPath, $part, $utf8)
