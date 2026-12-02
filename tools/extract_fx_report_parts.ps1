$file = 'lib/presentation/screens/reports/fx_differential_report_screen.dart'
$viewFile = 'lib/presentation/screens/reports/fx_differential_report_view.dart'
$summaryFile = 'lib/presentation/screens/reports/fx_differential_report_summary.dart'
$detailFile = 'lib/presentation/screens/reports/fx_differential_report_detail.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("  @override`r`n  Widget build(BuildContext context)")
if ($start -lt 0) { $start = $text.IndexOf("  @override`n  Widget build(BuildContext context)") }
$end = $text.IndexOf('  Widget _buildDateRangeSelector()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'FX report build block not found' }
$view = $text.Substring($start, $end - $start).TrimEnd()
$view = $view.Replace("  @override`r`n  Widget build(BuildContext context)", '  Widget _buildFxReportView(BuildContext context)')
$view = $view.Replace("  @override`n  Widget build(BuildContext context)", '  Widget _buildFxReportView(BuildContext context)')
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, "  @override`n  Widget build(BuildContext context) => _buildFxReportView(context);`n`n")
$start = $text.IndexOf('  Widget _buildDateRangeSelector()')
$end = $text.IndexOf('  Widget _buildDetailList()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'FX report summary block not found' }
$summary = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('  Widget _buildDetailList()')
$classClose = $text.LastIndexOf('}')
if ($start -lt 0 -or $classClose -le $start) { throw 'FX report detail block not found' }
$detail = $text.Substring($start, $classClose - $start).TrimEnd()
$text = $text.Remove($start, $classClose - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$v = Get-Content -LiteralPath $viewFile -Raw
$v = $v.Replace('  Widget _buildFxReportView(BuildContext context) => const SizedBox.shrink();', $view)
[IO.File]::WriteAllText((Resolve-Path $viewFile), $v, [Text.UTF8Encoding]::new($false))
$s = Get-Content -LiteralPath $summaryFile -Raw
$s = $s.Replace('  Widget _buildDateRangeSelector() => const SizedBox.shrink();', $summary)
[IO.File]::WriteAllText((Resolve-Path $summaryFile), $s, [Text.UTF8Encoding]::new($false))
$d = Get-Content -LiteralPath $detailFile -Raw
$d = $d.Replace('  Widget _buildDetailList() => const SizedBox.shrink();', $detail)
[IO.File]::WriteAllText((Resolve-Path $detailFile), $d, [Text.UTF8Encoding]::new($false))
