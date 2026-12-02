part of 'monetary_settings_screen.dart';

// This extension is the same State implementation split across a library part.

/// Monetary settings view extracted from the state class.
extension _MonetarySettingsView on _MonetarySettingsScreenState {
  Widget _buildMonetaryView(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              S.of(context).monetaryManagement,
              style: AppTypography.titleMedium,
            ),
            AppText(
              S.of(context).monetarySubtitle,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: settingsAsync.when(
        data: (settings) {
          final baseCurrency = settings.baseCurrency;
          final currencySymbol = CurrencyUtils.getCurrencySymbol(baseCurrency);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ..._buildBaseSection(context, settings, currencySymbol),
              const SizedBox(height: 24),
              // 2. Currency Center Section
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: AppText(
                  S.of(context).currencyCenter,
                  style: AppTypography.titleMedium.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.currency_exchange,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      title: AppText(S.of(context).manageExchangeRates),
                      subtitle: AppText(S.of(context).currencyMaster),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/settings/exchange-rates'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Icon(
                        Icons.edit_note,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                      title: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: AppText(S.of(context).contractRatePolicy),
                          ),
                          const SizedBox(width: 8),
                          _buildInfoButton(
                            title: S.of(context).contractRatePolicy,
                            func: S.of(context).helpContractRatePolicyFunc,
                            affects: S
                                .of(context)
                                .helpContractRatePolicyAffects,
                            example: S.of(context).helpContractRatePolicyEx,
                          ),
                        ],
                      ),
                      subtitle: AppText(S.of(context).contractRatePolicyDesc),
                      value: _snapshotPolicy,
                      onChanged: (v) {
                        _updateState(() => _snapshotPolicy = v);
                        _saveSetting('allow_manual_exchange_rate', v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // 3. Reporting Section
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: AppText(
                  S.of(context).reportConsolidation,
                  style: AppTypography.titleMedium.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: AppText(S.of(context).presentationCurrency),
                  subtitle: AppText(settings.reportCurrency),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final newCurrency = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CurrencySelectionScreen(
                          initialValue: settings.reportCurrency,
                        ),
                      ),
                    );
                    if (newCurrency != null &&
                        newCurrency != settings.reportCurrency) {
                      if (!context.mounted) return;
                      // Validation: Check if we can convert from Base to New Report
                      // Source: Base -> Target: New Report
                      final isValid = await _validateRateAndBlock(
                        context,
                        settings.baseCurrency,
                        newCurrency,
                      );
                      if (!isValid) return;

                      if (!context.mounted) return;
                      await _updateReportCurrency(context, newCurrency);
                    }
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: AppText(S.of(context).genericError('$err'))),
      ),
    );
  }
}
