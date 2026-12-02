$source = 'lib/data/repositories/payment_repository.dart'
$original = (& git show "HEAD:$source") -join "`n"
$definitions = @(
  @{ Name='queries'; Start='  /// Get all payments'; End='  /// Insert payment with allocations'; File='lib/data/repositories/payment_repository_queries.dart'; Header="part of 'payment_repository.dart';`n`n/// Read-only payment queries.`nmixin PaymentRepositoryQueries {`n  DatabaseHelper get _databaseHelper;`n" },
  @{ Name='allocations'; Start='  /// Insert payment with allocations (transaction)'; End='  /// Insert simple payment'; File='lib/data/repositories/payment_repository_allocations.dart'; Header="part of 'payment_repository.dart';`n`n/// Payment insertion and allocation operations.`nmixin PaymentRepositoryAllocations {`n  DatabaseHelper get _databaseHelper;`n" },
  @{ Name='mutations'; Start='  /// Insert simple payment (no allocations)'; End='  /// Get payment allocations'; File='lib/data/repositories/payment_repository_mutations.dart'; Header="part of 'payment_repository.dart';`n`n/// Payment update and void operations.`nmixin PaymentRepositoryMutations {`n  DatabaseHelper get _databaseHelper;`n" },
  @{ Name='statistics'; Start='  /// Get payment allocations'; End='  /// Register recovery payment'; File='lib/data/repositories/payment_repository_statistics.dart'; Header="part of 'payment_repository.dart';`n`n/// Payment allocation and reporting statistics.`nmixin PaymentRepositoryStatistics {`n  DatabaseHelper get _databaseHelper;`n" },
  @{ Name='recovery'; Start='  /// Register recovery payment'; End='  /// Helper to check and trigger auto-backup'; File='lib/data/repositories/payment_repository_recovery.dart'; Header="part of 'payment_repository.dart';`n`n/// Recovery payments and backup integration.`nmixin PaymentRepositoryRecovery {`n  DatabaseHelper get _databaseHelper;`n" }
)
foreach ($item in $definitions) {
  $start = $original.IndexOf($item.Start)
  $end = $original.IndexOf($item.End, $start)
  if ($start -lt 0 -or $end -lt $start) { throw "Could not extract $($item.Name)" }
  $block = $original.Substring($start, $end - $start).TrimEnd()
  [IO.File]::WriteAllText((Resolve-Path $item.File), "$($item.Header)`n$block`n}", [Text.UTF8Encoding]::new($false))
}
