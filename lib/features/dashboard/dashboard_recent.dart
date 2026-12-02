part of 'dashboard_screen.dart';

/// Recent activity and quick action item widgets.
extension _DashboardRecent on _DashboardScreenState {
  Widget _buildRecentSection(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                S.of(context).quickActions,
                style: AppTypography.titleLarge.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                _buildQuickActionItem(
                  context,
                  icon: Icons.route,
                  iconColor: colorScheme.primary,
                  title: S.of(context).collectionRoute,
                  subtitle: S.of(context).viewCollectionCustomers,
                  onTap: () => context.go('/cobrar'),
                ),
                const Divider(height: 1),
                _buildQuickActionItem(
                  context,
                  icon: Icons.people,
                  iconColor: isDark
                      ? AppColors.secondaryDarkTheme
                      : AppColors.accent,
                  title: S.of(context).viewCustomers,
                  subtitle: S.of(context).allCustomersList,
                  onTap: () => context.go('/customers'),
                ),
                const Divider(height: 1),
                _buildQuickActionItem(
                  context,
                  icon: Icons.history,
                  iconColor: isDark ? AppColors.infoDark : AppColors.info,
                  title: S.of(context).paymentHistory,
                  subtitle: S.of(context).viewAllPayments,
                  onTap: () => context.go('/payments'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  AppText(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
