part of 'financial_policy_screen.dart';

/// Preview and save controls for the financial policy form.
extension _FinancialPolicyPreview on _FinancialPolicyScreenState {
  List<Widget> _buildPolicyPreview(
    BuildContext context,
    ThemeData theme,
    S l10n,
    String currencySymbol,
  ) => <Widget>[
    // Live Preview
    Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calculate,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                AppText(
                  l10n.previewCalculation,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            AppText(
              '${l10n.capital}: $currencySymbol '
              '${CurrencyUtils.formatAmount(_previewPrincipal, currencyCode: currencySymbol)}',
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
            AppText(
              '${l10n.monthlyRate}: $_previewRate%',
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
            AppText(
              '${l10n.days}: $_previewDays',
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 12),
            AppText(
              '${l10n.dailyRate}: ${(_previewRate / _daysPerMonth).toStringAsFixed(4)}%',
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            AppText(
              '${l10n.calculatedInterest}: $currencySymbol '
              '${CurrencyUtils.formatAmount(_previewInterest, currencyCode: currencySymbol)}',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 24),

    // SAVE BUTTON - Prominent at bottom
    SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isSaving ? null : _savePolicy,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        icon: _isSaving
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.onPrimary,
                ),
              )
            : const Icon(Icons.save),
        label: AppText(
          _isSaving
              ? S.of(context).saveActionProgress
              : S.of(context).saveConfiguration,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    ),
    const SizedBox(height: 32),
  ];
}
