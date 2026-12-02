import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:sealed_currencies/sealed_currencies.dart';
import 'package:share_plus/share_plus.dart';

part 'fx_differential_report_detail.dart';
part 'fx_differential_report_summary.dart';
part 'fx_differential_report_view.dart';

/// Pantalla para mostrar reportes de diferencial FX (ganancia por tasa de cambio).
class FxDifferentialReportScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [FxDifferentialReportScreen].
  const FxDifferentialReportScreen({super.key});
  @override
  ConsumerState<FxDifferentialReportScreen> createState() =>
      _FxDifferentialReportScreenState();
}

class _FxDifferentialReportScreenState
    extends ConsumerState<FxDifferentialReportScreen> {
  String? _localeName;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isLoading = false;
  bool _isGeneratingPdf = false;
  // Report data
  List<Map<String, dynamic>> _fxPayments = [];
  double _totalEquivalent = 0;
  double _totalApplied = 0;
  double _totalDifferential = 0;
  int _totalPayments = 0;
  @override
  void initState() {
    super.initState();
    _startDate = DateTime(DateTime.now().year, DateTime.now().month);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final paymentRepo = ref.read(paymentRepositoryProvider);
      final db = await paymentRepo.database;
      // Query payments with FX conversion (where payment_currency != loan_currency)
      final exclusiveEndDate = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
      ).add(const Duration(days: 1));
      final results = await db.rawQuery(
        '''
        SELECT 
          p.payment_id,
          p.created_at,
          p.payment_currency,
          p.loan_currency,
          p.amount_payment_minor,
          p.amount_loan_minor,
          p.rate_value_used,
          p.unapplied_minor,
          p.fx_profit_base_minor,
          p.loan_id,
          p.receipt_number,
          c.full_name as customer_name,
          l.loan_number
        FROM payments p
        INNER JOIN customers c ON p.customer_id = c.customer_id
        INNER JOIN loans l ON p.loan_id = l.loan_id
        WHERE p.payment_currency != p.loan_currency
          AND p.status = 'VALID'
          AND p.created_at >= ?
          AND p.created_at < ?
        ORDER BY p.created_at DESC
      ''',
        [_startDate.toIso8601String(), exclusiveEndDate.toIso8601String()],
      );
      // Calculate totals
      double totalEquiv = 0;
      double totalApplied = 0;
      double totalDiff = 0;
      for (final row in results) {
        final amountLoanMinor = (row['amount_loan_minor'] as int?) ?? 0;
        final unappliedMinor = (row['unapplied_minor'] as int?) ?? 0;
        totalEquiv += amountLoanMinor / 100.0;
        totalApplied += (amountLoanMinor - unappliedMinor) / 100.0;
        totalDiff += unappliedMinor / 100.0;
      }
      if (mounted) {
        setState(() {
          _fxPayments = results;
          _totalPayments = results.length;
          _totalEquivalent = totalEquiv;
          _totalApplied = totalApplied;
          _totalDifferential = totalDiff;
        });
      }
    } on Exception catch (_) {
      // Ignore error loading FX data
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatMoney(double amount) {
    final format = NumberFormat('#,##0.00', _localeName);
    return format.format(amount);
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy').format(date);
    } on Exception catch (_) {
      return isoDate;
    }
  }

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
      await _loadData();
    }
  }

  Future<void> _generateAndSharePdf() async {
    setState(() => _isGeneratingPdf = true);
    // Capture localized strings before async operations
    final l10n = S.of(context);
    final pdfTitle = l10n.fxDifferentialReportTitle;
    final periodLabel = l10n.periodFromTo(
      DateFormat('dd/MM/yyyy').format(_startDate),
      DateFormat('dd/MM/yyyy').format(_endDate),
    );
    final indicatorLabel = l10n.indicator;
    final valueLabel = l10n.value;
    final totalFxPaymentsLabel = l10n.totalFxPayments;
    final totalEquivalentLabel = l10n.totalEquivalentConverted;
    final totalAppliedLabel = l10n.totalAppliedToDebt;
    final differentialProfitLabel = l10n.differentialProfit;
    final operationsDetailLabel = l10n.operationsDetail;
    final dateLabel = l10n.date;
    final clientLabel = l10n.client;
    final loanLabel = l10n.loanLabel;
    final receiptNoLabel = l10n.receiptNo;
    final paymentCurrencyLabel = l10n.paymentCurrency;
    final paymentAmountLabel = l10n.paymentAmountLabel;
    final appliedRateLabel = l10n.appliedRate;
    final equivalentCalculatedLabel = l10n.equivalentCalculated;
    final amountAppliedLabel = l10n.amountAppliedToDebt;
    final fxDifferentialLabel = l10n.fxDifferential;
    final shareText = l10n.shareReportText;
    final baseCurrencyLabel = l10n.baseCurrency;
    try {
      final pdf = pw.Document()
        ..addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: const pw.EdgeInsets.all(32),
            build: (context) => [
              pw.Header(
                level: 0,
                child: pw.Text(
                  pdfTitle,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(periodLabel, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 16),
              pw.TableHelper.fromTextArray(
                headers: [indicatorLabel, valueLabel],
                data: [
                  [totalFxPaymentsLabel, '$_totalPayments'],
                  [
                    totalEquivalentLabel,
                    '${_formatMoney(_totalEquivalent)} ($baseCurrencyLabel)',
                  ],
                  [
                    totalAppliedLabel,
                    '${_formatMoney(_totalApplied)} ($baseCurrencyLabel)',
                  ],
                  [
                    differentialProfitLabel,
                    '${_formatMoney(_totalDifferential)} ($baseCurrencyLabel)',
                  ],
                ],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
              ),
              pw.SizedBox(height: 24),
              pw.Header(
                child: pw.Text(
                  operationsDetailLabel,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: [
                  dateLabel,
                  clientLabel,
                  loanLabel,
                  receiptNoLabel,
                  paymentCurrencyLabel,
                  paymentAmountLabel,
                  appliedRateLabel,
                  equivalentCalculatedLabel,
                  amountAppliedLabel,
                  fxDifferentialLabel,
                ],
                data: _fxPayments.map((p) {
                  final amountPayment =
                      ((p['amount_payment_minor'] as int?) ?? 0) / 100.0;
                  final amountLoan =
                      ((p['amount_loan_minor'] as int?) ?? 0) / 100.0;
                  final unapplied =
                      ((p['unapplied_minor'] as int?) ?? 0) / 100.0;
                  final applied = amountLoan - unapplied;
                  final rate = (p['rate_value_used'] as num?)?.toDouble() ?? 0;
                  final currency = p['payment_currency']?.toString() ?? '';
                  final customerName = p['customer_name']?.toString() ?? '';
                  final loanNumber = p['loan_number']?.toString() ?? '';
                  final receiptNumber = p['receipt_number']?.toString() ?? '';
                  return [
                    _formatDate((p['created_at'] as String?) ?? ''),
                    if (customerName.length > 15)
                      '${customerName.substring(0, 15)}...'
                    else
                      customerName,
                    loanNumber,
                    receiptNumber,
                    currency,
                    _formatMoney(amountPayment),
                    rate.toStringAsFixed(2),
                    _formatMoney(amountLoan),
                    _formatMoney(applied),
                    '+${_formatMoney(unapplied)}',
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 7,
                ),
                cellStyle: const pw.TextStyle(fontSize: 7),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          ),
        );
      final output = await getTemporaryDirectory();
      final file = File(
        '${output.path}/fx_differential_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(await pdf.save());
      await Share.shareXFiles([XFile(file.path)], text: shareText);
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(S.of(context).pdfGenerationError('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) => _buildFxReportView(context);
}
