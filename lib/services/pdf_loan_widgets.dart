part of 'pdf_generator_service.dart';

mixin _PdfLoanWidgets on PdfGeneratorServiceBase {
  @override
  List<pw.Widget> _buildLoanStatementWidgets({
    required Loan loan,
    required Customer customer,
    required List<Payment> payments,
    required List<PaymentAllocation> allocations,
    required AppSettings settings,
    required S s,
    required NumberFormat currencyFormat,
    pw.ImageProvider? profileImage,
  }) {
    return [
      _buildHeader(
        title: s.loanStatement,
        settings: settings,
        logo: profileImage,
        s: s,
      ),
      pw.SizedBox(height: 20),
      _buildCustomerInfo(customer, s),
      pw.Divider(),
      _buildLoanInfo(loan, s, currencyFormat),
      pw.SizedBox(height: 20),
      _buildPaymentsTable(payments, allocations, s, currencyFormat),
      pw.SizedBox(height: 20),
      _buildSummary(loan, payments, s, currencyFormat),
    ];
  }

  pw.Widget _buildHeader({
    required String title,
    required AppSettings settings,
    required S s,
    pw.ImageProvider? logo,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (settings.showCompanyName && settings.companyName != null)
                pw.Text(
                  settings.companyName!,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                )
              else
                pw.Text(
                  'PrestamosApp', // Fallback
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              if (settings.showCompanyRuc && settings.companyRuc != null)
                pw.Text(
                  '${s.labelRuc} ${settings.companyRuc}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              if (settings.showCompanyAddress &&
                  settings.companyAddress != null)
                pw.Text(
                  '${s.labelDir} ${settings.companyAddress}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              pw.Row(
                children: [
                  if (settings.showCompanyPhone &&
                      settings.companyPhone != null)
                    pw.Text(
                      '${s.labelTel} ${settings.companyPhone}  ',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (settings.showCompanyCell && settings.companyCell != null)
                    pw.Text(
                      '${s.labelCel} ${settings.companyCell}  ',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (settings.showCompanyWhatsapp &&
                      settings.companyWhatsapp != null)
                    pw.Text(
                      '${s.labelWa} ${settings.companyWhatsapp}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            if (logo != null)
              pw.Container(height: 50, width: 50, child: pw.Image(logo)),
            pw.Text(
              title,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Fecha: ${_dateFormat.format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildCustomerInfo(Customer customer, S s) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          s.clientLabel,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(customer.displayName),
        // FIX: Display DNI if available instead of customerId (uuid)
        if (customer.dni != null) pw.Text('${s.dniLabel} ${customer.dni}'),

        if (customer.phone != null)
          pw.Text('${s.customerPhone}: ${customer.phone!}'),
        if (customer.address != null)
          pw.Text('${s.customerAddress}: ${customer.address!}'),
      ],
    );
  }

  pw.Widget _buildLoanInfo(Loan loan, S s, NumberFormat currencyFormat) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('${s.loanLabel} ${loan.loanNumber ?? s.notAvailable}'),
            pw.Text(
              '${s.disbursementDate}: ${_dateFormat.format(loan.disbursementDate)}',
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              '${s.amountGranted} ${currencyFormat.format(loan.principalOriginal)}',
            ),
            pw.Text(
              '${s.currentBalance}: ${currencyFormat.format(loan.principalBalance)}',
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildPaymentsTable(
    List<Payment> payments,
    List<PaymentAllocation> allocations,
    S s,
    NumberFormat currencyFormat,
  ) {
    if (payments.isEmpty) {
      return pw.Text(s.noPayments);
    }

    final headers = [
      s.dateLabel.replaceAll(':', ''),
      s.receiptNumber,
      s.paymentAmount,
      s.interest,
      s.capital,
    ];

    // Sort payments by date
    final sortedPayments = List<Payment>.from(payments)
      ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: sortedPayments.map((p) {
        final paymentAllocations = allocations
            .where((a) => a.paymentId == p.paymentId)
            .toList();

        final interest = paymentAllocations
            .where(
              (a) =>
                  a.allocationType == 'INTEREST' || a.allocationType == 'MORA',
            )
            .fold<double>(0, (sum, a) => sum + a.amount);

        final capital = paymentAllocations
            .where((a) => a.allocationType == 'PRINCIPAL')
            .fold<double>(0, (sum, a) => sum + a.amount);

        return [
          _dateFormat.format(p.paymentDate),
          p.receiptNumber.toString(),
          currencyFormat.format(p.amount),
          currencyFormat.format(interest),
          currencyFormat.format(capital),
        ];
      }).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellAlignment: pw.Alignment.centerRight,
      cellAlignments: {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerLeft},
    );
  }

  pw.Widget _buildSummary(
    Loan loan,
    List<Payment> payments,
    S s,
    NumberFormat currencyFormat,
  ) {
    final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text(
          '${s.totalPaidLabel} ${currencyFormat.format(totalPaid)}',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }
}
