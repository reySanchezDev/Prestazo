part of 'dashboard_screen.dart';

/// KPI and capital summary widgets.
extension _DashboardKpi on _DashboardScreenState {
  Widget _buildKpiGrid(
    BuildContext context,
    DashboardStats stats,
    WidgetRef ref,
  ) {
    if (stats.isLoading) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (stats.error != null) {
      final errorMessage = stats.error == 'exchange_rate_required'
          ? S.of(context).defineExchangeRateMessage
          : S.of(context).genericError(stats.error!);
      return SliverToBoxAdapter(
        child: AppError(
          title: errorMessage,
          onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
        ),
      );
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final capitalColor = _getCapitalUsageColor(
      context,
      stats.capitalUsagePercentage,
    );
    final reportSymbol = stats.displaySymbol;

    return SliverList(
      delegate: SliverChildListDelegate([
        // 1. Capital Colocado (Full Width)
        _buildCapitalCard(
          context,
          stats: stats,
          capitalColor: capitalColor,
          currencySymbol: reportSymbol,
          onTap: () => context.go('/customers'),
        ),
        const SizedBox(height: 12),

        // 2. Ganancias del Mes (Full Width)
        _buildFullWidthKpiCard(
          context,
          icon: Icons.trending_up,
          iconColor: isDark ? AppColors.successDark : AppColors.success,
          label: S.of(context).earningsMonthLabel,
          value: stats.earningsMonth,
          currencySymbol: reportSymbol,
          onTap: () => context.go('/reports?tab=0'),
        ),
        const SizedBox(height: 12),

        // 3. 2x2 Grid (Proyeccion, Vencidos, Activos, Clientes)
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4, // Adjusted for typical mobile screen aspects
          children: [
            _buildKpiCard(
              context,
              icon: Icons.show_chart,
              iconColor: isDark ? AppColors.infoDark : AppColors.info,
              label: S.of(context).projectedMonthLabel,
              value: stats.projectedEarnings,
              currencySymbol: reportSymbol,
              onTap: () => context.go('/reports?tab=1'),
            ),
            _buildKpiCard(
              context,
              icon: Icons.warning_amber,
              iconColor: theme.colorScheme.error,
              label: S.of(context).overdueLoansLabel,
              valueText: '${stats.overdueCount}',
              isWarning: stats.overdueCount > 0,
              onTap: () => context.go('/cobrar'),
            ),
            _buildKpiCard(
              context,
              icon: Icons.receipt_long,
              iconColor: isDark ? AppColors.infoDark : AppColors.info,
              label: S.of(context).activeLoansLabel,
              valueText: '${stats.activeLoans}',
              onTap: () => context.go('/customers'),
            ),
            _buildKpiCard(
              context,
              icon: Icons.people,
              iconColor: isDark
                  ? AppColors.secondaryDarkTheme
                  : AppColors.accent,
              label: S.of(context).activeCustomersLabel,
              valueText: '${stats.activeCustomers}',
              onTap: () => context.go('/customers'),
            ),
          ],
        ),
      ]),
    );
  }
}

/// Capital card with progress indicator - Full Width
