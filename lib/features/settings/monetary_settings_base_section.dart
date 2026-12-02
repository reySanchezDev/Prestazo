part of 'monetary_settings_screen.dart';

// This extension is the same State implementation split across a library part.

/// Base currency and capital controls.
extension _MonetarySettingsBaseSection on _MonetarySettingsScreenState {
  List<Widget> _buildBaseSection(
    BuildContext context,
    AppSettings settings,
    String currencySymbol,
  ) => <Widget>[
    // 1. Base Configuration Section
    _buildSectionHeader(context, S.of(context).baseConfiguration),
    const SizedBox(height: 8),
    AppCard(
      child: Column(
        children: [
          // Functional Currency Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: AppText(S.of(context).baseCurrency),
              subtitle: AppText(
                '${CurrencyUtils.getCurrencySymbol(settings.baseCurrency)} '
                '(${settings.baseCurrency})',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final newCurrency = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CurrencySelectionScreen(
                      initialValue: settings.baseCurrency,
                    ),
                  ),
                );

                if (newCurrency != null &&
                    newCurrency != settings.baseCurrency) {
                  if (!context.mounted) return;
                  // Validation: Check if we can convert Report Currency from New Base
                  // Source: New Base -> Target: Report
                  final isValid = await _validateRateAndBlock(
                    context,
                    newCurrency,
                    settings.reportCurrency,
                  );
                  if (!isValid) return;
                  if (!context.mounted) return;

                  await _handleBaseCurrencyChange(
                    context,
                    settings.baseCurrency,
                    newCurrency,
                  );
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppText(
              S.of(context).baseCurrencyDesc,
              style: AppTypography.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          // Working Capital Limit
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: AppText(
                              S.of(context).availableCapital,
                              style: AppTypography.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildInfoButton(
                            title: S.of(context).availableCapital,
                            func: S.of(context).helpAvailableCapitalFunc,
                            affects: S.of(context).helpAvailableCapitalAffects,
                            example: S.of(context).helpAvailableCapitalEx,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _capitalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    prefixText: '$currencySymbol ',
                    hintText: S.of(context).zeroAmountHint,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.save_rounded,
                        color: AppColors.secondaryDarkTheme,
                      ),
                      onPressed: () {
                        final value =
                            double.tryParse(_capitalController.text) ?? 0;
                        _saveSetting('available_capital', value);
                        _updateState(() => _availableCapital = value);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: AppText(S.of(context).capitalSaved),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AppText(
                  S.of(context).availableCapitalDesc,
                  style: AppTypography.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Validate Capital Toggle
          SwitchListTile(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: AppText(S.of(context).validateCapital)),
                const SizedBox(width: 8),
                _buildInfoButton(
                  title: S.of(context).validateCapital,
                  func: S.of(context).helpValidateCapitalFunc,
                  affects: S.of(context).helpValidateCapitalAffects,
                  example: S.of(context).helpValidateCapitalEx,
                ),
              ],
            ),
            subtitle: AppText(S.of(context).validateCapitalDesc),
            value: _validateCapital,
            onChanged: (v) {
              _updateState(() => _validateCapital = v);
              _saveSetting('validate_capital', v);
            },
          ),
          const Divider(height: 1),
          // Recovery Priority Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppText(
                      S.of(context).recoveryPriority,
                      style: AppTypography.bodyMedium,
                    ),
                    const SizedBox(width: 8),
                    _buildInfoButton(
                      title: S.of(context).recoveryPriority,
                      func: S.of(context).recoveryPriorityDesc,
                      affects: S.of(context).recoveryPriorityAffects,
                      example: S.of(context).recoveryPriorityEx,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: settings.recoveryPriority,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'CAPITAL_FIRST',
                      child: AppText(S.of(context).prioritizeCapital),
                    ),
                    DropdownMenuItem(
                      value: 'INTEREST_FIRST',
                      child: AppText(S.of(context).prioritizeInterest),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _saveSetting('recovery_priority', value);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ];
}
