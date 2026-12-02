part of 'loan_form_screen.dart';

extension _LoanFormAsyncMethods on _LoanFormScreenState {
  Future<void> _loadDefaultFrequency() async {
    // Optional: Load default frequency (e.g. Monthly)
    try {
      final frequencies = await ref.read(
        activePaymentFrequenciesProvider.future,
      );
      if (frequencies.isNotEmpty && mounted) {
        final monthly = frequencies.where((f) => f.id == 'MONTHLY').firstOrNull;
        _updateState(() {
          _selectedFrequency = monthly ?? frequencies.first;
        });
      }
    } on Exception catch (_) {
      // Ignore error, user will select manually
    }
  }

  void _initializeCurrency() {
    final settings = ref.read(appSettingsProvider).value;
    // EMERGENCY FIX: Default to Base Currency (not USD)
    _selectedCurrencyCode = settings?.baseCurrency ?? 'NIO';
    // No need to load exchange rate if defaulting to base
  }

  /// Load exchange rate from CurrencyService when currency is not base currency
  /// EMERGENCY FIX: Use TODAY's rate ONLY, block if not found
  Future<void> _loadExchangeRate() async {
    final settings = ref.read(appSettingsProvider).value;
    final baseCurrency = settings?.baseCurrency ?? 'NIO';

    // Only load rate if loan currency differs from base currency
    if (_selectedCurrencyCode == baseCurrency) {
      _updateState(() {
        _appliedExchangeRate = null;
        _exchangeRateController.clear();
        _isLoadingRate = false;
      });
      return;
    }

    _updateState(() => _isLoadingRate = true);

    try {
      final currencyService = await ref.read(currencyServiceProvider.future);
      // STRICT: Check for TODAY's rate only
      final hasTodayRate = await currencyService.hasTodayRate(
        _selectedCurrencyCode,
        baseCurrency,
      );

      if (!hasTodayRate) {
        // No TODAY rate - show blocking dialog
        if (mounted) {
          _updateState(() {
            _appliedExchangeRate = null;
            _exchangeRateController.clear();
            _isLoadingRate = false;
          });
          _showNoRateDialog();
        }
        return;
      }

      // Get the rate
      final rate = await currencyService.getRate(
        _selectedCurrencyCode,
        baseCurrency,
        type: settings?.disbursementRateType ?? 'SELL',
      );

      if (mounted) {
        _updateState(() {
          _appliedExchangeRate = rate;
          _exchangeRateController.text = rate.toStringAsFixed(4);
          _isLoadingRate = false;
        });
      }
    } on Exception catch (_) {
      if (mounted) {
        _updateState(() {
          _appliedExchangeRate = null;
          _exchangeRateController.clear();
          _isLoadingRate = false;
        });
        _showNoRateDialog();
      }
    }
  }

  /// Show dialog when no TODAY's rate exists
  void _showNoRateDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: AppText(S.of(context).warning),
        content: AppText(S.of(context).noExchangeRateToday),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Reset to base currency
              final settings = ref.read(appSettingsProvider).value;
              _updateState(() {
                _selectedCurrencyCode = settings?.baseCurrency ?? 'NIO';
              });
            },
            child: AppText(S.of(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              // Navigate to exchange rates screen
              context.push('/settings/exchange-rates');
            },
            child: AppText(S.of(context).goToExchangeRates),
          ),
        ],
      ),
    );
  }

  Future<void> _loadCustomer() async {
    try {
      final repo = ref.read(customerRepositoryProvider);
      final customer = await repo.getCustomerById(widget.customerId);
      if (customer != null && mounted) {
        _updateState(() => _customer = customer);

        // CHECK RESTRICTION
        if (customer.isRestricted) {
          // Show dialog after build
          // ignore: unawaited_futures
          Future.microtask(() async {
            if (mounted) await _showRestrictionDialog(customer);
          });
        }
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText('${S.of(context).errorLoadCustomer}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _showRestrictionDialog(Customer customer) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.block, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: AppText(
                S.of(context).restrictedCustomerTitle,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              S.of(context).restrictedCustomerWarning,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            AppText(S.of(context).reasonLabel),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.3),
                ),
              ),
              child: AppText(
                customer.restrictionReason ?? S.of(context).noReasonSpecified,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 16),
            AppText(S.of(context).continueAnywayPrompt),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context); // Go back to previous screen
            },
            child: AppText(S.of(context).cancelReturn),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: AppText(S.of(context).ignoreAndContinue),
          ),
        ],
      ),
    );
  }
}
