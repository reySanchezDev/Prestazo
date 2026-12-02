$source = 'lib/presentation/screens/customers/customers_screen.dart'
$partFile = 'lib/presentation/screens/customers/customers_screen_items.dart'
$original = (& git show "HEAD:$source") -join "`n"
$start = $original.IndexOf('class _CustomerListItem')
if ($start -lt 0) { throw 'Original customer item block not found' }
$block = $original.Substring($start).TrimEnd()
$content = "part of 'customers_screen.dart';`n`n$block`n"
[IO.File]::WriteAllText((Resolve-Path $partFile), $content, [Text.UTF8Encoding]::new($false))
