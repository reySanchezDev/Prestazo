part of 'dashboard_screen.dart';

/// Today's dashboard summary widgets.
extension _DashboardSummary on _DashboardScreenState {
  String _formatNumber(double value) => CurrencyUtils.formatAmount(
    value,
    currencyCode: ref.read(currencyProvider).code,
  );

  Widget _buildTodaySummary(
    BuildContext context,
    DashboardStats stats,
    WidgetRef ref,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reportSymbol = stats.displaySymbol;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today, color: colorScheme.primary),
                const SizedBox(width: 8),
                AppText(
                  S.of(context).today,
                  style: AppTypography.titleMedium.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        S.of(context).capitalRecovered,
                        style: AppTypography.bodySmall.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      MoneyDisplay(
                        amount: stats.capitalRecoveredToday,
                        currencySymbol: reportSymbol,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: colorScheme.outlineVariant,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          S.of(context).payments,
                          style: AppTypography.bodySmall.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: AppText(
                            '${stats.paymentsTodayCount}',
                            style: AppTypography.headlineSmall.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (stats.collectedToday > 0) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    S.of(context).collectedToday,
                    style: AppTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  MoneyDisplay(
                    amount: stats.collectedToday,
                    size: MoneyDisplaySize.small,
                    color: isDark ? AppColors.successDark : AppColors.success,
                    currencySymbol: reportSymbol,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

}
