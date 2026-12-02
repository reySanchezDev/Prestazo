[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$repositoryPath = Join-Path $root 'lib/data/repositories/cobrar_repository.dart'
$modelPath = Join-Path $root 'lib/data/models/customer_due_row.dart'
$source = [System.IO.File]::ReadAllText($repositoryPath) -replace "`r`n", "`n"
$start = $source.IndexOf('/// Model for raw customer due data from database')
$end = $source.IndexOf('/// Repository for "A Cobrar"', $start)
if ($start -lt 0 -or $end -lt 0) {
    throw 'No se encontró CustomerDueRow en cobrar_repository.dart.'
}

$model = $source.Substring($start, $end - $start).Trim() + "`n"
$updated = $source.Remove($start, $end - $start)
$updated = $updated.Replace("import 'package:sqflite/sqflite.dart';`n", "import 'package:sqflite/sqflite.dart';`nimport 'package:prestamos_app/data/models/customer_due_row.dart';`n")
[System.IO.File]::WriteAllText($repositoryPath, $updated, $utf8)
[System.IO.File]::WriteAllText($modelPath, $model, $utf8)
