part of 'customer_detail_screen.dart';

/// Loan and action sections for the customer detail screen.
extension _CustomerDetailActions on CustomerDetailScreen {
  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: S.of(context).newLoan,
            icon: Icons.add_card,
            onPressed: () => context.push('/customer/$customerId/loan/new'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            label: S.of(context).registerPayment,
            icon: Icons.payment,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.push('/payment/new', extra: {'customerId': customerId}),
          ),
        ),
      ],
    );
  }

  Widget _buildLoansSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Loan>> loansAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(S.of(context).loans, style: context.textStyles.titleLarge),
            TextButton(onPressed: () {}, child: AppText(S.of(context).viewAll)),
          ],
        ),
        const SizedBox(height: 8),
        loansAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AppText(S.of(context).genericError(e.toString())),
          data: (loans) {
            if (loans.isEmpty) {
              return AppEmptyState(
                icon: Icons.receipt_long,
                title: S.of(context).noLoans,
                message: S.of(context).noLoansDesc,
              );
            }

            return Column(
              children: loans
                  .map(
                    (loan) => Dismissible(
                      key: ValueKey(loan.loanId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        // 1. Validation: Check for existing payments
                        final paymentRepo = ref.read(paymentRepositoryProvider);
                        final payments = await paymentRepo.getPaymentsByLoanId(
                          loan.loanId,
                        );

                        if (payments.isNotEmpty) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: AppText(
                                  S.of(context).cannotDeleteWithPayments,
                                ),
                                backgroundColor: AppColors.danger,
                              ),
                            );
                          }
                          return false;
                        }

                        if (!context.mounted) return false;

                        // 2. Confirmation Dialog
                        return showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: AppText(S.of(context).confirmDelete),
                            content: AppText(
                              S.of(context).deleteLoanConfirmationMsg,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: AppText(S.of(context).cancel),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.danger,
                                ),
                                child: AppText(S.of(context).delete),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (direction) async {
                        try {
                          await ref
                              .read(loanRepositoryProvider)
                              .deleteLoan(loan.loanId);
                          // Refresh data
                          ref
                            ..invalidate(loansByCustomerProvider(customerId))
                            ..invalidate(customerByIdProvider(customerId));

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: AppText(S.of(context).loanDeleted),
                              ),
                            );
                          }
                        } on Exception catch (e) {
                          // Force refresh to "undo" visual removal
                          ref.invalidate(loansByCustomerProvider(customerId));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: AppText(
                                  S.of(context).genericError(e.toString()),
                                ),
                              ),
                            );
                          }
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _LoanCard(
                          loan: loan,
                          onTap: () => context.push('/loan/${loan.loanId}'),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
