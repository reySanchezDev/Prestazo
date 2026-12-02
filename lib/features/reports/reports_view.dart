part of 'reports_screen.dart';

// This extension is the same State implementation split across a library part.

/// Main reports view.
extension _ReportsView on _ReportsScreenState {
  Widget _buildReportsView(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: AppText(S.of(context).reports),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: S.of(context).reportsMenu,
          onPressed: () => _arcSideBarKey.currentState?.toggle(),
        ),
        // Buttons moved to individual report tabs
      ),
      body: Stack(
        children: [
          // Main content
          if (_selectedTab == 0)
            _buildRealizedTab()
          else
            _selectedTab == 1
                ? _buildProjectedTab()
                : const FxDifferentialReportScreen(),
          // Arc Sidebar custom widget
          ArcSideBar(
            key: _arcSideBarKey,
            accentColor: Theme.of(context).colorScheme.primary,
            selectedIndex: _selectedTab,
            header: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: AppText(
                S.of(context).reports,
                style: AppTypography.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            items: [
              ArcSideBarItem(
                icon: Icons.attach_money,
                title: S.of(context).realizedEarnings,
                onTap: () {
                  if (_selectedTab != 0) {
                    _updateState(() => _selectedTab = 0);
                  }
                },
              ),
              ArcSideBarItem(
                icon: Icons.trending_up,
                title: S.of(context).projectedEarnings,
                onTap: () {
                  if (_selectedTab != 1) {
                    _updateState(() => _selectedTab = 1);
                  }
                },
              ),
              ArcSideBarItem(
                icon: Icons.currency_exchange,
                title: S.of(context).currencyDifferentialReport,
                onTap: () {
                  if (_selectedTab != 2) {
                    _updateState(() => _selectedTab = 2);
                  }
                },
              ),
            ],
            onItemSelected: (index) {
              _updateState(() => _selectedTab = index);
            },
            footer: Padding(
              padding: const EdgeInsets.all(16),
              child: AppText(
                S.of(context).selectReportType,
                style: AppTypography.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
