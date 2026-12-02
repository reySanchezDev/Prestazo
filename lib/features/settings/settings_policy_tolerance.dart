part of 'settings_screen.dart';

extension _SettingsPolicyTolerancePart on _SettingsScreenState {
  List<Widget> _settingsPolicyTolerance() => [
    // DÃƒÆ’Ã‚Â­as de tolerancia con +/- buttons
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  S.of(context).toleranceDays,
                  style: AppTypography.bodyMedium,
                ),
              ),
              InkWell(
                onTap: () {
                  showAppInfoDialog(
                    context,
                    title: S.of(context).toleranceDaysTitle,
                    info: S.of(context).toleranceDaysDescription,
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
            S.of(context).toleranceDaysDesc,
            style: AppTypography.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
    // Counter with +/- buttons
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
            onTap: _moratoriumDays > 0
                ? () {
                    _updateState(() => _moratoriumDays--);
                    _saveSetting('moratorium_days', _moratoriumDays);
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _moratoriumDays > 0
                    ? (Theme.of(context).brightness == Brightness.dark
                              ? AppColors.info
                              : Theme.of(context).colorScheme.primary)
                          .withValues(alpha: 0.1)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(7),
                  bottomLeft: Radius.circular(7),
                ),
              ),
              child: Icon(
                Icons.remove,
                color: _moratoriumDays > 0
                    ? (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.info
                          : Theme.of(context).colorScheme.primary)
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
              '$_moratoriumDays',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Plus button
          InkWell(
            onTap: _moratoriumDays < 30
                ? () {
                    _updateState(() => _moratoriumDays++);
                    _saveSetting('moratorium_days', _moratoriumDays);
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _moratoriumDays < 30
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
                color: _moratoriumDays < 30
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
  ];
}
