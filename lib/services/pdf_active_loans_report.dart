part of 'pdf_generator_service.dart';

mixin _PdfActiveLoansReport on PdfGeneratorServiceBase {
  Future<void> generateConsolidatedActiveLoansReport({
    required List<Map<String, dynamic>> loansData,
    required AppSettings settings,
    required Locale locale,
    required String currencySymbol,
    // Pre-calculated multi-currency aggregated totals (optional)
    double? aggregatedTotalOriginal,
    double? aggregatedTotalBalance,
    // New: totals by currency for dynamic display
    Map<String, double>? totalsByCurrencyOriginal,
    Map<String, double>? totalsByCurrencyBalance,
    String? baseCurrencyCode,
    double? totalInBaseCurrency,
  }) async {
    final s = lookupS(locale);
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = _dateFormat.format(now);
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Calculate totals by currency if not provided
    final currencyTotalsOriginal =
        totalsByCurrencyOriginal ?? <String, double>{};
    final currencyTotalsBalance = totalsByCurrencyBalance ?? <String, double>{};

    if (totalsByCurrencyOriginal == null) {
      for (final row in loansData) {
        final currency =
            row['currency_code'] as String? ?? settings.baseCurrency;
        final original = (row['principal_original'] as num).toDouble();
        final balance = (row['principal_balance'] as num).toDouble();
        currencyTotalsOriginal[currency] =
            (currencyTotalsOriginal[currency] ?? 0) + original;
        currencyTotalsBalance[currency] =
            (currencyTotalsBalance[currency] ?? 0) + balance;
      }
    }

    // Get unique currencies sorted
    final uniqueCurrencies = currencyTotalsBalance.keys.toList()..sort();
    final clientCount = loansData.map((r) => r['customer_id']).toSet().length;

    // Use aggregated values if provided
    final displayTotalBalance =
        aggregatedTotalBalance ??
        currencyTotalsBalance.values.fold<double>(0, (a, b) => a + b);
    final baseTotalBalance = totalInBaseCurrency ?? displayTotalBalance;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          // === HEADER SECTION ===
          pw.Text(
            s.consolidatedReport,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            (settings.companyName?.isNotEmpty ?? false)
                ? settings.companyName!
                : 'Prestazo',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 12),

          // === SUMMARY ROW WITH TOTALS ===
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left side: Currency totals
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Total de clientes registrados: $clientCount',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 4),
                    // Dynamic currency totals
                    ...uniqueCurrencies.map((currency) {
                      final symbol = _getCurrencySymbol(currency);
                      final total = currencyTotalsBalance[currency] ?? 0;
                      return pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 2),
                        child: pw.Text(
                          'Total en $currency: $symbol ${_formatNumber(total)}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      );
                    }),
                    pw.SizedBox(height: 4),
                    // Total in Base Currency (yellow background)
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.yellow100,
                      ),
                      child: pw.Text(
                        'Total en ${baseCurrencyCode ?? settings.baseCurrency}: ${_getCurrencySymbol(baseCurrencyCode ?? settings.baseCurrency)} ${_formatNumber(baseTotalBalance)}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    // Total in Display Currency (green background)
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.green100,
                      ),
                      child: pw.Text(
                        'Total en moneda de visualizaciÃ³n: $currencySymbol ${_formatNumber(displayTotalBalance)}',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Right side: Date and Time (aligned right)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Fecha del reporte    $dateStr',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  pw.Text(
                    'Hora    $timeStr',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // === DATA TABLE ===
          pw.TableHelper.fromTextArray(
            headers: [
              s.dateLabel.replaceAll(':', ''),
              'NÂ° PrÃ©stamo',
              'DNI',
              s.clientLabel.replaceAll(':', ''),
              'Moneda',
              'Capital Desembolsado',
              s.currentBalance,
            ],
            data: loansData.map((row) {
              final loanNumber =
                  row['loan_number']?.toString() ??
                  (row['loan_id'] as String).substring(0, 6);
              final date = DateTime.parse(row['disbursement_date'] as String);
              final currency =
                  row['currency_code'] as String? ?? settings.baseCurrency;
              final symbol = _getCurrencySymbol(currency);
              final original = (row['principal_original'] as num).toDouble();
              final balance = (row['principal_balance'] as num).toDouble();
              final dni = row['customer_dni']?.toString() ?? 'N/A';

              return [
                _dateFormat.format(date),
                loanNumber,
                dni,
                row['customer_name']?.toString() ?? 'N/A',
                currency,
                '$symbol ${_formatNumber(original)}',
                '$symbol ${_formatNumber(balance)}',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),
            headerDecoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide()),
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
            cellAlignments: {
              5: pw.Alignment.centerRight,
              6: pw.Alignment.centerRight,
            },
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          '${s.consolidatedReport.replaceAll(" ", "_")}_${dateStr.replaceAll('/', '-')}',
    );
  }

  /// Helper to get currency symbol from code (dynamic, no hardcoded values)
  String _getCurrencySymbol(String code) {
    // Use sealed_currencies package for dynamic symbol lookup
    final currency = FiatCurrency.maybeFromCode(code);
    return currency?.symbol ?? code; // Fallback to code if not found
  }

  /// Helper to format numbers with commas
  String _formatNumber(double value) {
    return NumberFormat('#,##0.00').format(value);
  }

  /// Helper to get currency format
  @override
  NumberFormat _getCurrencyFormat(String code) {
    final symbol = _getCurrencySymbol(code);
    return NumberFormat.currency(symbol: '$symbol ', decimalDigits: 2);
  }

  /// Genera un PDF del reporte de utilidades (ganancias por intereses) entre dos fechas.
}
