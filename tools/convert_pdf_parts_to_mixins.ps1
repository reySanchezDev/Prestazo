$files = @(
  @{Path='lib/services/pdf_loan_statement.dart'; Name='PdfLoanStatement'},
  @{Path='lib/services/pdf_payment_receipts.dart'; Name='PdfPaymentReceipts'},
  @{Path='lib/services/pdf_disbursement_receipts.dart'; Name='PdfDisbursementReceipts'},
  @{Path='lib/services/pdf_active_loans_report.dart'; Name='PdfActiveLoansReport'},
  @{Path='lib/services/pdf_earnings_report.dart'; Name='PdfEarningsReport'},
  @{Path='lib/services/pdf_loan_widgets.dart'; Name='PdfLoanWidgets'},
  @{Path='lib/services/pdf_disbursement_content.dart'; Name='PdfDisbursementContent'},
  @{Path='lib/services/pdf_plan_receipt_content.dart'; Name='PdfPlanReceiptContent'},
  @{Path='lib/services/pdf_report_helpers.dart'; Name='PdfReportHelpers'}
)
foreach ($file in $files) {
  $lines = Get-Content $file.Path
  $lines[2] = "mixin $($file.Name) on PdfGeneratorService {"
  Set-Content -Path $file.Path -Value $lines -Encoding UTF8
}
$main = Get-Content 'lib/services/pdf_generator_service.dart'
$main = $main -replace 'class PdfGeneratorService \{\}', 'class PdfGeneratorService with PdfLoanStatement, PdfPaymentReceipts, PdfDisbursementReceipts, PdfActiveLoansReport, PdfEarningsReport, PdfLoanWidgets, PdfDisbursementContent, PdfPlanReceiptContent, PdfReportHelpers {}'
Set-Content -Path 'lib/services/pdf_generator_service.dart' -Value $main -Encoding UTF8
