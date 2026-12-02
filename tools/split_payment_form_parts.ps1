$path = 'lib/presentation/screens/payments/payment_form_screen.dart'
$lines = Get-Content $path
function Find([string]$text, [int]$skip=0) {
  $m = $lines | Select-String -SimpleMatch $text | Select-Object -Skip $skip -First 1
  if (-not $m) { throw "No se encontró: $text" }
  return $m.LineNumber - 1
}
$ranges = @(
  @{Name='payment_form_lifecycle'; From=(Find '  void initState()'); To=(Find '  @override' 2)},
  @{Name='payment_form_view'; From=(Find '  @override' 3); To=(Find '  Widget _buildCustomerSelector')},
  @{Name='payment_form_customer'; From=(Find '  Widget _buildCustomerSelector'); To=(Find '  Widget _buildLoanSelector')},
  @{Name='payment_form_loan'; From=(Find '  Widget _buildLoanSelector'); To=(Find '  Widget _buildPaymentTypeSelector')},
  @{Name='payment_form_type'; From=(Find '  Widget _buildPaymentTypeSelector'); To=(Find '  Widget _buildDatePicker')},
  @{Name='payment_form_allocation'; From=(Find '  Widget _buildDatePicker'); To=(Find '  Future<void> _submitPayment')},
  @{Name='payment_form_submission'; From=(Find '  Future<void> _submitPayment'); To=(Find '  void _handleError')},
  @{Name='payment_form_tail'; From=(Find '  void _handleError'); To=($lines.Count - 1)}
)
$used = @{}
foreach ($r in $ranges) {
  $to = $r.To - 1
  if ($r.Name -eq 'payment_form_tail') { $to = $lines.Count - 2 }
  $body = @('part of ''payment_form_screen.dart'';', '', "extension _$($r.Name) on _PaymentFormScreenState {") + $lines[$r.From..$to] + '}'
  Set-Content -Path "lib/presentation/screens/payments/$($r.Name).dart" -Value $body -Encoding UTF8
  for ($i=$r.From; $i -le $to; $i++) { $used[$i] = $true }
}
$main = @()
for ($i=0; $i -lt $lines.Count; $i++) { if (-not $used.ContainsKey($i)) { $main += $lines[$i] } }
$importsEnd = ($main | Select-String -Pattern '^import ' | Select-Object -Last 1).LineNumber
$parts = $ranges | ForEach-Object { "part '$($_.Name).dart';" }
$main = $main[0..($importsEnd - 1)] + '' + $parts + $main[$importsEnd..($main.Count - 1)]
Set-Content -Path $path -Value $main -Encoding UTF8
