$file = 'lib/presentation/screens/reports/reports_screen.dart'
$paths = @{
  view='lib/presentation/screens/reports/reports_view.dart'
  realized='lib/presentation/screens/reports/reports_realized.dart'
  projected='lib/presentation/screens/reports/reports_projected.dart'
  actions='lib/presentation/screens/reports/reports_actions.dart'
}
$text = Get-Content -LiteralPath $file -Raw
$start=$text.IndexOf("  @override`r`n  Widget build(BuildContext context)"); if($start -lt 0){$start=$text.IndexOf("  @override`n  Widget build(BuildContext context)")}
$end=$text.IndexOf('  Widget _buildRealizedTab()', $start); if($start -lt 0 -or $end -lt $start){throw 'Reports build not found'}
$view=$text.Substring($start,$end-$start).TrimEnd(); $view=$view.Replace("  @override`r`n  Widget build(BuildContext context)",'  Widget _buildReportsView(BuildContext context)').Replace("  @override`n  Widget build(BuildContext context)",'  Widget _buildReportsView(BuildContext context)'); $text=$text.Remove($start,$end-$start); $text=$text.Insert($start,"  @override`n  Widget build(BuildContext context) => _buildReportsView(context);`n`n")
$start=$text.IndexOf('  Widget _buildRealizedTab()'); $end=$text.IndexOf('  Widget _buildProjectedTab()', $start); if($start -lt 0 -or $end -lt $start){throw 'Reports realized block not found'}; $realized=$text.Substring($start,$end-$start).TrimEnd(); $text=$text.Remove($start,$end-$start)
$start=$text.IndexOf('  Widget _buildProjectedTab()'); $end=$text.IndexOf('  Future<void> _shareReport()', $start); if($start -lt 0 -or $end -lt $start){throw 'Reports projected block not found'}; $projected=$text.Substring($start,$end-$start).TrimEnd(); $text=$text.Remove($start,$end-$start)
$start=$text.IndexOf('  Future<void> _shareReport()'); $classClose=$text.LastIndexOf('}'); if($start -lt 0 -or $classClose -le $start){throw 'Reports actions block not found'}; $actions=$text.Substring($start,$classClose-$start).TrimEnd(); $text=$text.Remove($start,$classClose-$start)
[IO.File]::WriteAllText((Resolve-Path $file),$text,[Text.UTF8Encoding]::new($false))
$v=Get-Content $paths.view -Raw; $v=$v.Replace('  Widget _buildReportsView(BuildContext context) => const SizedBox.shrink();',$view); [IO.File]::WriteAllText((Resolve-Path $paths.view),$v,[Text.UTF8Encoding]::new($false))
$r=Get-Content $paths.realized -Raw; $r=$r.Replace('  Widget _buildRealizedTab() => const SizedBox.shrink();',$realized); [IO.File]::WriteAllText((Resolve-Path $paths.realized),$r,[Text.UTF8Encoding]::new($false))
$p=Get-Content $paths.projected -Raw; $p=$p.Replace('  Widget _buildProjectedTab() => const SizedBox.shrink();',$projected); [IO.File]::WriteAllText((Resolve-Path $paths.projected),$p,[Text.UTF8Encoding]::new($false))
$a=Get-Content $paths.actions -Raw; $a=$a.Replace('  Future<void> _shareReport() async {}',$actions); [IO.File]::WriteAllText((Resolve-Path $paths.actions),$a,[Text.UTF8Encoding]::new($false))
