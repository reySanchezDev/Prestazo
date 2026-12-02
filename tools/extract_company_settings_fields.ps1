$file = 'lib/presentation/screens/settings/company_settings_screen.dart'
$partFile = 'lib/presentation/screens/settings/company_settings_fields.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  Widget _buildInfoCard()')
$end = $text.IndexOf('  Future<void> _saveSettings()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Company settings field block not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('  // Extracted mechanically from the state class to keep its behavior intact.', $block)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
