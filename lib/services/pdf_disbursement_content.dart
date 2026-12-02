part of 'pdf_generator_service.dart';

mixin _PdfDisbursementContent on PdfGeneratorServiceBase {
  @override
  pw.Widget _buildDisbursementReceiptContent(
    Loan loan,
    Customer customer,
    AppSettings settings,
    S s,
    NumberFormat currencyFormat, {
    String? frequencyName,
    DateTime? nextInstallmentDate,
  }) {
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
        if (settings.showCompanyAddress && settings.companyAddress != null)
          pw.Text(
            '${s.labelDir} ${settings.companyAddress}',
            style: const pw.TextStyle(fontSize: 8),
            textAlign: pw.TextAlign.center,
          ),

        pw.SizedBox(height: 8),
        pw.Text(
          s.disbursementReceipt.toUpperCase(),
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.Divider(),
        pw.Text('${s.dateLabel} ${_dateFormat.format(loan.disbursementDate)}'),
        if (nextInstallmentDate != null)
          pw.Text(
            '${s.nextInstallmentDateLabel}: ${_dateFormat.format(nextInstallmentDate)}',
          ),
        pw.Text('${s.loanLabel} ${loan.loanNumber ?? s.notAvailable}'),
        pw.Text('${s.labelCurrency} ${loan.currencyCode}'),
        pw.SizedBox(height: 10),

        // Client Info
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('${s.clientLabel} '),
            pw.Expanded(
              child: pw.Text(
                customer.displayName,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
        if (customer.dni != null)
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('${s.dniLabel} '),
              pw.Expanded(
                child: pw.Text(
                  customer.dni!,
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),

        pw.SizedBox(height: 10),
        pw.Divider(),

        // Loan Details
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(s.amountGranted),
            pw.Text(
              currencyFormat.format(loan.principalOriginal),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(s.interestRateLabel),
            pw.Text(
              '${loan.monthlyInterestRate}% ${s.freqMonthly}',
            ), // Assuming monthly for now
          ],
        ),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(s.frequencyLabel),
            pw.Text(
              _translateFrequency(loan.billingFrequency, s, frequencyName),
            ),
          ],
        ),
        if (loan.endDate != null)
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(s.maturityDateLabel),
              pw.Text(_dateFormat.format(loan.endDate!)),
            ],
          ),

        if (settings.showDisbursementSignatures) ...[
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

        if (settings.showDisbursementLegend &&
            (settings.disbursementLegend?.isNotEmpty ?? false)) ...[
          pw.SizedBox(height: 20),
          pw.Text(
            settings.disbursementLegend!,
            style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic),
            textAlign: pw.TextAlign.center,
          ),
        ],

        pw.SizedBox(height: 20),
        pw.Center(child: pw.Text(s.thankYouPreference)),
      ],
    );
  }
}
