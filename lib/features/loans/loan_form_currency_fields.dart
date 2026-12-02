part of 'loan_form_screen.dart';

extension _LoanFormCurrencyFields on _LoanFormScreenState {
  Widget _buildCurrencySelector() {
    // Get the currency info dynamically
    final settings = ref.watch(appSettingsProvider).value;
    final baseCurrencyCode = settings?.baseCurrency ?? 'NIO';

    // Use CurrencyInfo for dynamic symbol
    final currencyInfo = CurrencyInfo.fromCode(_selectedCurrencyCode);
    final baseCurrencyInfo = CurrencyInfo.fromCode(baseCurrencyCode);

    // Lock if Plan forbids currency change
    final isLocked =
        _selectedPlan != null && !_selectedPlan!.allowCurrencyChange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              S.of(context).loanCurrencyLabel,
              style: AppTypography.labelMedium,
            ),
            if (isLocked)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    AppText(
                      'Restringido por Plan',
                      style: AppTypography.bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Opacity(
          opacity: isLocked ? 0.7 : 1.0,
          child: AppCard(
            child: ListTile(
              leading: AppText(
                currencyInfo.symbol,
                style: AppTypography.headlineMedium.copyWith(
                  color: isLocked
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              title: AppText('${currencyInfo.name} (${currencyInfo.code})'),
              subtitle: _selectedCurrencyCode != baseCurrencyCode
                  ? AppText(
                      S
                          .of(context)
                          .baseCurrencyLabel(
                            baseCurrencyInfo.symbol,
                            baseCurrencyInfo.code,
                          ),
                      style: AppTypography.bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  : null,
              trailing: isLocked
                  ? const Icon(Icons.lock_outline, size: 20)
                  : const Icon(Icons.chevron_right),
              onTap: isLocked
                  ? null
                  : () async {
                      final result = await context.push<String>(
                        '/settings/currency-selection',
                      );
                      if (result != null && result.isNotEmpty && mounted) {
                        _updateState(() => _selectedCurrencyCode = result);
                        await _loadExchangeRate();
                      }
                    },
            ),
          ),
        ),
      ],
    );
  }
}
