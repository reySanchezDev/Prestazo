part of 'loan_form_screen.dart';

extension _LoanFormRateFields on _LoanFormScreenState {
  Widget _buildExchangeRateField() {
    final settings = ref.watch(appSettingsProvider).value;
    final baseCurrency = settings?.baseCurrency ?? 'NIO';
    final allowManual = settings?.allowManualExchangeRate ?? false;

    // If currencies match, strictly show 1.0 (or hide logic, but here we show field disabled)
    final isSameCurrency = _selectedCurrencyCode == baseCurrency;
    final canEdit = allowManual && !isSameCurrency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          S.of(context).appliedExchangeRate,
          style: AppTypography.labelMedium,
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.currency_exchange,
                  color: _isLoadingRate
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : AppColors.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppText(
                            '1 $_selectedCurrencyCode = ',
                            style: AppTypography.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: TextFormField(
                                controller: _exchangeRateController,
                                enabled: canEdit,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d*'),
                                  ),
                                ],
                                style: AppTypography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: canEdit
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.onSurface,
                                ),
                                decoration: InputDecoration(
                                  suffixText: baseCurrency,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  border: canEdit
                                      ? const OutlineInputBorder()
                                      : InputBorder.none,
                                  isDense: true,
                                ),
                                onChanged: (value) {
                                  final newRate = double.tryParse(value);
                                  if (newRate != null) {
                                    _updateState(() {
                                      _appliedExchangeRate = newRate;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (_isLoadingRate)
                        AppText(
                          'Cargando tasa...',
                          style: AppTypography.bodySmall.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        )
                      else if (canEdit)
                        AppText(
                          'Puede editar la tasa manualmente',
                          style: AppTypography.bodySmall.copyWith(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.infoDark
                                : AppColors.info,
                          ),
                        )
                      else
                        AppText(
                          'Tasa del dÃ­a aplicada al prÃ©stamo',
                          style: AppTypography.bodySmall.copyWith(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_isLoadingRate) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          S.of(context).billingFrequency,
          style: AppTypography.labelMedium,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final result = await Navigator.of(context).push<PaymentFrequency>(
              MaterialPageRoute(
                builder: (context) => const PaymentFrequencySelectionScreen(),
              ),
            );

            if (result != null && mounted) {
              _updateState(() {
                _selectedFrequency = result;
              });
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        _selectedFrequency?.name ??
                            S.of(context).selectFrequency,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _selectedFrequency == null
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (_selectedFrequency != null)
                        AppText(
                          '${_selectedFrequency!.daysInterval} ${S.of(context).daysInterval.toLowerCase()}',
                          style: AppTypography.bodySmall,
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _applyPlan(PaymentPlan plan) async {
    _updateState(() => _selectedPlan = plan);

    // 1. Currency
    if (plan.currencyCode != _selectedCurrencyCode) {
      if (!plan.allowCurrencyChange) {
        _updateState(() => _selectedCurrencyCode = plan.currencyCode);
        await _loadExchangeRate();
      } else {
        // Optional: Ask user or just switch? For now switch but allow edit.
        _updateState(() => _selectedCurrencyCode = plan.currencyCode);
        await _loadExchangeRate();
      }
    }

    // 2. Frequency
    // We need to match the Plan's frequency ID with the available frequencies
    // The Plan stores frequencyId and daysInterval.
    try {
      final frequencies = await ref.read(
        activePaymentFrequenciesProvider.future,
      );
      // Try to find by ID first
      var match = frequencies
          .where((f) => f.id == plan.paymentFrequencyId)
          .firstOrNull;

      // Fallback: match by daysInterval if ID not found (e.g. legacy/custom)
      match ??= frequencies
          .where((f) => f.daysInterval == plan.paymentFrequencyDays)
          .firstOrNull;

      if (match != null && mounted) {
        _updateState(() => _selectedFrequency = match);
      }
    } on Exception catch (_) {
      // Ignore error loading frequencies
    }

    // 3. Rate
    // Plan has monthlyInterestRate.
    if (mounted) {
      _updateState(() {
        _rateController.text = plan.monthlyInterestRate.toStringAsFixed(2);
      });
    }

    // 4. Calculate End Date (if Term is provided in plan)
    // We assume the user inputs the Principal, then we calculate details?
    // Wait, the plan has a Term (Value + Unit).
    // So if I select a plan validation, does it enforce the term?
    // YES. We should probably calculate the date immediately if we can.
    _calculatePlanEndDate(plan);
  }

  void _calculatePlanEndDate(PaymentPlan plan) {
    if (plan.termValue > 0) {
      final days = LoanCalculator.calculateTermInDays(
        plan.termValue,
        plan.termUnit,
      );
      final endDate = LoanCalculator.calculateEndDate(_disbursementDate, days);
      _updateState(() {
        _endDate = endDate;
      });
    }
  }
}
