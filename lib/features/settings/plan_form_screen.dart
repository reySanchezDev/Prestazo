import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/logic/loan_calculator.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/currency_context.dart';
import 'package:prestamos_app/data/models/payment_frequency.dart';
import 'package:prestamos_app/data/models/payment_plan.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

part 'plan_form_view.dart';
part 'plan_form_financial_view.dart';

/// Pantalla de formulario para crear o editar un plan de pago.
class PlanFormScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [PlanFormScreen].
  const PlanFormScreen({super.key, this.planId});

  /// ID opcional del plan de pago a editar.
  final String? planId;

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _termValueController = TextEditingController();
  final _rateController = TextEditingController(); // min 0, max 100
  final _minAmountController = TextEditingController();
  final _maxAmountController = TextEditingController();

  // State
  bool _isLoading = false;
  PaymentPlan? _existingPlan;

  // Selections
  String _termUnit =
      'Months'; // Default logical unit, but no value in text field
  PaymentFrequency? _selectedFrequency;
  String _selectedCurrencyCode = 'NIO'; // Will load default from settings

  // Categories Logic
  bool _limitByCategories = false;
  String? _selectedCategoryId; // Single category logic

  // Toggles
  bool _allowCurrencyChange = false;
  bool _distributeCapitalAndInterest = false;
  bool _periodStartsOnDisbursement = true;

  // Calculated
  int _calculatedInstallments = 0;

  final _termUnits = ['Days', 'Weeks', 'Months', 'Years'];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() => _isLoading = true);

    // Load settings for default currency
    final settings = await ref.read(appSettingsProvider.future);
    if (mounted) {
      _selectedCurrencyCode = settings.baseCurrency;
    }

    // If editing, load plan
    if (widget.planId != null) {
      final plans = await ref.read(paymentPlansProvider.future);
      _existingPlan = plans.firstWhere(
        (p) => p.planId == widget.planId,
        orElse: () => throw Exception('Plan not found'),
      );

      if (_existingPlan != null) {
        _nameController.text = _existingPlan!.name;
        _termValueController.text = _existingPlan!.termValue.toString();
        _termUnit = _existingPlan!.termUnit;
        _rateController.text = _existingPlan!.monthlyInterestRate.toString();
        _minAmountController.text = _existingPlan!.minAmount?.toString() ?? '';
        _maxAmountController.text = _existingPlan!.maxAmount?.toString() ?? '';
        _selectedCurrencyCode = _existingPlan!.currencyCode;
        _allowCurrencyChange = _existingPlan!.allowCurrencyChange;
        _distributeCapitalAndInterest =
            _existingPlan!.distributeCapitalAndInterest;
        _periodStartsOnDisbursement = _existingPlan!.periodStartsOnDisbursement;

        // Category Logic
        if (_existingPlan!.applicableCategoryIds != null &&
            _existingPlan!.applicableCategoryIds!.isNotEmpty) {
          _limitByCategories = true;
          // If it's a single ID in comma separated string, take first. We only support single select in UI for now as requested.
          _selectedCategoryId = _existingPlan!.applicableCategoryIds!
              .split(',')
              .first;
        }

        // Load Frequency
        final frequencies = await ref.read(
          activePaymentFrequenciesProvider.future,
        );
        _selectedFrequency = frequencies
            .where((f) => f.id == _existingPlan!.paymentFrequencyId)
            .firstOrNull;

        _calculateInstallments();
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _calculateInstallments() {
    final termVal = int.tryParse(_termValueController.text) ?? 0;
    final freq = _selectedFrequency;

    if (termVal <= 0 || freq == null) {
      if (mounted && _calculatedInstallments != 0) {
        setState(() => _calculatedInstallments = 0);
      }
      return;
    }

    final termDays = LoanCalculator.calculateTermInDays(termVal, _termUnit);
    final count = LoanCalculator.calculateInstallmentsCount(
      termDays: termDays,
      frequencyDays: freq.daysInterval,
    );

    if (mounted && _calculatedInstallments != count) {
      setState(() => _calculatedInstallments = count);
    }
  }

  Future<void> _save() async {
    final l10n = S.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_limitByCategories && _selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(l10n.selectStartCategory)));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newPlan = PaymentPlan(
        planId: _existingPlan?.planId ?? const Uuid().v4(),
        name: _nameController.text,
        paymentFrequencyId: _selectedFrequency!.id,
        paymentFrequencyDays: _selectedFrequency!.daysInterval,
        termValue: int.parse(_termValueController.text),
        termUnit: _termUnit,
        installmentsTotal: _calculatedInstallments,
        monthlyInterestRate: double.parse(_rateController.text),
        minAmount: _minAmountController.text.isEmpty
            ? null
            : double.parse(_minAmountController.text),
        maxAmount: _maxAmountController.text.isEmpty
            ? null
            : double.parse(_maxAmountController.text),
        currencyCode: _selectedCurrencyCode,
        allowCurrencyChange: _allowCurrencyChange,
        distributeCapitalAndInterest: _distributeCapitalAndInterest,
        periodStartsOnDisbursement: _periodStartsOnDisbursement,
        isActive: _existingPlan?.isActive ?? true,
        applicableCategoryIds: _limitByCategories && _selectedCategoryId != null
            ? _selectedCategoryId
            : null,
        createdAt: _existingPlan?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.planId == null) {
        await ref.read(paymentPlansProvider.notifier).add(newPlan);
      } else {
        await ref.read(paymentPlansProvider.notifier).updatePlan(newPlan);
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(S.of(context).savedSuccessfully)),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).genericError('$e')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  // AppMoneyField instances are centralized in plan_form_view.dart.
  Widget build(BuildContext context) => _buildPlanView(context);

  Widget _buildCurrencySelector() {
    // Reusing logic from LoanFormScreen style
    final currencyInfo = CurrencyInfo.fromCode(_selectedCurrencyCode);

    return InkWell(
      onTap: () async {
        final result = await context.push<String>(
          '/settings/currency-selection',
        );
        if (result != null && result.isNotEmpty && mounted) {
          setState(() => _selectedCurrencyCode = result);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: S
              .of(context)
              .loanCurrencyLabel, // "Moneda del PrÃƒÂ©stamo"
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          border: const OutlineInputBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                  '${currencyInfo.name} (${currencyInfo.code})',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
