part of 'pdf_generator_service.dart';

mixin _PdfDisbursementReceipts on PdfGeneratorServiceBase {
  Future<void> generateDisbursementReceipt({
    required Loan loan,
    required Customer customer,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    String? frequencyName,
    DateTime? nextInstallmentDate,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) => _buildDisbursementReceiptContent(
          loan,
          customer,
          settings,
          s,
          currencyFormat,
          frequencyName: frequencyName,
          nextInstallmentDate: nextInstallmentDate,
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          '${s.disbursementReceipt.replaceAll(" ", "_")}_${loan.loanNumber ?? loan.loanId}',
    );
  }

  /// Genera un recibo de desembolso con plan de pago y lo envÃ­a a la cola de impresiÃ³n.
  Future<void> generateDisbursementWithPlanReceipt({
    required Loan loan,
    required Customer customer,
    required List<BillingCycle> cycles,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    String? frequencyName,
    DateTime? nextInstallmentDate,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) => _buildDisbursementWithPlanReceiptContent(
          loan,
          customer,
          cycles,
          settings,
          s,
          currencyFormat,
          frequencyName: frequencyName,
          nextInstallmentDate: nextInstallmentDate,
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          '${s.disbursementReceiptWithPlan.replaceAll(" ", "_")}_${loan.loanNumber ?? loan.loanId}',
    );
  }

  /// Get disbursement receipt with plan as PDF bytes (for sharing via WhatsApp/email)
  Future<List<int>> getDisbursementWithPlanReceiptBytes({
    required Loan loan,
    required Customer customer,
    required List<BillingCycle> cycles,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    DateTime? nextInstallmentDate,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) => _buildDisbursementWithPlanReceiptContent(
          loan,
          customer,
          cycles,
          settings,
          s,
          currencyFormat,
          nextInstallmentDate: nextInstallmentDate,
        ),
      ),
    );

    return pdf.save();
  }

  /// Get disbursement receipt as PDF bytes (for sharing via WhatsApp/email)
  /// Uses the same format as generateDisbursementReceipt
  Future<List<int>> getDisbursementReceiptBytes({
    required Loan loan,
    required Customer customer,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    DateTime? nextInstallmentDate,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) => _buildDisbursementReceiptContent(
          loan,
          customer,
          settings,
          s,
          currencyFormat,
          nextInstallmentDate: nextInstallmentDate,
        ),
      ),
    );

    return pdf.save();
  }

  /// Obtiene los bytes de un recibo de pago en formato PDF.
  Future<Uint8List> getPaymentReceiptBytes(
    Payment payment,
    Loan loan,
    Customer customer,
    List<PaymentAllocation> allocations,
    AppSettings settings, {
    required Locale locale,
    DateTime? nextInstallmentDate,
    String? paymentPeriod,
    String? installmentNumber,
    String? paymentStatus,
  }) async {
    final s = lookupS(locale);
    final currencyFormat = _getCurrencyFormat(loan.currencyCode);

    final doc = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80,
          margin: const pw.EdgeInsets.all(10),
          build: (pw.Context context) => _buildReceiptContent(
            payment,
            loan,
            customer,
            allocations,
            settings,
            s,
            currencyFormat,
            nextInstallmentDate: nextInstallmentDate,
            paymentPeriod: paymentPeriod,
            installmentNumber: installmentNumber,
            paymentStatus: paymentStatus,
          ),
        ),
      );

    return doc.save();
  }

  /// Genera un PDF del reporte consolidado de todos los prÃ©stamos activos.
}
