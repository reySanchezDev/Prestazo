$file = 'lib/presentation/screens/settings/monetary_settings_screen.dart'
$partFile = 'lib/presentation/screens/settings/monetary_settings_view.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("  @override`r`n  Widget build(BuildContext context)")
if ($start -lt 0) { $start = $text.IndexOf("  @override`n  Widget build(BuildContext context)") }
$end = $text.IndexOf('  Widget _buildInfoButton(', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Monetary settings build block not found' }
$method = $text.Substring($start, $end - $start).TrimEnd()
$method = $method.Replace("  @override`r`n  Widget build(BuildContext context)", '  Widget _buildMonetaryView(BuildContext context)')
$method = $method.Replace("  @override`n  Widget build(BuildContext context)", '  Widget _buildMonetaryView(BuildContext context)')
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, "  @override`n  Widget build(BuildContext context) => _buildMonetaryView(context);`n`n")
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('  Widget _buildMonetaryView(BuildContext context) => const SizedBox.shrink();', $method)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
