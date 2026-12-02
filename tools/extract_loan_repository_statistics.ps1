$file = 'lib/data/repositories/loan_repository.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Get loan count')
$end = $text.LastIndexOf('}')
if ($start -lt 0 -or $end -lt $start) { throw 'Loan statistics block not found' }
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
