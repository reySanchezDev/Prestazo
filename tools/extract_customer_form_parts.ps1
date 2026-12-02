$file = 'lib/presentation/screens/customers/customer_form_screen.dart'
$viewFile = 'lib/presentation/screens/customers/customer_form_view.dart'
$actionFile = 'lib/presentation/screens/customers/customer_form_actions.dart'
$text = Get-Content -LiteralPath $file -Raw
$start = $text.IndexOf("  @override`r`n  Widget build(BuildContext context)")
if ($start -lt 0) { $start = $text.IndexOf("  @override`n  Widget build(BuildContext context)") }
$end = $text.IndexOf('  Widget _buildCategoryDropdown()', $start)
if ($start -lt 0 -or $end -lt $start) { throw 'Customer form build block not found' }
$method = $text.Substring($start, $end - $start).TrimEnd()
$method = $method.Replace("  @override`r`n  Widget build(BuildContext context)", '  Widget _buildCustomerView(BuildContext context)')
$method = $method.Replace("  @override`n  Widget build(BuildContext context)", '  Widget _buildCustomerView(BuildContext context)')
$text = $text.Remove($start, $end - $start)
$text = $text.Insert($start, "  @override`n  Widget build(BuildContext context) => _buildCustomerView(context);`n`n")
$v = Get-Content -LiteralPath $viewFile -Raw
$v = $v.Replace('  Widget _buildCustomerView(BuildContext context) => const SizedBox.shrink();', $method)
[IO.File]::WriteAllText((Resolve-Path $viewFile), $v, [Text.UTF8Encoding]::new($false))

$start = $text.IndexOf('  void _showManualValidationError(')
$classClose = $text.LastIndexOf('}')
if ($start -lt 0 -or $classClose -le $start) { throw 'Customer form actions block not found' }
$block = $text.Substring($start, $classClose - $start).TrimEnd()
$text = $text.Remove($start, $classClose - $start)
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
$a = Get-Content -LiteralPath $actionFile -Raw
$a = $a.Replace('  void _showManualValidationError(String message) {}`r`n`r`n  Future<void> _submitForm() async {}', $block)
$a = $a.Replace("  void _showManualValidationError(String message) {}`n`n  Future<void> _submitForm() async {}", $block)
[IO.File]::WriteAllText((Resolve-Path $actionFile), $a, [Text.UTF8Encoding]::new($false))
