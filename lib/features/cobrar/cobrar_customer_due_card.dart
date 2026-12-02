part of 'cobrar_screen.dart';

class _CustomerDueCard extends StatelessWidget {
  const _CustomerDueCard({
    required this.customer,
    required this.filter,
    required this.onTap,
    required this.onPayment,
  });
  final CustomerDueInfo customer;
  final CobrarFilter filter;
  final VoidCallback onTap;
  final VoidCallback onPayment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: customer.isInMora
                      ? theme.colorScheme.error.withValues(alpha: 0.1)
                      : (isDark ? AppColors.infoDark : AppColors.primary)
                            .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppText(
                    customer.displayName[0].toUpperCase(),
                    style: AppTypography.titleLarge.copyWith(
                      color: customer.isInMora
                          ? theme.colorScheme.error
                          : (isDark ? AppColors.infoDark : AppColors.primary),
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
                        Expanded(
                          child: AppText(
                            customer.displayName,
                            style: AppTypography.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (customer.isInMora)
                          const StatusBadge(
                            status: AppStatus.loanOverdue,
                            isCompact: true,
                          ),
                      ],
                    ),
                    if (customer.alias != null)
                      AppText(
                        customer.customerName,
                        style: AppTypography.bodySmall,
                      ),
                    AppText(
                      customer.loans.length > 1
                          ? '${S.of(context).loanLabelPrefix} ${customer.loans.map((l) => l.loanNumber ?? "S/N").join(", ")}'
                          : '${S.of(context).loanLabelPrefix} ${customer.loans.firstOrNull?.loanNumber ?? "S/N"}',
                      style: AppTypography.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Due Date Display
          if (customer.loans.isNotEmpty) ...[
            Builder(
              builder: (context) {
                // Find relevant date based on filter
                DateTime? displayDate;
                var label = '';

                // Get all valid dates from loans
                final dates = customer.loans
                    .map((l) => l.nextDueDate)
                    .where((d) => d != null)
                    .cast<DateTime>()
                    .toList();

                if (dates.isNotEmpty) {
                  // Sort dates ascending
                  dates.sort();

                  if (filter == CobrarFilter.upcoming) {
                    displayDate = dates.first;
                    label = S.of(context).dueToday;
                  } else {
                    displayDate = dates.first; // Oldest overdue
                    label = S.of(context).overdueSince;
                  }
                }

                if (displayDate == null) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: filter == CobrarFilter.overdue
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      AppText(
                        '$label ${_formatDate(context, displayDate)}',
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: filter == CobrarFilter.overdue
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],

          const SizedBox(height: 16),

          // Info wrap
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              if (customer.hasPlanLoans)
                MoneyLabel(
                  label: S.of(context).installmentAmount,
                  amount: customer.totalInstallmentAmount,
                  // If overdue, show in red, otherwise standard color
                  amountColor: customer.isInMora
                      ? theme.colorScheme.error
                      : null,
                ),

              if (customer.hasSimpleLoans) ...[
                MoneyLabel(
                  label: S.of(context).interestExpected,
                  amount: customer.totalInterestExpected,
                ),
                MoneyLabel(
                  label: S.of(context).pending,
                  amount: customer.totalInterestPending,
                  amountColor: customer.totalInterestPending > 0
                      ? theme.colorScheme.error
                      : null,
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              MoneyLabel(
                label: S.of(context).capital,
                amount: customer.totalCapitalBalance,
              ),
              if (customer.lastPaymentDate != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      S.of(context).lastPayment,
                      style: AppTypography.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      _formatDate(context, customer.lastPaymentDate!),
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
            ],
          ),

          if (customer.daysOverdue > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: AppText(
                '${customer.daysOverdue} ${S.of(context).daysOverdue}',
                style: AppTypography.labelSmall.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],

          // Loans count
          if (customer.loans.length > 1) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    (Theme.of(context).brightness == Brightness.dark
                            ? AppColors.infoDark
                            : AppColors.primary)
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: AppText(
                '${customer.loans.length} ${S.of(context).activeLoansCount}',
                style: AppTypography.labelSmall.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.infoDark
                      : AppColors.primary,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Action button
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: S.of(context).registerPayment,
              icon: Icons.payment,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              onPressed: onPayment,
            ),
          ),
        ],
      ),
    );
  }

  /// Formatea una fecha siempre como dd/mm/yyyy.
  String _formatDate(BuildContext context, DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
