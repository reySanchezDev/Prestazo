$file = 'lib/presentation/screens/cobrar/cobrar_screen.dart'
$partFile = 'lib/presentation/screens/cobrar/cobrar_customer_due_card.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('class _CustomerDueCard')
$end = $text.LastIndexOf('}')
if ($start -lt 0 -or $end -lt $start) { throw 'Cobrar card block not found' }
$block = $text.Substring($start, $end - $start + 1).TrimEnd()
$text = $text.Remove($start, $end - $start + 1)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('// Customer card is extracted mechanically by tools/extract_cobrar_card.ps1.', $block)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
