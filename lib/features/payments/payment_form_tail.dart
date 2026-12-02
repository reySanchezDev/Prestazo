part of 'payment_form_screen.dart';

extension _PaymentFormTail on _PaymentFormScreenState {
  void _handleError(Object e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(S.of(context).genericError('$e')),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  /// Show dialog to rate customer after loan payoff
  Future<void> _showRatingDialog() async {
    if (_selectedCustomer == null) return;

    final categories = await ref.read(customerCategoriesProvider.future);
    if (categories.isEmpty || !mounted) return;

    String? selectedCategoryId;

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: AppText(S.of(context).rateThisCustomer),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(S.of(context).rateCustomerPrompt),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                initialValue: selectedCategoryId,
                decoration: InputDecoration(
                  labelText: S.of(context).customerCategory,
                  border: const OutlineInputBorder(),
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem<String?>(
                        value: cat.categoryId,
                        child: AppText(cat.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setDialogState(() => selectedCategoryId = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: AppText(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'not_now'),
              child: AppText(S.of(context).notNow),
            ),
            FilledButton(
              onPressed: () {
                if (selectedCategoryId == null) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: AppText(S.of(context).mustSelectCategory),
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx, selectedCategoryId);
              },
              child: AppText(S.of(context).rateCustomer),
            ),
          ],
        ),
      ),
    );

    // Handle result
    if (result != null && result != 'cancel' && result != 'not_now') {
      // Update customer category
      final repo = ref.read(customerRepositoryProvider);
      final updatedCustomer = _selectedCustomer!.copyWith(
        categoryId: result,
        updatedAt: DateTime.now(),
      );
      await repo.updateCustomer(updatedCustomer);
      ref.invalidate(customersProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).customerRated),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _showErrorDialog(String title, String message) async {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(title, style: const TextStyle(color: AppColors.danger)),
        content: AppText(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: AppText(S.of(context).understood),
          ),
        ],
      ),
    );
  }

  String get _currencySymbol {
    if (_selectedLoan == null) return CurrencyUtils.getCurrencySymbol('NIO');
    return CurrencyUtils.getCurrencySymbol(_selectedLoan!.currencyCode);
  }

  Widget _buildPaymentCurrencySelector() {
    if (_selectedLoan == null) return const SizedBox.shrink();

    final currentCode = _paymentCurrency ?? _selectedLoan!.currencyCode;
    final fiat = FiatCurrency.maybeFromCode(currentCode);
    final displayText = '${fiat?.name ?? currentCode} ($currentCode)';

    return InkWell(
      onTap: () async {
        final newCode = await Navigator.push<String>(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CurrencySelectionScreen(initialValue: currentCode),
          ),
        );

        if (newCode == null) return;

        _updateState(() => _paymentCurrency = newCode);

        if (newCode != _selectedLoan!.currencyCode) {
          final service = ref.read(currencyServiceProvider);
          if (service.hasValue) {
            try {
              final rate = await service.requireValue.getDisbursementRate(
                _selectedLoan!.currencyCode,
                newCode,
              );

              _updateState(() {
                _officialSellRate = rate;
                _exchangeRateController.text = rate.toStringAsFixed(4);
              });
            } on Exception catch (_) {}
          }
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: S.of(context).paymentCurrency,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.monetization_on_outlined),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: AppText(
          displayText,
          style: AppTypography.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildExchangeRateSection() {
    if (_selectedLoan == null) return const SizedBox.shrink();

    final loanCurrency = _selectedLoan!.currencyCode;
    if (_paymentCurrency == null || _paymentCurrency == loanCurrency) {
      return const SizedBox.shrink();
    }

    return AppCard(
      title: S.of(context).exchangeRateLabel,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: S.of(context).appliedRate,
                  controller: _exchangeRateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => _updateState(() {}), // Trigger recalc
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: S
                    .of(context)
                    .officialRateMessage(
                      _officialSellRate?.toStringAsFixed(4) ?? 'N/A',
                    ),
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildEquivalentCalculation(),
        ],
      ),
    );
  }

  Widget _buildEquivalentCalculation() {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
    final rate = double.tryParse(_exchangeRateController.text) ?? 0;

    if (amount <= 0 || rate <= 0) return const SizedBox.shrink();

    final equivalent = amount * rate;
    // Use LOAN currency symbol since 'equivalent' is in loan currency after conversion
    final loanCurrencyCode = _selectedLoan?.currencyCode ?? 'NIO';
    final symbol =
        FiatCurrency.maybeFromCode(loanCurrencyCode)?.symbol ??
        loanCurrencyCode;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.currency_exchange,
            size: 20,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              S
                  .of(context)
                  .collectFromCustomer('$symbol ${_formatMoney(equivalent)}'),
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
