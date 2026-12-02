$path = 'lib/presentation/screens/loans/loan_form_screen.dart'
$lines = Get-Content $path
$build = ($lines | Select-String -SimpleMatch '  @override' | Select-Object -Last 2 | Select-Object -First 1).LineNumber - 1
if ($build -lt 0) { throw 'No se encontró build.' }
$summary = ($lines | Select-String -SimpleMatch 'class _SummaryRow extends StatelessWidget').LineNumber - 1
$stateClose = $summary - 2
$view = @('part of ''loan_form_screen.dart'';', '', 'extension _LoanFormView on _LoanFormScreenState {') + $lines[$build..($stateClose - 1)] + '}'
$summaryPart = @('part of ''loan_form_screen.dart'';', '') + $lines[$summary..($lines.Count - 1)]
$main = @()
for ($i = 0; $i -lt $lines.Count; $i++) {
  if (($i -ge $build -and $i -lt $stateClose) -or $i -ge $summary) { continue }
  $main += $lines[$i]
}
$main = $main -replace "part 'loan_form_submission.dart';", "part 'loan_form_submission.dart';`r`npart 'loan_form_view.dart';`r`npart 'loan_form_summary.dart';"
Set-Content -Path $path -Value $main -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/loans/loan_form_view.dart' -Value $view -Encoding UTF8
Set-Content -Path 'lib/presentation/screens/loans/loan_form_summary.dart' -Value $summaryPart -Encoding UTF8
