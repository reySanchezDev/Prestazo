$files = Get-ChildItem 'lib/services/pdf_*.dart'
foreach ($file in $files) {
  $lines = Get-Content $file.FullName
  $lines = $lines -replace ' on PdfGeneratorService \{', ' on PdfGeneratorServiceBase {'
  Set-Content -Path $file.FullName -Value $lines -Encoding UTF8
}
$mainPath = 'lib/services/pdf_generator_service.dart'
$main = Get-Content $mainPath
$classLine = ($main | Select-String -SimpleMatch 'class PdfGeneratorService').LineNumber - 1
$header = $main[0..($classLine - 1)]
$base = @'
abstract class PdfGeneratorServiceBase {
  final _dateFormat = DateFormat('dd/MM/yyyy');
  final _dateTimeFormat = DateFormat('dd/MM/yyyy h:mm a');
  String _getCurrencySymbol(String code);
  String _formatNumber(double value);
  NumberFormat _getCurrencyFormat(String code);
  String _translateFrequency(String frequency, S s, String? frequencyName);
  pw.Widget _buildDisbursementReceiptContent(Loan loan, Customer customer, AppSettings settings, S s, NumberFormat currencyFormat, {String? frequencyName, DateTime? nextInstallmentDate});
  pw.Widget _buildDisbursementWithPlanReceiptContent(Loan loan, Customer customer, List<BillingCycle> cycles, AppSettings settings, S s, NumberFormat currencyFormat, {String? frequencyName, DateTime? nextInstallmentDate});
  pw.Widget _buildReceiptContent(Payment payment, Loan loan, Customer customer, List<PaymentAllocation> allocations, AppSettings settings, S s, NumberFormat currencyFormat, {DateTime? nextInstallmentDate, String? paymentPeriod, String? installmentNumber, String? paymentStatus});
}

class PdfGeneratorService extends PdfGeneratorServiceBase
    with
        PdfLoanStatement,
        PdfPaymentReceipts,
        PdfDisbursementReceipts,
        PdfActiveLoansReport,
        PdfEarningsReport,
        PdfLoanWidgets,
        PdfDisbursementContent,
        PdfPlanReceiptContent,
        PdfReportHelpers {}
'@
Set-Content -Path $mainPath -Value ($header + $base) -Encoding UTF8
