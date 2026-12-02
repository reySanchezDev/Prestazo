$file = 'lib/data/providers/cobrar_provider.dart'
$partFile = 'lib/data/providers/cobrar_models.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('class CustomerDueInfo')
$end = $text.IndexOf('enum CobrarFilter', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Cobrar models block not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('// Models are extracted mechanically by tools/extract_cobrar_models.ps1.', $block)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
