$path = 'lib/services/pdf_generator_service.dart'
$lines = Get-Content $path
$classLine = ($lines | Select-String -SimpleMatch 'class PdfGeneratorService').LineNumber - 1
$markers = @(
  @{Name='pdf_loan_statement'; Text='  Future<void> generateLoanStatement({'},
  @{Name='pdf_payment_receipts'; Text='  Future<void> generatePaymentReceipt('},
  @{Name='pdf_disbursement_receipts'; Text='  Future<void> generateDisbursementReceipt({'},
  @{Name='pdf_active_loans_report'; Text='  Future<void> generateConsolidatedActiveLoansReport({'},
  @{Name='pdf_earnings_report'; Text='  Future<void> generateEarningsReport({'},
  @{Name='pdf_loan_widgets'; Text='  List<pw.Widget> _buildLoanStatementWidgets({'},
  @{Name='pdf_disbursement_content'; Text='  pw.Widget _buildDisbursementReceiptContent('},
  @{Name='pdf_plan_receipt_content'; Text='  pw.Widget _buildDisbursementWithPlanReceiptContent('},
  @{Name='pdf_report_helpers'; Text='  String _translateFrequency('}
)
$starts = @()
foreach ($m in $markers) {
  $match = $lines | Select-String -SimpleMatch $m.Text | Select-Object -First 1
  if (-not $match) { throw "No se encontró: $($m.Text)" }
  $starts += @{Name=$m.Name; Index=$match.LineNumber - 1}
}
for ($i = 0; $i -lt $starts.Count; $i++) {
  $from = $starts[$i].Index
  $to = if ($i -lt $starts.Count - 1) { $starts[$i + 1].Index - 1 } else { $lines.Count - 2 }
  $part = @('part of ''pdf_generator_service.dart'';', '', "extension _$($starts[$i].Name) on PdfGeneratorService {") + $lines[$from..$to] + '}'
  Set-Content -Path "lib/services/$($starts[$i].Name).dart" -Value $part -Encoding UTF8
}
$header = $lines[0..($classLine - 1)]
$parts = $starts | ForEach-Object { "part '$($_.Name).dart';" }
Set-Content -Path $path -Value ($header + '' + $parts + '' + 'class PdfGeneratorService {}') -Encoding UTF8
