part of 'settings_screen.dart';

extension _SettingsPolicyCollectionOrderPart on _SettingsScreenState {
  List<Widget> _settingsPolicyCollectionOrder() => [
    // Collection Plan Days (Planificar cobro)
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  S.of(context).collectionPlanDays,
                  style: AppTypography.bodyMedium,
                ),
              ),
              InkWell(
                onTap: () {
                  showAppInfoDialog(
                    context,
                    title: S.of(context).collectionPlanDaysTitle,
                    info: S.of(context).collectionPlanDaysDescription,
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AppText(
            S.of(context).collectionPlanDaysDesc,
            style: AppTypography.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
    // Counter with +/- buttons for collection plan days
    Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Minus button
          InkWell(
            onTap: _collectionPlanDays > 1
                ? () {
                    _updateState(() => _collectionPlanDays--);
                    _saveSetting('collection_plan_days', _collectionPlanDays);
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _collectionPlanDays > 1
                    ? (Theme.of(context).brightness == Brightness.dark
                              ? AppColors.info
                              : AppColors.primary)
                          .withValues(alpha: 0.1)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(7),
                  bottomLeft: Radius.circular(7),
                ),
              ),
              child: Icon(
                Icons.remove,
                color: _collectionPlanDays > 1
                    ? (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.info
                          : AppColors.primary)
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
          // Value display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Theme.of(context).colorScheme.surface,
            child: AppText(
              '$_collectionPlanDays',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Plus button
          InkWell(
            onTap: _collectionPlanDays < 30
                ? () {
                    _updateState(() => _collectionPlanDays++);
                    _saveSetting('collection_plan_days', _collectionPlanDays);
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _collectionPlanDays < 30
                    ? (Theme.of(context).brightness == Brightness.dark
                              ? AppColors.info
                              : AppColors.primary)
                          .withValues(alpha: 0.1)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(7),
                  bottomRight: Radius.circular(7),
                ),
              ),
              child: Icon(
                Icons.add,
                color: _collectionPlanDays < 30
                    ? (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.info
                          : AppColors.primary)
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    ),
    const Divider(),
    // Payment Order Header with Info
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: AppText(
              S.of(context).paymentOrder,
              style: AppTypography.bodyMedium,
            ),
          ),
          InkWell(
            onTap: () {
              showAppInfoDialog(
                context,
                title: S.of(context).paymentOrderTitle,
                info: S.of(context).paymentOrderDescription,
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    ),
    ListTile(
      title: AppText(
        _paymentOrder == 'INTEREST_FIRST'
            ? S.of(context).paymentOrderInterestFirst
            : S.of(context).paymentOrderCapitalFirst,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: _showPaymentOrderDialog,
    ),
  ];
}
