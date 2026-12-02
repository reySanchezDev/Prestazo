$file = 'lib/presentation/screens/reports/currency_differential_report_screen.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('/// Proveedor')
$end = $text.IndexOf('/// Pantalla', $start)
if ($start -lt 0 -or $end -lt 0) { throw 'Currency report data block not found' }
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
