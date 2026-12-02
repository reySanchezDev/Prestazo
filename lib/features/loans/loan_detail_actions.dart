part of 'loan_detail_screen.dart';

/// Handle edit loan action with validation
Future<void> _handleEditLoan(
  BuildContext context,
  WidgetRef ref,
  String loanId,
) async {
  try {
    final payments = await ref.read(paymentsByLoanProvider(loanId).future);
    final hasValidPayments = payments.any((p) => p.voidedAt == null);

    if (!context.mounted) return;

    if (hasValidPayments) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.lock_clock,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.warningDark
                    : AppColors.warning,
              ),
              const SizedBox(width: 8),
              AppText(S.of(context).restrictedEditTitle),
            ],
          ),
          content: AppText(S.of(context).restrictedEditMessage),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: AppText(S.of(context).understood),
            ),
          ],
        ),
      );
      return;
    }

    await context.pushNamed('edit-loan', pathParameters: {'id': loanId});
  } on Exception catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).errorCheckingPayments(e.toString())),
        ),
      );
    }
  }
}

/// Show delete confirmation dialog for a loan
Future<void> _showDeleteConfirmation(
  BuildContext context,
  WidgetRef ref,
  String loanId,
) async {
  try {
    // First check if loan has payments
    final payments = await ref.read(paymentsByLoanProvider(loanId).future);
    final hasPayments = payments.isNotEmpty;

    if (!context.mounted) return;

    if (hasPayments) {
      // Cannot delete loan with payments
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning_amber,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.warningDark
                    : AppColors.warning,
              ),
              const SizedBox(width: 8),
              AppText(S.of(context).cannotDeleteTitle),
            ],
          ),
          content: AppText(S.of(context).cannotDeleteMessage),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: AppText(S.of(context).understood),
            ),
          ],
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.delete_forever,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.errorDark
                  : AppColors.danger,
            ),
            const SizedBox(width: 8),
            AppText(S.of(context).deleteLoanTitle),
          ],
        ),
        content: AppText(S.of(context).deleteLoanConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(S.of(context).cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(S.of(context).delete),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && context.mounted) {
      try {
        // Capture customerId for refresh
        final loan = ref.read(loanByIdProvider(loanId)).valueOrNull;
        final customerId = loan?.customerId;

        // Delete loan and associated cycles
        final loanNotifier = ref.read(loansProvider.notifier);
        final success = await loanNotifier.deleteLoan(loanId);

        if (success && context.mounted) {
          // Force refresh of all related lists
          ref
            ..invalidate(loansProvider)
            ..invalidate(loansWithCustomerProvider)
            ..invalidate(loanCountProvider)
            ..invalidate(totalPrincipalBalanceProvider)
            ..invalidate(dashboardProvider);

          if (customerId != null) {
            ref
              ..invalidate(loansByCustomerProvider(customerId))
              ..invalidate(activeLoansByCustomerProvider(customerId))
              ..invalidate(customerByIdProvider(customerId));
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).loanDeletedSuccess),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.successDark
                  : AppColors.success,
            ),
          );
          context.pop(); // Go back
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).errorDeletingLoan),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      } on Exception catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).genericError(e.toString())),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  } on Exception catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).genericError(e.toString())),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
