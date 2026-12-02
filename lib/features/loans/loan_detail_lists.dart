part of 'loan_detail_screen.dart';

class _PendingInterestLabel extends ConsumerWidget {
  const _PendingInterestLabel({
    required this.loanId,
    required this.currencySymbol,
  });
  final String loanId;
  final String currencySymbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch refresh trigger to force recalculation when data changes
    final refreshTrigger = ref.watch(refreshTriggerProvider);

    // Use CENTRALIZED calculation provider - SINGLE SOURCE OF TRUTH
    final calcParams = LoanCalculationParams(
      loanId: loanId,
      refreshTrigger: refreshTrigger,
    );
    final calcAsync = ref.watch(loanCalculationProvider(calcParams));

    return calcAsync.when(
      loading: () => AppText(S.of(context).calculating),
      error: (e, _) => const AppText('-'),
      data: (calc) {
        // overdueInterest is the correct value from centralized service
        return MoneyLabel(
          label: S.of(context).pendingInterest,
          amount: calc.overdueInterest,
          amountColor: calc.overdueInterest > 0
              ? (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.warningDark
                    : AppColors.warning)
              : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.successDark
                    : AppColors.success),
          currencySymbol: currencySymbol,
        );
      },
    );
  }
}

class _BillingCyclesList extends ConsumerWidget {
  const _BillingCyclesList({required this.loanId});
  final String loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cyclesAsync = ref.watch(billingCyclesByLoanProvider(loanId));

    return cyclesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppText(S.of(context).errorLoadingCycles(e.toString())),
      data: (cycles) {
        if (cycles.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AppText(S.of(context).noBillingCycles),
            ),
          );
        }

        // Show newest cycles first
        final sortedCycles = cycles.toList()
          ..sort((a, b) => b.dueDate.compareTo(a.dueDate));

        return Column(
          children: sortedCycles
              .map(
                (cycle) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _CycleCard(cycle: cycle),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _PaymentsList extends ConsumerWidget {
  const _PaymentsList({required this.loanId});
  final String loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsByLoanProvider(loanId));

    return paymentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          AppText(S.of(context).errorLoadingPayments(e.toString())),
      data: (payments) {
        if (payments.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AppText(S.of(context).noPaymentsRegistered),
            ),
          );
        }

        return Column(
          children: payments
              .map(
                (payment) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PaymentCard(payment: payment),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _CycleCard extends StatelessWidget {
  const _CycleCard({required this.cycle});
  final BillingCycle cycle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppStatus.getColor(cycle.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: AppText(
                '#${cycle.cycleNumber}',
                style: AppTypography.titleSmall.copyWith(
                  color: AppStatus.getColor(cycle.status),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppText(
                      '${S.of(context).dueDate} ${_formatDate(context, cycle.dueDate)}',
                      style: AppTypography.bodyMedium,
                    ),
                    const Spacer(),
                    StatusBadge(status: cycle.status, isCompact: true),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    MoneyLabel(
                      label: S.of(context).expected,
                      amount:
                          cycle.installmentExpected ?? cycle.interestExpected,
                      isCompact: true,
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: MoneyLabel(
                        label: S.of(context).pending,
                        // VISUAL FIX: If paid, always show 0.00
                        amount: cycle.status == 'PAID'
                            ? 0
                            : (cycle.installmentPending ??
                                  cycle.interestPending),
                        amountColor:
                            (cycle.status != 'PAID' &&
                                (cycle.installmentPending ??
                                        cycle.interestPending) >
                                    0)
                            ? Theme.of(context).colorScheme.error
                            : (Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.successDark
                                  : AppColors.success),
                        isCompact: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.yMd(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }
}
