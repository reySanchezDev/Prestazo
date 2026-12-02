part of 'pdf_generator_service.dart';

mixin _PdfReportHelpers on PdfGeneratorServiceBase {
  @override
  String _translateFrequency(String frequency, S s, String? frequencyName) {
    // If a custom name is provided, use it (assumes it's already relevant/localized if possible)
    if (frequencyName != null && frequencyName.isNotEmpty) {
      return frequencyName;
    }

    // Fallback for standard frequencies if no name provided
    switch (frequency) {
      case 'DAILY':
        return s.freqDaily;
      case 'WEEKLY':
        return s.freqWeekly;
      case 'BIWEEKLY':
        return s.freqBiweekly;
      case 'MONTHLY':
        return s.freqMonthly;
      case 'ANNUALLY':
        return s.freqAnnually;
      default:
        return frequency;
    }
  }

  @override
  pw.Widget _buildReceiptContent(
    Payment payment,
    Loan loan,
    Customer customer,
    List<PaymentAllocation> allocations,
    AppSettings settings,
    S s,
    NumberFormat currencyFormat, {
    DateTime? nextInstallmentDate,
    String? paymentPeriod,
    String? installmentNumber,
    String? paymentStatus,
  }) {
    final interestPaid = allocations
        .where(
          (a) => a.allocationType == 'INTEREST' || a.allocationType == 'MORA',
        )
        .fold<double>(0, (sum, a) => sum + a.amount);

    final principalPaid = allocations
        .where((a) => a.allocationType == 'PRINCIPAL')
        .fold<double>(0, (sum, a) => sum + a.amount);

    return pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        if (settings.showCompanyName && settings.companyName != null)
          pw.Text(
            settings.companyName!,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
            textAlign: pw.TextAlign.center,
          ),
        if (settings.showCompanyRuc && settings.companyRuc != null)
          pw.Text(
            '${s.labelRuc} ${settings.companyRuc}',
            style: const pw.TextStyle(fontSize: 8),
          ),
        if (settings.showCompanyPhone && settings.companyPhone != null)
          pw.Text(
            '${s.labelTel} ${settings.companyPhone}',
            style: const pw.TextStyle(fontSize: 8),
          ),

        pw.SizedBox(height: 4),
        pw.Text(
          s.paymentReceipt.toUpperCase(),
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.Divider(),
        pw.Text(
          '${s.dateLabel} ${_dateTimeFormat.format(payment.paymentDate)}',
        ),
        if (nextInstallmentDate != null)
          pw.Text(
            '${s.nextInstallmentDateLabel}: ${_dateFormat.format(nextInstallmentDate)}',
          ),
        if (paymentPeriod != null)
          pw.Text(
            'Periodo de Pago: $paymentPeriod',
            softWrap: false,
            style: const pw.TextStyle(fontSize: 9),
          ),
        if (installmentNumber != null)
          pw.Text(s.installmentLabel(installmentNumber), softWrap: false),
        if (paymentStatus != null)
          pw.Text(
            paymentStatus,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          ),
        pw.Text('${s.receiptNumber}: ${payment.receiptNumber}'),
        pw.SizedBox(height: 10),
        pw.Text('${s.clientLabel} ${customer.displayName}'),
        pw.Text('${s.loanLabel} ${loan.loanNumber ?? s.notAvailable}'),
        pw.Text('${s.labelCurrency} ${loan.currencyCode}'),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('${s.paymentAmount}:'),
            pw.Text(
              currencyFormat.format(payment.amount),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
        pw.Divider(),
        pw.Text('${s.distribution}:'),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(s.interestMoraLabel),
            pw.Text(currencyFormat.format(interestPaid)),
          ],
        ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(s.capitalLabel),
            pw.Text(currencyFormat.format(principalPaid)),
          ],
        ),
        pw.Divider(),
        pw.Text(
          '${s.remainingBalance}: ${currencyFormat.format(loan.principalBalance)}',
        ),
        if (settings.showPaymentSignatures) ...[
          pw.SizedBox(height: 30),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                children: [
                  pw.Container(width: 80, height: 1, color: PdfColors.black),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    s.deliveredBy,
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.Column(
                children: [
                  pw.Container(width: 80, height: 1, color: PdfColors.black),
                  pw.SizedBox(height: 2),
                  pw.Text(s.receivedBy, style: const pw.TextStyle(fontSize: 8)),
                ],
              ),
            ],
          ),
        ],

        if (settings.showPaymentLegend &&
            (settings.paymentLegend?.isNotEmpty ?? false)) ...[
          pw.SizedBox(height: 20),
          pw.Text(
            settings.paymentLegend!,
            style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic),
            textAlign: pw.TextAlign.center,
          ),
        ],

        pw.SizedBox(height: 20),
        pw.Center(child: pw.Text(s.thankYouPayment)),
      ],
    );
  }

  @override
  pw.Widget _buildReportHeader({
    required String title,
    required AppSettings settings,
    required S s,
    String? subtitle,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (settings.showCompanyName && settings.companyName != null)
          pw.Text(
            settings.companyName!,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
        pw.SizedBox(height: 5),
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        if (subtitle != null) ...[pw.SizedBox(height: 2), pw.Text(subtitle)],
        pw.SizedBox(height: 5),
        pw.Text(
          '${s.generated} ${_dateTimeFormat.format(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
      ],
    );
  }
}
