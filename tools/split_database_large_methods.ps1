$targets = @(
  @{Path='lib/data/database/database_open.dart'; Method='_onOpen'; Type='open'},
  @{Path='lib/data/database/database_schema.dart'; Method='_onCreate'; Type='schema'},
  @{Path='lib/data/database/database_upgrade.dart'; Method='_onUpgrade'; Type='upgrade'}
)
$allParts = @()
foreach ($target in $targets) {
  $lines = Get-Content $target.Path
  $methodLine = ($lines | Select-String -SimpleMatch "Future<void> $($target.Method)(").LineNumber - 1
  $extensionLine = ($lines | Select-String -SimpleMatch "extension _database_$($target.Type)").LineNumber - 1
  $commentIndexes = @()
  for ($i = $methodLine + 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^    //') { $commentIndexes += $i }
  }
  if ($commentIndexes.Count -eq 0) { throw "No se encontraron bloques en $($target.Path)" }
  $calls = @()
  for ($i = 0; $i -lt $commentIndexes.Count; $i++) {
    $from = $commentIndexes[$i]
    $to = if ($i -lt $commentIndexes.Count - 1) { $commentIndexes[$i + 1] - 1 } else { $lines.Count - 2 }
    $name = "database_$($target.Type)_chunk_$('{0:D2}' -f ($i + 1))"
    $part = @('part of ''database_helper.dart'';', '', "extension _$name on DatabaseHelper {") + "  Future<void> _$name(Database db) async {" + $lines[$from..$to] + @('  }', '}')
    $file = "lib/data/database/$name.dart"
    Set-Content -Path $file -Value $part -Encoding UTF8
    $allParts += "part '$name.dart';"
    $calls += "    await _$name(db);"
  }
  $replacement = @('part of ''database_helper.dart'';', '', "extension _database_$($target.Type) on DatabaseHelper {", "  Future<void> $($target.Method)(Database db) async {") + $calls + @('  }', '}')
  Set-Content -Path $target.Path -Value $replacement -Encoding UTF8
}
$mainPath = 'lib/data/database/database_helper.dart'
$main = Get-Content $mainPath
$insertAt = ($main | Select-String -SimpleMatch "part 'database_lifecycle.dart';").LineNumber
$main = $main[0..($insertAt - 1)] + $allParts + $main[$insertAt..($main.Count - 1)]
Set-Content -Path $mainPath -Value $main -Encoding UTF8
