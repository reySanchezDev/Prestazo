$file = 'lib/presentation/screens/loans/loan_edit_screen.dart'
$viewFile = 'lib/presentation/screens/loans/loan_edit_view.dart'
$cardsFile = 'lib/presentation/screens/loans/loan_edit_cards.dart'
$fieldsFile = 'lib/presentation/screens/loans/loan_edit_fields.dart'
$widgetsFile = 'lib/presentation/screens/loans/loan_edit_widgets.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("  @override`r`n  Widget build(BuildContext context)")
if ($start -lt 0) { $start = $text.IndexOf("  @override`n  Widget build(BuildContext context)") }
$end = $text.IndexOf('  Widget _buildLoanInfoCard()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Loan edit build block not found' }
$view = $text.Substring($start, $end - $start).TrimEnd()
$view = $view.Replace("  @override`r`n  Widget build(BuildContext context)", '  Widget _buildLoanEditView(BuildContext context)')
$view = $view.Replace("  @override`n  Widget build(BuildContext context)", '  Widget _buildLoanEditView(BuildContext context)')
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, "  @override`n  Widget build(BuildContext context) => _buildLoanEditView(context);`n`n")
$start = $text.IndexOf('  Widget _buildLoanInfoCard()')
$end = $text.IndexOf('  Future<void> _saveLoan()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Loan edit cards block not found' }
$cards = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('  Widget _buildFrequencySelector()')
$end = $text.IndexOf('class _FrequencyOption', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Loan edit fields block not found' }
$fields = $text.Substring($start, $end - $start).TrimEnd()
$text = $text.Remove($start, $end - $start)
$start = $text.IndexOf('class _FrequencyOption')
$classClose = $text.LastIndexOf('}')
if ($start -lt 0 -or $classClose -le $start) { throw 'Loan edit widget block not found' }
$widgets = $text.Substring($start, $classClose - $start + 1).TrimEnd()
$text = $text.Remove($start, $classClose - $start + 1)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$v=Get-Content -LiteralPath $viewFile -Raw; $v=$v.Replace('  Widget _buildLoanEditView(BuildContext context) => const SizedBox.shrink();',$view); [IO.File]::WriteAllText((Resolve-Path $viewFile),$v,[Text.UTF8Encoding]::new($false))
$c=Get-Content -LiteralPath $cardsFile -Raw; $c=$c.Replace('  Widget _buildLoanInfoCard() => const SizedBox.shrink();',$cards); [IO.File]::WriteAllText((Resolve-Path $cardsFile),$c,[Text.UTF8Encoding]::new($false))
$f=Get-Content -LiteralPath $fieldsFile -Raw; $f=$f.Replace('  Widget _buildFrequencySelector() => const SizedBox.shrink();',$fields); [IO.File]::WriteAllText((Resolve-Path $fieldsFile),$f,[Text.UTF8Encoding]::new($false))
$w=Get-Content -LiteralPath $widgetsFile -Raw; $w=$w.Replace('// Frequency widgets are extracted mechanically.',$widgets); [IO.File]::WriteAllText((Resolve-Path $widgetsFile),$w,[Text.UTF8Encoding]::new($false))
