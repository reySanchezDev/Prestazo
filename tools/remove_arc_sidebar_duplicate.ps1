$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$path = Join-Path $root 'lib/core/widgets/arc_sidebar.dart'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$source = [System.IO.File]::ReadAllText($path) -replace "`r`n", "`n"
$start = $source.IndexOf('/// Elemento de men')
if ($start -lt 0) { throw 'No se encontró el bloque duplicado de ArcSideBar.' }
[System.IO.File]::WriteAllText($path, ($source.Substring(0, $start).TrimEnd() + "`n"), $utf8)
