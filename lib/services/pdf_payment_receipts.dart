part of 'pdf_generator_service.dart';

mixin _PdfPaymentReceipts on PdfGeneratorServiceBase {
  Future<void> generatePaymentReceipt(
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
          margin: const pw.EdgeInsets.all(10), // Kept original margin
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

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: '${s.paymentReceipt}_${payment.receiptNumber}.pdf',
    );
  }

  /// Genera un recibo de desembolso y lo envÃ­a a la cola de impresiÃ³n.
}
