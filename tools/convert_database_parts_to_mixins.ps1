$dir = 'lib/data/database'
$partFiles = Get-ChildItem "$dir/database_*.dart" | Where-Object { $_.Name -ne 'database_helper.dart' }
function Pascal([string]$value) {
  return (($value -split '_') | ForEach-Object { if($_){ $_.Substring(0,1).ToUpper()+$_.Substring(1) } }) -join ''
}
$mixinNames = @()
foreach ($file in $partFiles) {
  $name = Pascal ([System.IO.Path]::GetFileNameWithoutExtension($file.Name))
  $mixinNames += $name
  $lines = Get-Content $file.FullName
  $lines[2] = "mixin $name on DatabaseHelperBase {"
  $lines = $lines -replace 'extension ', 'mixin '
  $lines = $lines -replace ' on DatabaseHelper \{', ' on DatabaseHelperBase {'
  Set-Content -Path $file.FullName -Value $lines -Encoding UTF8
}
$schema='lib/data/database/database_schema.dart'; (Get-Content $schema) -replace 'Future<void> _onCreate\(Database db\)', 'Future<void> _onCreate(Database db, int version)' | Set-Content $schema -Encoding UTF8
$upgrade='lib/data/database/database_upgrade.dart'; $u=Get-Content $upgrade; $u=$u -replace 'Future<void> _onUpgrade\(Database db\)', 'Future<void> _onUpgrade(Database db, int oldVersion, int newVersion)'; $u=$u -replace '_database_upgrade_chunk_(\d+)\(db\)', '_database_upgrade_chunk_$1(db, oldVersion, newVersion)'; Set-Content $upgrade -Value $u -Encoding UTF8
Get-ChildItem "$dir/database_upgrade_chunk_*.dart" | ForEach-Object { $p=$_.FullName; $v=Get-Content $p; $v=$v -replace 'Future<void> (_database_upgrade_chunk_\d+)\(Database db\)', 'Future<void> $1(Database db, int oldVersion, int newVersion)'; Set-Content $p -Value $v -Encoding UTF8 }
$p10="$dir/database_schema_chunk_10.dart"; (Get-Content $p10) -replace '\$policyNow', 'DateTime.now().toIso8601String()' | Set-Content $p10 -Encoding UTF8
$p18="$dir/database_schema_chunk_18.dart"; (Get-Content $p18) -replace '\$now', 'DateTime.now().toIso8601String()' | Set-Content $p18 -Encoding UTF8
$mainPath="$dir/database_helper.dart"; $main=Get-Content $mainPath; $classLine=($main|Select-String -SimpleMatch 'class DatabaseHelper {').LineNumber-1; $header=$main[0..($classLine-1)]; $body=$main[($classLine+1)..($main.Count-1)]; $body=$body | Where-Object { $_ -notmatch 'factory DatabaseHelper|DatabaseHelper\._internal\(\)|static final DatabaseHelper _instance' }; $abstract=@('  Future<void> _onOpen(Database db);','  Future<void> _onConfigure(Database db);','  Future<void> _onCreate(Database db, int version);','  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion);'); foreach($f in $partFiles){$n=Pascal ([System.IO.Path]::GetFileNameWithoutExtension($f.Name)); $part=Get-Content $f.FullName; $sig=$part|Select-String -Pattern '^  Future<void> _database_'|ForEach-Object{$_.Line.TrimEnd('{').Trim()}; foreach($s in $sig){$abstract += "  $s;"}}; $abstract = $abstract -replace ' async;$',';'; $base=@('abstract class DatabaseHelperBase {','  DatabaseHelperBase._internal();')+$body[0..($body.Count-2)]+$abstract+@('}'); $derived=@('class DatabaseHelper extends DatabaseHelperBase with') + (($mixinNames|ForEach-Object{"  $_,"})) + @('{','  factory DatabaseHelper() => _instance;','  DatabaseHelper._internal() : super._internal();','  static final DatabaseHelper _instance = DatabaseHelper._internal();','}'); Set-Content -Path $mainPath -Value ($header+$derived+$base) -Encoding UTF8
