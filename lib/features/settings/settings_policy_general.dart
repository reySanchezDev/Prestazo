part of 'settings_screen.dart';

extension _SettingsPolicyGeneralPart on _SettingsScreenState {
  List<Widget> _settingsPolicyGeneral() => [
    // V32: Financial Policy Configuration
    ListTile(
      leading: Icon(
        Icons.calculate_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: AppText(S.of(context).financialConvention),
      subtitle: AppText(S.of(context).financialConventionSubtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FinancialPolicyScreen()),
      ),
    ),
    const Divider(height: 1),
    SwitchListTile(
      title: AppText(S.of(context).capitalizeInterest),
      subtitle: AppText(S.of(context).capitalizeInterestDesc),
      value: _capitalizeInterest,
      onChanged: (v) {
        _updateState(() => _capitalizeInterest = v);
        _saveSetting('capitalize_unpaid_interest', v ? 1 : 0);
      },
      secondary: InkWell(
        onTap: () {
          showAppInfoDialog(
            context,
            title: S.of(context).capitalizeInterestTitle,
            info: S.of(context).capitalizeInterestDescription,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
    SwitchListTile(
      title: AppText(S.of(context).dailyAccrual),
      subtitle: AppText(S.of(context).dailyAccrualDesc),
      value: _dailyAccrualEnabled,
      onChanged: (v) {
        _updateState(() => _dailyAccrualEnabled = v);
        _saveSetting('daily_accrual_enabled', v ? 1 : 0);
      },
      secondary: InkWell(
        onTap: () {
          showAppInfoDialog(
            context,
            title: S.of(context).dailyAccrualTitle,
            info: S.of(context).dailyAccrualDescription,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
    SwitchListTile(
      title: AppText(S.of(context).allowMultipleLoans),
      subtitle: AppText(
        _allowMultipleLoans
            ? S.of(context).allowMultipleLoansDesc
            : S.of(context).allowMultipleLoansDescDisabled,
        style: AppTypography.bodySmall.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      value: _allowMultipleLoans,
      onChanged: (v) {
        _updateState(() => _allowMultipleLoans = v);
        _saveSetting('allow_multiple_loans', v ? 1 : 0);
      },
      secondary: InkWell(
        onTap: () {
          showAppInfoDialog(
            context,
            title: S.of(context).allowMultipleLoansTitle,
            info: S.of(context).allowMultipleLoansDescription,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
    SwitchListTile(
      title: AppText(S.of(context).shareReceiptsWhatsApp),
      subtitle: AppText(
        S.of(context).shareReceiptsWhatsAppDesc,
        style: AppTypography.bodySmall.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      value: _shareReceiptsWhatsApp,
      onChanged: (v) {
        _updateState(() => _shareReceiptsWhatsApp = v);
        _saveSetting('share_receipts_whatsapp', v ? 1 : 0);
      },
      secondary: InkWell(
        onTap: () {
          showAppInfoDialog(
            context,
            title: S.of(context).whatsappReceiptsTitle,
            info: S.of(context).whatsappReceiptsDescription,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
    SwitchListTile(
      title: AppText(S.of(context).enableCapitalRestriction),
      subtitle: AppText(S.of(context).enableCapitalRestrictionDesc),
      value: _enableCapitalRestriction,
      onChanged: (v) {
        _updateState(() => _enableCapitalRestriction = v);
        _saveSetting('enable_capital_restriction', v ? 1 : 0);
      },
      secondary: InkWell(
        onTap: () {
          showAppInfoDialog(
            context,
            title: S.of(context).capitalRestrictionTitle,
            info: S.of(context).capitalRestrictionDescription,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            Icons.info_outline_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
    if (_enableCapitalRestriction)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).capitalRestrictionDays,
                    style: AppTypography.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    S
                        .of(context)
                        .capitalRestrictionDaysDesc(_capitalRestrictionDays),
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: _capitalRestrictionDays > 1
                        ? () {
                            _updateState(() => _capitalRestrictionDays--);
                            _saveSetting(
                              'capital_restriction_days',
                              _capitalRestrictionDays,
                            );
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _capitalRestrictionDays > 1
                            ? (Theme.of(context).brightness == Brightness.dark
                                      ? AppColors.info
                                      : Theme.of(context).colorScheme.primary)
                                  .withValues(alpha: 0.1)
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(7),
                          bottomLeft: Radius.circular(7),
                        ),
                      ),
                      child: Icon(
                        Icons.remove,
                        color: _capitalRestrictionDays > 1
                            ? (Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.info
                                  : Theme.of(context).colorScheme.primary)
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Theme.of(context).colorScheme.surface,
                    child: AppText(
                      '$_capitalRestrictionDays',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _capitalRestrictionDays < 30
                        ? () {
                            _updateState(() => _capitalRestrictionDays++);
                            _saveSetting(
                              'capital_restriction_days',
                              _capitalRestrictionDays,
                            );
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _capitalRestrictionDays < 30
                            ? (Theme.of(context).brightness == Brightness.dark
                                      ? AppColors.info
                                      : Theme.of(context).colorScheme.primary)
                                  .withValues(alpha: 0.1)
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(7),
                          bottomRight: Radius.circular(7),
                        ),
                      ),
                      child: Icon(
                        Icons.add,
                        color: _capitalRestrictionDays < 30
                            ? (Theme.of(context).brightness == Brightness.dark
                                  ? AppColors.info
                                  : Theme.of(context).colorScheme.primary)
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    const Divider(),
  ];
}
