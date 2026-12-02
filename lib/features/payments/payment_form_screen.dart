// Composition root hosts lifecycle overrides assembled from feature parts.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/billing_cycle.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/models/payment.dart';
import 'package:prestamos_app/data/models/payment_allocation.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/features/settings/currency_selection_screen.dart';
import 'package:prestamos_app/presentation/widgets/modals/currency_calculator_modal.dart';
import 'package:prestamos_app/services/idempotency_service.dart';
import 'package:prestamos_app/services/services.dart';
import 'package:sealed_currencies/sealed_currencies.dart';
import 'package:uuid/uuid.dart';

part 'payment_form_lifecycle.dart';
part 'payment_form_customer.dart';
part 'payment_form_loan.dart';
part 'payment_form_type.dart';
part 'payment_form_allocation.dart';
part 'payment_form_submission.dart';
part 'payment_form_recovery.dart';
part 'payment_form_standard.dart';
part 'payment_form_standard_execution.dart';
part 'payment_form_success.dart';
part 'payment_form_tail.dart';

/// Pantalla de formulario para registrar pagos.
class PaymentFormScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [PaymentFormScreen].
  const PaymentFormScreen({super.key, this.customerId, this.loanId});

  /// Identificador opcional del cliente.
  final String? customerId;

  /// Identificador opcional del prÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©stamo.
  final String? loanId;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  String _declaredType = 'MIXED';

  Customer? _selectedCustomer;
  Loan? _selectedLoan;
  List<BillingCycle> _pendingCycles = [];

  bool _isLoading = false;
  bool _isLoadingLoans = false;
  bool _dailyAccrualEnabled = false;
  bool _enableCapitalRestriction = true;
  int _capitalRestrictionDays = 10;

  // Cross-Currency State
  String? _paymentCurrency; // The actual currency received (e.g., NIO)
  final _exchangeRateController = TextEditingController();
  double? _officialSellRate; // For profit calculation
  Timer? _debounceRate;

  // Allocation preview
  double _toOverdueInterest = 0;
  double _toCurrentInterest = 0;
  double _toPrincipal = 0;

  // Calculated debt for cancellation
  double _calculatedTotalDebt = 0;

  double _calculatedPartialInterest = 0;

  /// Detects if the selected loan uses Level Installment (cuota nivelada)
  /// meaning it has a plan with distributeCapitalAndInterest = true
  bool get _isLevelInstallmentLoan =>
      _selectedLoan?.planId != null &&
      (_selectedLoan?.distributeCapitalAndInterest ?? false);

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_calculateAllocation);
    _exchangeRateController.addListener(_calculateAllocation);
    _loadSettings();
    _initializeFromParams();
    _loadOfficialRate();
  }

  @override
  void dispose() {
    _amountController
      ..removeListener(_calculateAllocation)
      ..dispose();
    _exchangeRateController.dispose();
    _debounceRate?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersState = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).registerPayment)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Customer selection
            if (_selectedCustomer == null)
              _buildCustomerSelector(customersState.activeCustomers)
            else
              _buildSelectedCustomerCard(),

            const SizedBox(height: 16),

            // Loan selection
            if (_selectedCustomer != null && _selectedLoan == null)
              _buildLoanSelector(),

            if (_selectedLoan != null) _buildSelectedLoanCard(),

            if (_selectedLoan != null) ...[
              const SizedBox(height: 24),

              // Amount field
              // Amount
              // Payment Currency (Row 1)
              _buildPaymentCurrencySelector(),
              const SizedBox(height: 16),

              // Exchange Rate (Row 2 - Moved Up)
              if (_selectedLoan != null) _buildExchangeRateSection(),
              if (_selectedLoan != null) const SizedBox(height: 16),

              // Amount (Row 3 - Moved Down)
              AppTextField(
                label: S.of(context).paymentAmountLabel,
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                prefixText:
                    _paymentCurrency != null &&
                        _paymentCurrency != (_selectedLoan?.currencyCode ?? '')
                    ? '${FiatCurrency.maybeFromCode(_paymentCurrency)?.symbol ?? _paymentCurrency} '
                    : '$_currencySymbol ',
                suffix: IconButton(
                  icon: const Icon(Icons.calculate_outlined),
                  tooltip: S.of(context).currencyCalculator,
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => CurrencyCalculatorModal(
                        initialSourceCurrency:
                            _paymentCurrency ??
                            _selectedLoan?.currencyCode ??
                            'USD',
                        initialTargetCurrency:
                            _selectedLoan?.currencyCode ?? 'USD',
                        initialAmount: double.tryParse(
                          _amountController.text.replaceAll(',', ''),
                        ),
                        onTakeAmount: (result, currency, rate) {
                          setState(() {
                            _amountController.text = _formatMoney(result);
                            _paymentCurrency = currency;
                            _exchangeRateController.text = rate.toStringAsFixed(
                              4,
                            );
                            _officialSellRate = rate;
                          });
                        },
                      ),
                    );
                  },
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return S.of(context).fieldRequired;
                  }
                  final amount = double.tryParse(v.replaceAll(',', ''));
                  if (amount == null || amount <= 0) {
                    return S.of(context).invalidAmountMsg;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              const SizedBox(height: 16),

              // Payment type
              _buildPaymentTypeSelector(),

              const SizedBox(height: 16),

              // Date picker
              _buildDatePicker(),

              const SizedBox(height: 16),

              // Allocation preview
              _buildAllocationPreview(),

              const SizedBox(height: 16),

              // Notes
              AppTextField(
                label: S.of(context).notes,
                controller: _notesController,
                maxLines: 2,
              ),

              const SizedBox(height: 32),

              // Submit button
              AppButton(
                label: S.of(context).registerPayment,
                isFullWidth: true,
                isLoading: _isLoading,
                onPressed: _submitPayment,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
