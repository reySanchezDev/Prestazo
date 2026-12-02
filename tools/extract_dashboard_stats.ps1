[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$providerPath = Join-Path $root 'lib/data/providers/dashboard_provider.dart'
$modelPath = Join-Path $root 'lib/data/models/dashboard_stats.dart'
$source = [System.IO.File]::ReadAllText($providerPath) -replace "`r`n", "`n"
$start = $source.IndexOf('/// Dashboard statistics state')
$end = $source.IndexOf('/// Notifier for dashboard statistics', $start)
if ($start -lt 0 -or $end -lt 0) { throw 'No se encontró DashboardStats.' }
$model = "import 'package:prestamos_app/core/utils/currency_utils.dart';`nimport 'package:prestamos_app/data/models/currency_context.dart';`n`n" + $source.Substring($start, $end - $start).Trim() + "`n"
$updated = $source.Remove($start, $end - $start)
$updated = $updated.Replace("import 'package:prestamos_app/data/models/currency_context.dart';`n", "import 'package:prestamos_app/data/models/currency_context.dart';`nimport 'package:prestamos_app/data/models/dashboard_stats.dart';`n")
[System.IO.File]::WriteAllText($providerPath, $updated, $utf8)
[System.IO.File]::WriteAllText($modelPath, $model, $utf8)
