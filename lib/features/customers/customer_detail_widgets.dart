part of 'customer_detail_screen.dart';

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.currencySymbol,
  });
  final String label;
  final double value;
  final IconData icon;
  final Color iconColor;
  final String? currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 4),
            AppText(label, style: context.textStyles.labelSmall),
          ],
        ),
        const SizedBox(height: 4),
        MoneyDisplay(amount: value, currencySymbol: currencySymbol),
      ],
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan, required this.onTap});
  final Loan loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isClosed = loan.status == AppStatus.loanClosed;
    final currencySymbol = CurrencyUtils.getCurrencySymbol(loan.currencyCode);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        AppText(
                          '${S.of(context).loan} ${loan.loanNumber != null ? "#${loan.loanNumber}" : ""} ',
                          style: context.textStyles.labelMedium,
                        ),
                        MoneyDisplay(
                          amount: loan.principalOriginal,
                          size: MoneyDisplaySize.small,
                          currencySymbol: currencySymbol,
                        ),
                      ],
                    ),
                    AppText(
                      '${S.of(context).rate}: ${loan.monthlyInterestRate.toStringAsFixed(2)}% ${S.of(context).monthly}',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(status: loan.status, isCompact: true),
            ],
          ),
          if (!isClosed) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MoneyLabel(
                    label: S.of(context).capitalBalance,
                    amount: loan.principalBalance,
                    currencySymbol: currencySymbol,
                  ),
                ),
                Expanded(
                  child: MoneyLabel(
                    label: S.of(context).monthlyInterest,
                    amount: loan.calculateMonthlyInterest(),
                    currencySymbol: currencySymbol,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            AppText(
              '${S.of(context).statusClosed} ${loan.closedAt != null ? _formatDate(loan.closedAt!) : "N/A"}',
              style: context.textStyles.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
