part of 'payment_form_screen.dart';

extension _PaymentFormLifecycle on _PaymentFormScreenState {
  Future<void> _loadOfficialRate() async {
    // Determine target currencies (assuming USD/NIO pair usually)
    // In a real generic app, we'd check Loan Currency vs System Currency.
    // Here we assume if Loan is USD, we might check NIO rate.
    // Safe default: Fetch USD->NIO Sell Rate from service
    // Here we assume if Loan is USD, we might check NIO rate.
    // Safe default: Fetch USD->NIO Sell Rate from service
    try {
      // Logic placeholder for future rate fetching
    } on Exception catch (_) {}
  }

  Future<void> _loadSettings() async {
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    if (mounted) {
      _updateState(() {
        _dailyAccrualEnabled = settings.dailyAccrualEnabled;
        _enableCapitalRestriction = settings.enableCapitalRestriction;
        _capitalRestrictionDays = settings.capitalRestrictionDays;
      });
    }
  }

  Future<void> _initializeFromParams() async {
    if (widget.customerId != null) {
      final customer = await ref.read(
        customerByIdProvider(widget.customerId!).future,
      );
      if (customer != null && mounted) {
        _updateState(() => _selectedCustomer = customer);
        await _loadLoansForCustomer(customer.customerId);

        if (widget.loanId != null && _selectedLoan == null) {
          final loan = await ref.read(loanByIdProvider(widget.loanId!).future);
          if (loan != null && mounted) {
            _updateState(() => _selectedLoan = loan);
            await _loadPendingCycles(loan.loanId);
          }
        }
      }
    }
  }

  Future<void> _loadLoansForCustomer(String customerId) async {
    _updateState(() => _isLoadingLoans = true);
    try {
      final loans = await ref.read(
        activeLoansByCustomerProvider(customerId).future,
      );
      if (loans.length == 1) {
        _updateState(() => _selectedLoan = loans.first);
        await _loadPendingCycles(loans.first.loanId);
      }
    } finally {
      if (mounted) _updateState(() => _isLoadingLoans = false);
    }
  }

  Future<void> _loadPendingCycles(String loanId) async {
    // First, generate any missing cycles up to current date
    // This ensures that overdue cycles are created automatically
    final loanRepo = ref.read(loanRepositoryProvider);
    final loan = await loanRepo.getLoanById(loanId);
    if (loan != null && mounted) {
      try {
        final cycleService = ref.read(billingCycleServiceProvider);

        await cycleService.generateMissingCycles(loan);
      } on Exception catch (_) {
        // Log error suppressed for production
      }
    }

    // Now load all pending cycles (including newly generated ones)
    final repo = ref.read(billingCycleRepositoryProvider);
    final cycles = await repo.getPendingCyclesByLoan(loanId);

    // FETCH ACTIVE CYCLE REGARDLESS OF STATUS (for capital restriction check)
    // Even if the current cycle is PAID (interest paid), we need it to validate
    // the capital payment date restriction.
    final activeCycle = await repo.getActiveCycle(loanId, DateTime.now());

    final finalCycles = List<BillingCycle>.from(cycles);
    if (activeCycle != null) {
      // Check if active cycle is already in the list
      final exists = finalCycles.any(
        (c) => c.billingCycleId == activeCycle.billingCycleId,
      );
      if (!exists) {
        finalCycles
          ..add(activeCycle)
          // Sort by due date again to keep order
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      }
    }

    if (mounted) {
      _updateState(() => _pendingCycles = finalCycles);
      _recalculateDebt();

      // AUTO-FILL AMOUNT FOR PLANS (Level Installment)
      double suggestedAmount = 0;
      final hasPlan = _selectedLoan?.planId != null;

      if (hasPlan) {
        // Smart Suggestion: Sum of Overdue + First Pending Cycle
        // Filter cycles with actual pending amount > 0
        final pendingCyclesWithAmount = finalCycles
            .where(
              (c) =>
                  c.status != 'PAID' &&
                  (c.installmentPending ?? c.installmentExpected ?? 0) > 0.01,
            )
            .toList();

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        var addedFirstPending = false;

        for (final c in pendingCyclesWithAmount) {
          final amount = c.installmentPending ?? c.installmentExpected ?? 0;
          final isOverdue = c.status == 'OVERDUE' || c.dueDate.isBefore(today);

          // Always add overdue cycles
          if (isOverdue) {
            suggestedAmount += amount;
          }
          // Add the first non-overdue cycle (current/next due) and stop
          else if (!addedFirstPending) {
            suggestedAmount += amount;
            addedFirstPending = true;
            break;
          }
        }
      }

      if (suggestedAmount > 0) {
        _amountController.text = _formatMoney(suggestedAmount);
        // Optionally suggest 'MIXED' type or ensure it relies on standard distribution
      }

      _calculateAllocation();
    }
  }

  /// Recalculate total debt considering partial interest if enabled
  /// Uses centralized InterestCalculationService
  void _recalculateDebt() {
    if (_selectedLoan == null) {
      _updateState(() {
        _calculatedTotalDebt = 0;

        _calculatedPartialInterest = 0;
      });
      return;
    }

    // Use centralized service for interest calculation
    final result = InterestCalculationService.instance.calculateTotalDebt(
      loan: _selectedLoan!,
      pendingCycles: _pendingCycles,
      paymentDate: _paymentDate,
      paymentType: _declaredType,
      dailyAccrualEnabled: _dailyAccrualEnabled,
    );

    _updateState(() {
      _calculatedPartialInterest = result.proportionalInterest;
      _calculatedTotalDebt = result.totalDebt;
    });
  }

  double _convertAmountIfNeeded(double amountInLoanCurrency) {
    if (_selectedLoan == null) return amountInLoanCurrency;
    final loanCurrency = _selectedLoan!.currencyCode;
    final paymentCurrency = _paymentCurrency ?? loanCurrency;

    if (loanCurrency == paymentCurrency) return amountInLoanCurrency;

    // Rate convention: 1 paymentCurrency = rate loanCurrency
    // Example: rate=37 means 1 USD = 37 NIO
    // To convert FROM loanCurrency TO paymentCurrency: DIVIDE
    // Example: 1000 NIO / 37 = 27.03 USD
    final rate = double.tryParse(_exchangeRateController.text);
    if (rate != null && rate > 0) {
      return amountInLoanCurrency / rate;
    }

    return amountInLoanCurrency;
  }

  /// Calculate how payment amount is distributed
  /// Uses CENTRALIZED InterestCalculationService for business logic
  void _calculateAllocation() {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

    // Safety clear if invalid
    if (amount <= 0 || _selectedLoan == null) {
      _updateState(() {
        _toOverdueInterest = 0;
        _toCurrentInterest = 0;
        _toPrincipal = 0;
      });
      return;
    }

    // Load Recovery Priority from settings
    final settings = ref.read(appSettingsProvider).value;
    final recoveryPriority = settings?.recoveryPriority ?? 'CAPITAL_FIRST';

    // Apply conversion if needed using centralized FxService
    // Fix: Handle comma as decimal separator
    final rateRaw = _exchangeRateController.text.replaceAll(',', '.');
    final rate = double.tryParse(rateRaw);
    final loanCurrency = _selectedLoan!.currencyCode;
    final paymentCurrency = _paymentCurrency ?? loanCurrency;
    final baseCurrency = settings?.baseCurrency ?? 'NIO';

    var effectiveAmount = amount;
    if (loanCurrency != paymentCurrency && rate != null && rate > 0) {
      final amountMinor = (amount * 100).round();
      final convertedMinor = FxService.convertMinor(
        amountMinor: amountMinor,
        rate: rate,
        fromCurrency: paymentCurrency,
        toCurrency: loanCurrency,
        baseCurrency: baseCurrency,
      );
      effectiveAmount = convertedMinor / 100.0;
    }

    // Call CENTRALIZED Service
    // This returns a PaymentDistribution object with exact amounts
    final distribution = InterestCalculationService.instance
        .calculatePaymentAllocation(
          loan: _selectedLoan!,
          paymentAmount: effectiveAmount,
          pendingCycles: _pendingCycles,
          paymentType: _declaredType,
          dailyAccrualEnabled: _dailyAccrualEnabled,
          paymentDate: _paymentDate,
          recoveryPriority: recoveryPriority,
        );

    _updateState(() {
      _toOverdueInterest = distribution.toOverdueInterest;
      _toCurrentInterest = distribution.toCurrentInterest;
      _toPrincipal = distribution.toPrincipal;
    });
  }
}
