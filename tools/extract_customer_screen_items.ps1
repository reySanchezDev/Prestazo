$file = 'lib/presentation/screens/customers/customers_screen.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('class _CustomerListItem')
$end = $text.LastIndexOf('}')
if ($start -lt 0 -or $end -lt $start) { throw 'Customer item block not found' }
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
