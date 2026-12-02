import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/providers/currency_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/providers/providers.dart';

part 'loan_edit_view.dart';
part 'loan_edit_cards.dart';
part 'loan_edit_fields.dart';
part 'loan_edit_widgets.dart';

/// Pantalla para editar un prÃƒÂ©stamo existente.
/// Nota: Permite editar Capital, Fecha, Tasa, Notas.
class LoanEditScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [LoanEditScreen].
  const LoanEditScreen({required this.loanId, super.key});

  /// Identificador ÃƒÂºnico del prÃƒÂ©stamo a editar.
  final String loanId;

  @override
  ConsumerState<LoanEditScreen> createState() => _LoanEditScreenState();
}

class _LoanEditScreenState extends ConsumerState<LoanEditScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _formKey = GlobalKey<FormState>();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();
  final _principalController = TextEditingController();
  DateTime? _disbursementDate;
  DateTime? _endDate;
  String _billingFrequency = 'MONTHLY';
  int? _paymentFrequencyDays;

  late Loan _loan;
  bool _isLoading = false;
  bool _isLoaded = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLoan();
  }

  Future<void> _loadLoan() async {
    try {
      final repo = ref.read(loanRepositoryProvider);
      final loan = await repo.getLoanById(widget.loanId);

      if (!mounted) return;

      if (loan != null) {
        setState(() {
          _loan = loan;
          _rateController.text = loan.monthlyInterestRate.toStringAsFixed(2);
          _notesController.text = loan.notes ?? '';
          _principalController.text = loan.principalOriginal.toStringAsFixed(2);
          _disbursementDate = loan.disbursementDate;
          _endDate = loan.endDate;
          _billingFrequency = loan.billingFrequency;
          _paymentFrequencyDays = loan.paymentFrequencyDays;
          _isLoaded = true;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage = S.of(context).loanNotLoaded;
          _isLoaded = true;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = S.of(context).genericError(e.toString());
          _isLoaded = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _rateController.dispose();
    _notesController.dispose();
    _principalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildLoanEditView(context);

  Future<void> _saveLoan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_disbursementDate == null) return;

    setState(() => _isLoading = true);

    try {
      final newPrincipal =
          double.tryParse(_principalController.text.replaceAll(',', '')) ??
          _loan.principalOriginal;
      final newRate = double.parse(_rateController.text);
      final notes = _notesController.text.trim();

      // Check if critical fields changed
      final needsRecalculation =
          newPrincipal != _loan.principalOriginal ||
          newRate != _loan.monthlyInterestRate ||
          _disbursementDate != _loan.disbursementDate ||
          _billingFrequency != _loan.billingFrequency;

      var newBalance = _loan.principalBalance;
      if (newPrincipal != _loan.principalOriginal) {
        final paid = _loan.principalOriginal - _loan.principalBalance;
        newBalance = newPrincipal - paid;
        if (newBalance < 0) newBalance = 0;
      }

      final updatedLoan = _loan.copyWith(
        principalOriginal: newPrincipal,
        principalBalance: newBalance,
        monthlyInterestRate: newRate,
        billingFrequency: _billingFrequency,
        paymentFrequencyDays: _paymentFrequencyDays,
        disbursementDate: _disbursementDate,
        endDate: _endDate,
        notes: notes.isEmpty ? null : notes,
        updatedAt: DateTime.now(),
      );

      final success = await ref
          .read(loansProvider.notifier)
          .updateLoan(updatedLoan);

      if (success) {
        if (needsRecalculation) {
          final service = ref.read(billingCycleServiceProvider);

          await service.regenerateFutureCycles(updatedLoan);

          await ref.read(dashboardProvider.notifier).refresh();
          ref
            ..invalidate(loanByIdProvider(widget.loanId))
            ..invalidate(loansByCustomerProvider(updatedLoan.customerId))
            // Force refresh of cycles and calculations
            ..invalidate(billingCyclesByLoanProvider(widget.loanId))
            ..invalidate(pendingBillingCyclesProvider(widget.loanId));
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).loanUpdatedRecalculated),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.successDark
                  : AppColors.success,
            ),
          );
          context.pop();
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).errorUpdatingLoan),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).genericError(e.toString())),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getStatusLabel(String status) {
    return switch (status) {
      'ACTIVE' => S.of(context).statusActive,
      'IN_MORA' => S.of(context).statusInMora,
      'CLOSED' => S.of(context).statusClosed,
      'CANCELLED' => S.of(context).statusCancelled,
      _ => status,
    };
  }
}
