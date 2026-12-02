$path = 'lib/presentation/screens/loans/loan_form_fields.dart'
$lines = Get-Content $path
function Find-Line([string]$text) {
  $match = $lines | Select-String -SimpleMatch $text | Select-Object -First 1
  if (-not $match) { throw "No se encontró: $text" }
  return $match.LineNumber - 1
}
$start = Find-Line '  Widget _buildExchangeRateField()'
$customer = Find-Line '  Widget _buildCustomerInfo()'
$currency = Find-Line '  Widget _buildCurrencySelector()'
$plan = Find-Line '  Widget _buildPlanSelector()'
$end = $lines.Count - 1
function Make-Part($name, $from, $to) {
  $value = @('part of ''loan_form_screen.dart'';', '', "extension _$name on _LoanFormScreenState {") + $lines[$from..$to] + '}'
  Set-Content -Path "lib/presentation/screens/loans/$name.dart" -Value $value -Encoding UTF8
}
Make-Part 'loan_form_rate_fields' $start ($customer - 1)
Make-Part 'loan_form_customer_fields' $customer ($currency - 1)
Make-Part 'loan_form_currency_fields' $currency ($plan - 1)
Make-Part 'loan_form_plan_fields' $plan $end

$screenPath = 'lib/presentation/screens/loans/loan_form_screen.dart'
$screen = Get-Content $screenPath
$screen = $screen -replace "part 'loan_form_fields.dart';", "part 'loan_form_rate_fields.dart';`r`npart 'loan_form_customer_fields.dart';`r`npart 'loan_form_currency_fields.dart';`r`npart 'loan_form_plan_fields.dart';"
Set-Content -Path $screenPath -Value $screen -Encoding UTF8
Remove-Item -LiteralPath $path
