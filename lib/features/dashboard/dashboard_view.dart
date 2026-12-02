part of 'dashboard_screen.dart';

/// Main dashboard view.
extension _DashboardView on _DashboardScreenState {
  Widget _buildDashboardView(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    // Listen for rate warnings
    ref.listen<DashboardStats>(dashboardProvider, (previous, next) {
      if ((previous?.isLoading ?? false) &&
          !next.isLoading &&
          next.showRateWarning) {
        // Show dialog only when transition from loading to done with warning
        Future.microtask(() {
          if (context.mounted) _showRateWarningDialog(context);
        });
      }
    });

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            // Header (SliverAppBar)
            _buildHeader(context, ref),

            // Quick Actions
            SliverToBoxAdapter(child: _buildQuickActions(context)),

            // KPI Cards
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: _buildKpiGrid(context, dashboardState, ref),
            ),

            // Today's Summary
            // Today's Summary
            SliverToBoxAdapter(
              child: _buildTodaySummary(context, dashboardState, ref),
            ),

            // Recent Activity Section
            SliverToBoxAdapter(child: _buildRecentSection(context)),
          ],
        ),
      ),
    );
  }
}
