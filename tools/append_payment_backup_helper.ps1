$source = 'lib/data/repositories/payment_repository.dart'
$original = (& git show "HEAD:$source") -join "`n"
$start = $original.IndexOf('  /// Helper to check and trigger auto-backup')
$end = $original.LastIndexOf('}')
if ($start -lt 0 -or $end -le $start) { throw 'Payment backup helper not found' }
$block = $original.Substring($start, $end - $start).TrimEnd()
$file = 'lib/data/repositories/payment_repository_recovery.dart'
$text = Get-Content -LiteralPath $file -Raw
$text = $text.Replace("`n}", "`n`n$block`n}")
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
