$file = 'lib/presentation/screens/customers/customer_detail_screen.dart'
$sectionsFile = 'lib/presentation/screens/customers/customer_detail_sections.dart'
$actionsFile = 'lib/presentation/screens/customers/customer_detail_actions.dart'
$widgetsFile = 'lib/presentation/screens/customers/customer_detail_widgets.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf('  Widget _buildSliverAppBar(')
$end = $text.IndexOf('  Widget _buildQuickActions(', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Customer detail section block not found' }
$sections = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('  Widget _buildQuickActions(')
$end = $text.IndexOf('class _SummaryItem', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Customer detail action block not found' }
$actions = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('class _SummaryItem')
$end = $text.LastIndexOf('}')
if ($start -lt 0 -or $end -lt $start) { throw 'Customer detail widgets block not found' }
$widgets = $text.Substring($start, $end - $start + 1).TrimEnd()
$text = $text.Remove($start, $end - $start + 1)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$s = Get-Content -LiteralPath $sectionsFile -Raw
$s = $s.Replace('  // Extracted mechanically by tools/extract_customer_detail_parts.ps1.', $sections)
[IO.File]::WriteAllText((Resolve-Path $sectionsFile), $s, [Text.UTF8Encoding]::new($false))
$a = Get-Content -LiteralPath $actionsFile -Raw
$a = $a.Replace('  // Extracted mechanically by tools/extract_customer_detail_parts.ps1.', $actions)
[IO.File]::WriteAllText((Resolve-Path $actionsFile), $a, [Text.UTF8Encoding]::new($false))
$w = Get-Content -LiteralPath $widgetsFile -Raw
$w = $w.Replace('// Detail widgets are extracted mechanically by tools/extract_customer_detail_parts.ps1.', $widgets)
[IO.File]::WriteAllText((Resolve-Path $widgetsFile), $w, [Text.UTF8Encoding]::new($false))
