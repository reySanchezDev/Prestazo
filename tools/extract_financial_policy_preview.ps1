$file = 'lib/presentation/screens/settings/financial_policy_view.dart'
$partFile = 'lib/presentation/screens/settings/financial_policy_preview.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('                    // Live Preview')
$endMarker = '                    const SizedBox(height: 32),'
$end = $text.IndexOf($endMarker, $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Financial policy preview block not found' }
$block = $text.Substring($start, ($end + $endMarker.Length) - $start).TrimEnd()
$text = $text.Remove($start, ($end + $endMarker.Length) - $start)
$replacement = '                    ..._buildPolicyPreview(context, theme, l10n, currencySymbol),'
$text = $text.Insert($start, $replacement)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$method = @"
  List<Widget> _buildPolicyPreview(
    BuildContext context,
    ThemeData theme,
    S l10n,
    String currencySymbol,
  ) => <Widget>[
$block
  ];
"@
$part = $part.Replace('  ) => <Widget>[];', $method.TrimEnd())
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
