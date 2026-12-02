part of 'pdf_generator_service.dart';

mixin _PdfLoanStatement on PdfGeneratorServiceBase {
  Future<void> generateLoanStatement({
    required Loan loan,
    required Customer customer,
    required List<Payment> payments,
    required List<PaymentAllocation> allocations,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    // Load image if path provided and enabled
    pw.ImageProvider? profileImage;
    if (settings.showCompanyLogo &&
        settings.companyLogoPath != null &&
        settings.companyLogoPath!.isNotEmpty) {
      try {
        final image = await flutterImageProvider(
          FileImage(File(settings.companyLogoPath!)),
        );
        profileImage = image;
      } on Exception catch (_) {
        // Ignore image error
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => _buildLoanStatementWidgets(
          loan: loan,
          customer: customer,
          payments: payments,
          allocations: allocations,
          settings: settings,
          s: s,
          profileImage: profileImage,
          currencyFormat: currencyFormat,
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          '${s.loanStatement.replaceAll(" ", "_")}_${customer.displayName}_${loan.loanNumber ?? loan.loanId.substring(0, 6)}',
    );
  }

  /// Get loan statement as PDF bytes (for sharing via WhatsApp/email)
  Future<List<int>> getLoanStatementBytes({
    required Loan loan,
    required Customer customer,
    required List<Payment> payments,
    required List<PaymentAllocation> allocations,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    // Load image if path provided and enabled
    pw.ImageProvider? profileImage;
    if (settings.showCompanyLogo &&
        settings.companyLogoPath != null &&
        settings.companyLogoPath!.isNotEmpty) {
      try {
        final image = await flutterImageProvider(
          FileImage(File(settings.companyLogoPath!)),
        );
        profileImage = image;
      } on Exception catch (_) {
        // Ignore image error
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => _buildLoanStatementWidgets(
          loan: loan,
          customer: customer,
          payments: payments,
          allocations: allocations,
          settings: settings,
          s: s,
          profileImage: profileImage,
          currencyFormat: currencyFormat,
        ),
      ),
    );

    return pdf.save();
  }

  /// Genera un recibo de pago y lo envÃ­a a la cola de impresiÃ³n.
}
