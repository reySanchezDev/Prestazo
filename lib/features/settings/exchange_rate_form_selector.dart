part of 'exchange_rate_form_screen.dart';

// The extension is part of the same State library and preserves the original
// State implementation while keeping the screen below the file-size limit.

extension _ExchangeRateCurrencySelector on _ExchangeRateFormScreenState {
  Widget _buildCurrencySelector({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: AppText(label, style: AppTypography.bodySmall),
      subtitle: AppText(
        value,
        style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_sourceCurrency == _targetCurrency) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).differentCurrenciesRequired),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    _updateState(() => _isSaving = true);

    try {
      final buyRate = double.parse(_buyController.text);
      final sellRate = double.parse(_sellController.text);
      final repo = ref.read(exchangeRateRepositoryProvider);

      if (_existingRate != null) {
        // Update
        await repo.updateRate(
          _existingRate!.copyWith(
            sourceCurrency: _sourceCurrency,
            targetCurrency: _targetCurrency,
            date: _selectedDate,
            buyRate: buyRate,
            sellRate: sellRate,
          ),
        );
      } else {
        // Create
        if (_applyToWholeMonth) {
          await repo.createMonthlyRates(
            sourceCurrency: _sourceCurrency,
            targetCurrency: _targetCurrency,
            date: _selectedDate,
            buyRate: buyRate,
            sellRate: sellRate,
          );
        } else {
          // Check duplication for single day
          final exists = await repo.rateExistsForDate(
            _sourceCurrency,
            _targetCurrency,
            _selectedDate,
          );

          if (exists) {
            if (!mounted) return;
            throw Exception(S.of(context).rateAlreadyExists);
          }

          await repo.createRate(
            sourceCurrency: _sourceCurrency,
            targetCurrency: _targetCurrency,
            date: _selectedDate,
            buyRate: buyRate,
            sellRate: sellRate,
          );
        }
      }

      if (mounted) {
        context.pop(true); // Return success
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) _updateState(() => _isSaving = false);
    }
  }
}
