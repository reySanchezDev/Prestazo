part of 'dashboard_screen.dart';

/// Header and quick action widgets.
extension _DashboardHeader on _DashboardScreenState {
  void _showRateWarningDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // User must choose an action
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  S.of(context).defineExchangeRateMessage,
                  style: AppTypography.titleMedium,
                ),
              ),
            ],
          ),
          content: AppText(
            S.of(context).conversionErrorMessage,
            style: AppTypography.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
              },
              child: AppText(S.of(context).cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/settings/exchange-rates');
              },
              child: AppText(S.of(context).goToExchangeRates),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.value;
    final theme = Theme.of(context);

    var title = S.of(context).appName;
    if (settings != null &&
        settings.showCompanyName &&
        settings.companyName != null &&
        settings.companyName!.isNotEmpty) {
      title = '${S.of(context).appName} - ${settings.companyName}';
    }

    return SliverAppBar(
      pinned: true,
      expandedHeight: 100,
      backgroundColor: theme.appBarTheme.backgroundColor,
      // No shape allows it to be flat/rectangular like other screens
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              title,
              style: AppTypography.titleMedium.copyWith(
                color: theme.appBarTheme.foregroundColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            AppText(
              _getGreeting(context),
              style: AppTypography.bodySmall.copyWith(
                color: theme.appBarTheme.foregroundColor?.withValues(
                  alpha: 0.8,
                ),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final s = S.of(context);
    if (hour < 12) return s.goodMorning;
    if (hour < 18) return s.goodAfternoon;
    return s.goodEvening;
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        24,
        16,
        0,
      ), // Added top padding (24) to separate from header
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              label: S.of(context).registerPayment,
              icon: Icons.add_circle_outline,
              // Changed variant to secondary to distinguish from primary header
              variant: AppButtonVariant.secondary,
              onPressed: () => context.push('/payment/new'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              label: S.of(context).newCustomerLabel,
              icon: Icons.person_add_outlined,
              variant: AppButtonVariant.outline,
              onPressed: () => context.push('/customer/new'),
            ),
          ),
        ],
      ),
    );
  }

  /// Get color based on capital usage percentage
  Color _getCapitalUsageColor(BuildContext context, double percentage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (percentage <= 0) {
      // In Dark Mode, use a brighter blue (info or primaryLight) instead of deep primary
      return isDark ? AppColors.infoDark : AppColors.primary;
    }
    if (percentage < 50) {
      return isDark ? AppColors.successDark : AppColors.success;
    }
    if (percentage < 75) {
      return isDark ? AppColors.warningDark : AppColors.warning;
    }
    if (percentage < 90) {
      return AppColors.criticalUsage;
    }
    return isDark ? AppColors.errorDark : AppColors.danger;
  }
}
