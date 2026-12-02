import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:prestamos_app/core/constants/app_status.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/billing_cycle.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/models/payment.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/services/whatsapp_service.dart';

part 'loan_detail_actions.dart';
part 'loan_detail_receipt_actions.dart';
part 'loan_detail_view.dart';
part 'loan_detail_summary.dart';
part 'loan_detail_lists.dart';
part 'loan_detail_payment_card.dart';

/// Pantalla de detalle de prÃƒÆ’Ã‚Â©stamo.
class LoanDetailScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [LoanDetailScreen].
  const LoanDetailScreen({required this.loanId, super.key});

  /// Identificador ÃƒÆ’Ã‚Âºnico del prÃƒÆ’Ã‚Â©stamo a mostrar.
  final String loanId;

  @override
  ConsumerState<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends ConsumerState<LoanDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Check for missing cycles after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForMissingCycles();
    });
  }

  Future<void> _checkForMissingCycles() async {
    try {
      // Wait for the loan to actually load (not just use cached value)
      final loan = await ref.read(loanByIdProvider(widget.loanId).future);
      if (loan != null &&
          (loan.status == 'ACTIVE' || loan.status == 'IN_MORA')) {
        final service = ref.read(billingCycleServiceProvider);

        final newCycles = await service.generateMissingCycles(loan);
        if (newCycles.isNotEmpty && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(
                S.of(context).generatedBillingCycles(newCycles.length),
              ),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.infoDark
                  : AppColors.info,
            ),
          );
          // Invalidate ALL cycle-related providers to ensure fresh data
          ref
            ..invalidate(billingCyclesByLoanProvider(widget.loanId))
            ..invalidate(pendingBillingCyclesProvider(widget.loanId))
            // Update loan status if it changed to overdue
            ..invalidate(loanByIdProvider(widget.loanId))
            ..invalidate(loansProvider); // Refresh main list too
          // Force recalculation of interest with fresh cycle data
          ref.read(refreshTriggerProvider.notifier).state++;
        }
      }
    } on Exception catch (_) {
      // Ignore error checking cycles
    }
  }

  @override
  Widget build(BuildContext context) => _buildLoanDetailView(context);
}
