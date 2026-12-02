$path = 'lib/data/database/database_helper.dart'
$lines = Get-Content $path
$classLine = ($lines | Select-String -SimpleMatch 'class DatabaseHelper').LineNumber - 1
$markers = @(
  @{Name='database_open'; Text='  Future<void> _onOpen(Database db) async {'},
  @{Name='database_configure_create'; Text='  Future<void> _onConfigure(Database db) async {'},
  @{Name='database_schema'; Text='  Future<void> _onCreate(Database db, int version) async {'},
  @{Name='database_indexes'; Text='  Future<void> _createIndexes(Database db) async {'},
  @{Name='database_upgrade'; Text='  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {'},
  @{Name='database_v25_tables'; Text='  Future<void> _performV25UpgradeTables(Database db) async {'},
  @{Name='database_v25_migration'; Text='  Future<void> _performV25Migration(Database db) async {'},
  @{Name='database_interest_repair'; Text='  Future<int> fixInterestCalculations({'},
  @{Name='database_restore'; Text='  Future<void> upgradeRestoredDatabase() async {'},
  @{Name='database_lifecycle'; Text='  Future<void> close() async {'}
)
$starts = @()
foreach ($m in $markers) {
  $match = $lines | Select-String -SimpleMatch $m.Text | Select-Object -First 1
  if (-not $match) { throw "No se encontró: $($m.Text)" }
  $starts += @{Name=$m.Name; Index=$match.LineNumber - 1}
}
for ($i = 0; $i -lt $starts.Count; $i++) {
  $from = $starts[$i].Index
  $to = if ($i -lt $starts.Count - 1) { $starts[$i + 1].Index - 1 } else { $lines.Count - 2 }
  $part = @('part of ''database_helper.dart'';', '', "extension _$($starts[$i].Name) on DatabaseHelper {") + $lines[$from..$to] + '}'
  Set-Content -Path "lib/data/database/$($starts[$i].Name).dart" -Value $part -Encoding UTF8
}
$base = $lines[$classLine..($starts[0].Index - 1)] + '}'
$header = $lines[0..($classLine - 1)]
$parts = $starts | ForEach-Object { "part '$($_.Name).dart';" }
Set-Content -Path $path -Value ($header + '' + $parts + '' + $base) -Encoding UTF8
