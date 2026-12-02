$file = 'lib/services/interest_calculation_service.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Calculate total debt for a loan based on payment type and settings')
$end = $text.IndexOf('  /// Calculate monthly interest for a loan', $start)
if ($start -lt 0 -or $end -lt 0) { throw 'Interest debt block not found' }
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
