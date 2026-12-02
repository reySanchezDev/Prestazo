part of 'dashboard_screen.dart';

/// Capital and detailed KPI cards.
extension _DashboardCapital on _DashboardScreenState {
  Widget _buildCapitalCard(
    BuildContext context, {
    required DashboardStats stats,
    required Color capitalColor,
    required String currencySymbol,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                S.of(context).capitalPlacedLabel,
                style: AppTypography.titleMedium.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: capitalColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: capitalColor,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          MoneyDisplay(
            amount: stats.totalPrincipalBalance,
            color: capitalColor,
            currencySymbol: currencySymbol,
            size: MoneyDisplaySize.large,
          ),
          const SizedBox(height: 4),
          AppText(
            '${S.of(context).ofAmount} $currencySymbol ${_formatNumber(stats.availableCapital)}',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final percentage = (stats.capitalUsagePercentage / 100).clamp(
                0.0,
                1.0,
              );
              final maxWidth = constraints.maxWidth;
              final progressWidth = maxWidth * percentage;
              final showTextInside = percentage > 0.15;

              return SizedBox(
                height: 20,
                child: Stack(
                  children: [
                    // Base background bar
                    Container(
                      width: maxWidth,
                      decoration: BoxDecoration(
                        color: capitalColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    // Progress bar
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      width: progressWidth,
                      decoration: BoxDecoration(
                        color: capitalColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    // Text positioning
                    if (showTextInside)
                      Positioned(
                        right: maxWidth - progressWidth + 6,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: AppText(
                            '${stats.capitalUsagePercentage.toStringAsFixed(0)}%',
                            style: AppTypography.labelSmall.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        left: progressWidth + 6,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: AppText(
                            '${stats.capitalUsagePercentage.toStringAsFixed(0)}%',
                            style: AppTypography.labelSmall.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Full width KPI card for Earnings
  Widget _buildFullWidthKpiCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required double value,
    required String currencySymbol,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                MoneyDisplay(
                  amount: value,
                  currencySymbol: currencySymbol,
                  size: MoneyDisplaySize.large,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 8),
                AppText(
                  label,
                  style: AppTypography.titleMedium.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Grid KPI card - Icon top left
  Widget _buildKpiCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    double? value,
    String? valueText,
    bool isWarning = false,
    String? currencySymbol,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (value != null)
                MoneyDisplay(amount: value, currencySymbol: currencySymbol)
              else if (valueText != null)
                AppText(
                  valueText,
                  style: AppTypography.headlineSmall.copyWith(
                    color: isWarning
                        ? theme.colorScheme.error
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              AppText(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
