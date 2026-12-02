$file = 'lib/presentation/screens/settings/financial_policy_screen.dart'
$partFile = 'lib/presentation/screens/settings/financial_policy_view.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("  @override`r`n  Widget build(BuildContext context)")
if ($start -lt 0) { $start = $text.IndexOf("  @override`n  Widget build(BuildContext context)") }
$classEnd = $text.LastIndexOf('}')
if ($start -lt 0 -or $classEnd -le $start) { throw 'Financial policy build block not found' }
$method = $text.Substring($start, $classEnd - $start).TrimEnd()
$method = $method.Replace("  @override`r`n  Widget build(BuildContext context)", '  Widget _buildPolicyView(BuildContext context)')
$method = $method.Replace("  @override`n  Widget build(BuildContext context)", '  Widget _buildPolicyView(BuildContext context)')
$text = $text.Remove($start, $classEnd - $start)
$text = $text.Insert($start, "  @override`n  Widget build(BuildContext context) => _buildPolicyView(context);`n")
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$part = $part.Replace('  Widget _buildPolicyView(BuildContext context) => const SizedBox.shrink();', $method)
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
