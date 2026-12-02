// Composition root hosts lifecycle overrides assembled from feature parts.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/logic/loan_calculator.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/currency_context.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/models/payment_frequency.dart';
import 'package:prestamos_app/data/models/payment_plan.dart';
import 'package:prestamos_app/data/providers/business_policy_provider.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/features/frequencies/payment_frequency_selection_screen.dart';
import 'package:prestamos_app/services/backup_service.dart';
import 'package:prestamos_app/services/whatsapp_service.dart';
import 'package:sealed_currencies/sealed_currencies.dart';
import 'package:uuid/uuid.dart';

part 'loan_form_rate_fields.dart';
part 'loan_form_customer_fields.dart';
part 'loan_form_currency_fields.dart';
part 'loan_form_plan_fields.dart';
part 'loan_form_async_methods.dart';
part 'loan_form_submission.dart';
part 'loan_form_submission_errors.dart';
part 'loan_form_summary.dart';

/// Pantalla de formulario de prÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â©stamo para crear nuevos prÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â©stamos con Riverpod.
class LoanFormScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [LoanFormScreen].
  const LoanFormScreen({required this.customerId, super.key});

  /// The ID of the customer for whom the loan is being created.
  final String customerId;

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();
  final _principalController = TextEditingController();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _disbursementDate = DateTime.now();
  DateTime? _endDate; // Optional informational end date
  PaymentFrequency? _selectedFrequency;
  String _selectedCurrencyCode = 'NIO'; // Default currency
  double? _appliedExchangeRate; // Exchange Rate State
  bool _isLoadingRate = false;
  PaymentPlan? _selectedPlan; // Selected Plan
  final TextEditingController _exchangeRateController = TextEditingController();

  bool _isLoading = false;
  Customer? _customer;

  @override
  void initState() {
    super.initState();
    _initializeCurrency();
    _loadCustomer();
    _loadDefaultFrequency();
  }

  @override
  void dispose() {
    _principalController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    _exchangeRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayCurrency = FiatCurrency.maybeFromCode(_selectedCurrencyCode);
    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).newLoan)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildCustomerInfo(),
            const SizedBox(height: 16),
            _buildPlanSelector(),
            const SizedBox(height: 24),
            _buildCurrencySelector(),
            const SizedBox(height: 16),
            // Exchange rate field (always visible, right after currency)
            _buildExchangeRateField(),
            const SizedBox(height: 16),
            AppMoneyField(
              label: S.of(context).loanAmountLabel,
              controller: _principalController,
              currencySymbol:
                  displayCurrency?.symbol ??
                  CurrencyUtils.getCurrencySymbol(_selectedCurrencyCode),
              validator: (v) {
                if (v == null || v.isEmpty) return S.of(context).fieldRequired;
                final amount = double.tryParse(v.replaceAll(',', ''));
                if (amount == null || amount <= 0) {
                  return S.of(context).invalidAmount;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: S.of(context).monthlyRateLabel,
              controller: _rateController,
              prefixIcon: Icons.percent,
              enabled:
                  _selectedPlan == null ||
                  (_selectedPlan?.allowCurrencyChange ?? true),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return S.of(context).fieldRequired;
                final rate = double.tryParse(v);
                if (rate == null || rate <= 0 || rate > 100) {
                  return S.of(context).invalidRate;
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            _buildRateInfo(),
            const SizedBox(height: 24),
            _buildFrequencySelector(),
            const SizedBox(height: 16),
            _buildDatePicker(),
            const SizedBox(height: 16),
            _buildEndDatePicker(),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            AppTextField(
              label: S.of(context).notes,
              hint: S.of(context).loanObservations,
              controller: _notesController,
              prefixIcon: Icons.note,
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            _buildSummaryCard(),
            const SizedBox(height: 32),
            AppButton(
              label: S.of(context).createLoanAction,
              isFullWidth: true,
              isLoading: _isLoading,
              onPressed: _submitForm,
            ),
          ],
        ),
      ),
    );
  }
}
