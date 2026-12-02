$file = 'lib/data/providers/cobrar_provider.dart'
$partFile = 'lib/data/providers/cobrar_notifier_queries.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  /// Fetch customers with due information')
$provider = $text.IndexOf('/// Provider for A Cobrar screen', $start)
$classClose = $text.LastIndexOf('}', $provider)
if ($start -lt 0 -or $classClose -le $start) { throw 'Cobrar query block not found' }
$methodEnd = $classClose
$block = $text.Substring($start, $methodEnd - $start).TrimEnd()
$text = $text.Remove($start, $methodEnd - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('  Ref get _ref;', "  Ref get _ref;`n`n$block")
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
