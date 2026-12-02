part of 'pdf_generator_service.dart';

mixin _PdfEarningsReport on PdfGeneratorServiceBase {
  Future<void> generateEarningsReport({
    required DateTime startDate,
    required DateTime endDate,
    required List<Map<String, dynamic>> paymentsData,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    // Pre-calculated multi-currency aggregated totals (optional)
    double? aggregatedTotalEarnings,
    double? aggregatedTotalPrincipal,
    double? aggregatedTotalCollected,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(
      symbol: '$currencySymbol ',
      decimalDigits: 2,
    );

    // Use pre-calculated totals if provided, otherwise calculate locally
    double totalInterest = 0;
    double totalMora = 0;
    double totalPrincipal = 0;

    for (final row in paymentsData) {
      totalInterest += (row['interest_paid'] as num?)?.toDouble() ?? 0;
      totalMora += (row['mora_paid'] as num?)?.toDouble() ?? 0;
      totalPrincipal += (row['principal_paid'] as num?)?.toDouble() ?? 0;
    }

    // Use aggregated values if provided (multi-currency normalized)
    final totalEarnings =
        aggregatedTotalEarnings ?? (totalInterest + totalMora);
    final totalCollected =
        aggregatedTotalCollected ?? (totalEarnings + totalPrincipal);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildReportHeader(
            title: s.earningsReport,
            settings: settings,
            subtitle:
                '${s.dateLabel} ${_dateFormat.format(startDate)} ${s.to} ${_dateFormat.format(endDate)}',
            s: s,
          ),
          pw.SizedBox(height: 30),

          // Summary Box
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(border: pw.Border.all()),
            child: pw.Column(
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      '${s.totalEarnings} (${s.interest} + ${s.mora}):',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    pw.Text(
                      currencyFormat.format(totalEarnings),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 14,
                        color: PdfColors.green900,
                      ),
                    ),
                  ],
                ),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${s.capitalRecovered}:'),
                    pw.Text(currencyFormat.format(totalPrincipal)),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      '${s.collectedToday.replaceAll("Hoy", "")}:',
                    ), // "Total Cobrado" roughly
                    pw.Text(
                      currencyFormat.format(totalCollected),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),
          pw.Text(
            '${s.paymentBreakdown}:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.TableHelper.fromTextArray(
            headers: [s.reportConcept, s.reportAmount],
            data: [
              [s.reportInterestCollected, currencyFormat.format(totalInterest)],
              [s.reportLateFeeCollected, currencyFormat.format(totalMora)],
              [s.reportOtherFees, currencyFormat.format(0.0)],
              [
                s.totalEarnings.toUpperCase(),
                currencyFormat.format(totalEarnings),
              ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerRight,
            cellAlignments: {0: pw.Alignment.centerLeft},
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          '${s.earningsReport.replaceAll(" ", "_")}_${_dateFormat.format(startDate).replaceAll('/', '-')}_${_dateFormat.format(endDate).replaceAll('/', '-')}',
    );
  }

  // --- Helper Build Methods ---
}
