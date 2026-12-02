$path = 'lib/presentation/screens/loans/loan_form_screen.dart'
$lines = Get-Content $path

function Find-Line([string]$text) {
  $match = $lines | Select-String -SimpleMatch $text | Select-Object -First 1
  if (-not $match) { throw "No se encontró: $text" }
  return $match.LineNumber - 1
}

$uiStart = Find-Line '  Widget _buildExchangeRateField()'
$submitStart = Find-Line '  Future<void> _submitForm()'
$summaryStart = Find-Line 'class _SummaryRow extends StatelessWidget'

$ui = @('part of ''loan_form_screen.dart'';', '', 'extension _LoanFormFields on _LoanFormScreenState {') + $lines[$uiStart..($submitStart - 1)] + '}'
$submit = @('part of ''loan_form_screen.dart'';', '', 'extension _LoanFormSubmission on _LoanFormScreenState {') + $lines[$submitStart..($summaryStart - 1)] + '}'

$main = @()
for ($i = 0; $i -lt $lines.Count; $i++) {
  if (($i -ge $uiStart -and $i -lt $submitStart) -or ($i -ge $submitStart -and $i -lt $summaryStart)) { continue }
  $main += $lines[$i]
}
$importsEnd = ($main | Select-String -Pattern '^import ' | Select-Object -Last 1).LineNumber
$main = $main[0..($importsEnd - 1)] + @('', "part 'loan_form_fields.dart';", "part 'loan_form_submission.dart';") + $main[$importsEnd..($main.Count - 1)]

Set-Content -Path $path -Value $main -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/loans/loan_form_fields.dart' -Value $ui -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/loans/loan_form_submission.dart' -Value $submit -Encoding UTF8
