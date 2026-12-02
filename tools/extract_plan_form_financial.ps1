$file = 'lib/presentation/screens/settings/plan_form_view.dart'
$partFile = 'lib/presentation/screens/settings/plan_form_financial_view.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("                  const Divider(),`r`n                  const SizedBox(height: 16),`r`n                  Text(l10n.financialData")
if ($start -lt 0) { $start = $text.IndexOf("                  const Divider(),`n                  const SizedBox(height: 16),`n                  Text(l10n.financialData") }
$end = $text.IndexOf("                ],`r`n              ),", $start)
if ($end -lt 0) { $end = $text.IndexOf("                ],`n              ),", $start) }
if ($start -lt 0 -or $end -lt $start) { throw 'Plan financial section not found' }
$block = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, '                  ..._buildFinancialSection(context, theme, l10n),')
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$part = Get-Content -LiteralPath $partFile -Raw
$method = @"
  List<Widget> _buildFinancialSection(
    BuildContext context,
    ThemeData theme,
    S l10n,
  ) => <Widget>[
$block
  ];
"@
$part = $part.Replace('  ) => <Widget>[];', $method.TrimEnd())
[IO.File]::WriteAllText((Resolve-Path $partFile), $part, [Text.UTF8Encoding]::new($false))
