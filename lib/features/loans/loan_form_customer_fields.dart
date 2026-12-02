part of 'loan_form_screen.dart';

extension _LoanFormCustomerFields on _LoanFormScreenState {
  Widget _buildCustomerInfo() {
    if (_customer == null) {
      return const AppCard(child: Center(child: CircularProgressIndicator()));
    }

    final displayName = _customer!.alias ?? _customer!.fullName;

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color:
                  (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.infoDark
                          : Theme.of(context).colorScheme.primary)
                      .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: AppText(
                displayName[0].toUpperCase(),
                style: AppTypography.headlineSmall.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.infoDark
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(displayName, style: AppTypography.titleMedium),
                if (_customer!.alias != null)
                  AppText(_customer!.fullName, style: AppTypography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRateInfo() {
    final principal =
        double.tryParse(_principalController.text.replaceAll(',', '')) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;

    if (principal <= 0 || rate <= 0 || _selectedFrequency == null) {
      return const SizedBox.shrink();
    }

    // Calculate interest for the selected frequency interval
    // Monthly Rate (20%) -> Daily Rate (20% / daysPerMonth) -> Frequency Rate (Daily * Interval)
    // Formula: Principal * (MonthlyRate / 100 / daysPerMonth * Interval)
    final policy = ref.watch(activePolicyProvider).value;
    final daysPerMonth =
        policy?.daysPerMonth ?? 30; // Prioriza polÃ­tica, cae a 30
    final dailyInterest = principal * (rate / 100) / daysPerMonth;
    final periodInterest = dailyInterest * _selectedFrequency!.daysInterval;

    final frequencyLabel = _selectedFrequency!.name;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppText(
                  '${S.of(context).interest} $frequencyLabel: ',
                  style: AppTypography.bodySmall,
                ),
                DefaultTextStyle(
                  style: AppTypography.titleSmall.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.infoDark
                        : Theme.of(context).colorScheme.primary,
                  ),
                  child: MoneyDisplay(amount: periodInterest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
