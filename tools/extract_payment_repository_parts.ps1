$file='lib/data/repositories/payment_repository.dart'
$defs=@{
 queries=@{start='  /// Get all payments';end='  /// Insert payment with allocations';path='lib/data/repositories/payment_repository_queries.dart';placeholder='  DatabaseHelper get _databaseHelper;'}
 allocations=@{start='  /// Insert payment with allocations (transaction)';end='  /// Insert simple payment';path='lib/data/repositories/payment_repository_allocations.dart';placeholder='  DatabaseHelper get _databaseHelper;'}
 mutations=@{start='  /// Insert simple payment';end='  /// Get payment allocations';path='lib/data/repositories/payment_repository_mutations.dart';placeholder='  DatabaseHelper get _databaseHelper;'}
 statistics=@{start='  /// Get payment allocations';end='  /// Register recovery payment';path='lib/data/repositories/payment_repository_statistics.dart';placeholder='  DatabaseHelper get _databaseHelper;'}
 recovery=@{start='  /// Register recovery payment';end='  /// Get the next receipt number';path='lib/data/repositories/payment_repository_recovery.dart';placeholder='  DatabaseHelper get _databaseHelper;'}
}
$text=Get-Content -LiteralPath $file -Raw
foreach($key in 'queries','allocations','mutations','statistics'){
  $d=$defs[$key];$s=$text.IndexOf($d.start);$e=$text.IndexOf($d.end,$s);if($s-lt 0-or$e-lt$s){throw "Payment $key block not found"};$block=$text.Substring($s,$e-$s).TrimEnd();$text=$text.Remove($s,$e-$s);$p=Get-Content -LiteralPath $d.path -Raw;$p=$p.Replace($d.placeholder,"$($d.placeholder)`n`n$block");[IO.File]::WriteAllText((Resolve-Path $d.path),$p,[Text.UTF8Encoding]::new($false))
}
# Recovery block: extract recovery and its backup helper, preserving the class closing brace.
$d=$defs.recovery;$s=$text.IndexOf($d.start);$classClose=$text.LastIndexOf('}');if($s-lt 0-or$classClose-le$s){throw 'Payment recovery block not found'};$block=$text.Substring($s,$classClose-$s).TrimEnd();$text=$text.Remove($s,$classClose-$s);$p=Get-Content -LiteralPath $d.path -Raw;$p=$p.Replace($d.placeholder,"$($d.placeholder)`n`n$block");[IO.File]::WriteAllText((Resolve-Path $d.path),$p,[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Resolve-Path $file),$text,[Text.UTF8Encoding]::new($false))
