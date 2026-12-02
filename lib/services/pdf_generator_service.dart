// Composition root exposes the PDF service assembled from internal document mixins.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/widgets.dart' show FileImage; // For loading image
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/data/models/app_settings.dart';
import 'package:prestamos_app/data/models/billing_cycle.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/models/payment.dart';
import 'package:prestamos_app/data/models/payment_allocation.dart';
import 'package:printing/printing.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

/// Servicio encargado de la generaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n de documentos PDF (recibos, estados de cuenta, reportes).

part 'pdf_loan_statement.dart';
part 'pdf_payment_receipts.dart';
part 'pdf_disbursement_receipts.dart';
part 'pdf_active_loans_report.dart';
part 'pdf_earnings_report.dart';
part 'pdf_loan_widgets.dart';
part 'pdf_disbursement_content.dart';
part 'pdf_plan_receipt_content.dart';
part 'pdf_report_helpers.dart';

/// Provides the internal contract used to assemble PDF document generators.
abstract class PdfGeneratorServiceBase {
  final _dateFormat = DateFormat('dd/MM/yyyy');
  final _dateTimeFormat = DateFormat('dd/MM/yyyy h:mm a');
  List<pw.Widget> _buildLoanStatementWidgets({
    required Loan loan,
    required Customer customer,
    required List<Payment> payments,
    required List<PaymentAllocation> allocations,
    required AppSettings settings,
    required S s,
    required NumberFormat currencyFormat,
    pw.ImageProvider? profileImage,
  });
  pw.Widget _buildReportHeader({
    required String title,
    required AppSettings settings,
    required S s,
    String? subtitle,
  });
  NumberFormat _getCurrencyFormat(String code);
  String _translateFrequency(String frequency, S s, String? frequencyName);
  pw.Widget _buildDisbursementReceiptContent(
    Loan loan,
    Customer customer,
    AppSettings settings,
    S s,
    NumberFormat currencyFormat, {
    String? frequencyName,
    DateTime? nextInstallmentDate,
  });
  pw.Widget _buildDisbursementWithPlanReceiptContent(
    Loan loan,
    Customer customer,
    List<BillingCycle> cycles,
    AppSettings settings,
    S s,
    NumberFormat currencyFormat, {
    String? frequencyName,
    DateTime? nextInstallmentDate,
  });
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
  });
}

/// Generates receipts, statements, and reports in PDF format.
class PdfGeneratorService extends PdfGeneratorServiceBase
    with
        _PdfLoanStatement,
        _PdfPaymentReceipts,
        _PdfDisbursementReceipts,
        _PdfActiveLoansReport,
        _PdfEarningsReport,
        _PdfLoanWidgets,
        _PdfDisbursementContent,
        _PdfPlanReceiptContent,
        _PdfReportHelpers {}
