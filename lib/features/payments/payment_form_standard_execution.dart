part of 'payment_form_screen.dart';

extension _PaymentFormStandardExecution on _PaymentFormScreenState {
  Future<void> _executeStandardPayment(double amount) async {
    _updateState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final paymentId = const Uuid().v4();
      final idempotencyKey = const Uuid().v4();
      final amountMinor = (amount * 100).round();
      final baseCurrency =
          ref.read(appSettingsProvider).value?.baseCurrency ?? 'NIO';
      final loanCurrency = _selectedLoan!.currencyCode;
      final payCurrency = _paymentCurrency ?? loanCurrency;
      final appliedRate =
          (_paymentCurrency != null && _paymentCurrency != loanCurrency)
          ? double.tryParse(_exchangeRateController.text.replaceAll(',', '.'))
          : null;
      var amountLoanMinor = amountMinor;
      var amountBaseMinor = amountMinor;
      var fxProfitMinor = 0;
      var remainingInLoanCurrency = amount; // Default if no conversion
      if (appliedRate != null &&
          appliedRate > 0 &&
          payCurrency != loanCurrency) {
        amountLoanMinor = FxService.convertMinor(
          amountMinor: amountMinor,
          rate: appliedRate,
          fromCurrency: payCurrency,
          toCurrency: loanCurrency,
          baseCurrency: baseCurrency,
        );
        amountBaseMinor = amountLoanMinor; // Assuming base = loan for now
        remainingInLoanCurrency = amountLoanMinor / 100.0;
        if (_officialSellRate != null && _officialSellRate! > 0) {
          final received = amount * appliedRate;
          final cost = amount * _officialSellRate!;
          fxProfitMinor = ((received - cost) * 100).round();
        }
      }
      final payment = Payment(
        paymentId: paymentId,
        loanId: _selectedLoan!.loanId,
        amountPaymentMinor: amountMinor,
        amountBaseMinor: amountBaseMinor,
        amountLoanMinor: amountLoanMinor,
        paymentCurrency: payCurrency,
        loanCurrency: loanCurrency,
        baseCurrency: baseCurrency,
        rateTypeUsed: appliedRate != null ? 'MANUAL' : null,
        rateValueUsed: appliedRate,
        fxProfitBaseMinor: fxProfitMinor,
        fxStatus: appliedRate != null ? 'APPLIED' : 'NONE',
        idempotencyKey: idempotencyKey,
        payloadHash: IdempotencyService.computePayloadHash(
          loanId: _selectedLoan!.loanId,
          isoDate: now.toIso8601String().split('T')[0],
          paymentCurrency: payCurrency,
          amountPaymentMinor: amountMinor,
          rateType: appliedRate != null ? 'MANUAL' : null,
          rateValue: appliedRate,
        ),
        createdAt: now,
        updatedAt: now,
        customerId: _selectedCustomer!.customerId,
        receiptNumber: 'PENDING',
        declaredType: _declaredType,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );
      final allocations = <PaymentAllocation>[];
      var remaining = remainingInLoanCurrency;
      final today = DateTime(now.year, now.month, now.day);
      final activePendingCycles = _pendingCycles
          .where(
            (c) =>
                c.status != 'PAID' &&
                (c.installmentPending ?? c.interestPending) > 0.01,
          )
          .toList();
      final overdueCycles = activePendingCycles
          .where((c) => c.dueDate.isBefore(today))
          .toList();
      final currentCycles = activePendingCycles
          .where((c) => !c.dueDate.isBefore(today))
          .toList();
      double totalOwed = 0;
      if (_declaredType == 'INTEREST') {
        totalOwed = overdueCycles.fold(0, (sum, c) => sum + c.interestPending);
      } else if (_declaredType == 'CANCEL') {
        totalOwed = overdueCycles.fold(0, (sum, c) => sum + c.interestPending);
        if (_dailyAccrualEnabled && _calculatedPartialInterest > 0) {
          totalOwed += _calculatedPartialInterest;
        } else {
          totalOwed += currentCycles.fold(
            0.0,
            (sum, c) => sum + c.interestPending,
          );
        }
        totalOwed += _selectedLoan!.principalBalance;
      } else {
        totalOwed = overdueCycles.fold(0, (sum, c) => sum + c.interestPending);
        totalOwed += currentCycles.fold(
          0.0,
          (sum, c) => sum + c.interestPending,
        );
        totalOwed += _selectedLoan!.principalBalance;
      }
      final effectiveRemaining = remaining > totalOwed ? totalOwed : remaining;
      final fxExcess = remaining > totalOwed ? remaining - totalOwed : 0.0;
      remaining = effectiveRemaining;
      final isLevelInstallment =
          _selectedLoan!.planId != null &&
          (_selectedLoan!.distributeCapitalAndInterest ?? false);
      if (isLevelInstallment) {
        final sortedCycles = [...overdueCycles, ...currentCycles]
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        for (final cycle in sortedCycles) {
          if (remaining <= 0) break;
          final interestPending = cycle.interestPending;
          if (interestPending > 0 && remaining > 0) {
            final toApply = remaining >= interestPending
                ? interestPending
                : remaining;
            if (toApply >= 0.01) {
              allocations.add(
                PaymentAllocation(
                  allocationId: const Uuid().v4(),
                  paymentId: paymentId,
                  loanId: _selectedLoan!.loanId,
                  allocationType: 'INTEREST',
                  amountLoanMinor: (toApply * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: now,
                ),
              );
              remaining -= toApply;
            }
          }
          final installmentPending =
              cycle.installmentPending ?? interestPending;
          var principalPortion = (installmentPending - interestPending).clamp(
            0.0,
            double.infinity,
          );
          if (principalPortion <= 0 && (cycle.principalPortion ?? 0) > 0) {
            principalPortion = cycle.principalPortion!;
          }
          if (principalPortion > 0 && remaining > 0) {
            final toApply = remaining >= principalPortion
                ? principalPortion
                : remaining;
            if (toApply >= 0.01) {
              allocations.add(
                PaymentAllocation(
                  allocationId: const Uuid().v4(),
                  paymentId: paymentId,
                  loanId: _selectedLoan!.loanId,
                  allocationType: 'PRINCIPAL',
                  amountLoanMinor: (toApply * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: now,
                ),
              );
              remaining -= toApply;
            }
          }
        }
      } else {
        for (final cycle in overdueCycles) {
          if (remaining <= 0) break;
          final toApply = remaining >= cycle.interestPending
              ? cycle.interestPending
              : remaining;
          if (toApply >= 0.01) {
            allocations.add(
              PaymentAllocation(
                allocationId: const Uuid().v4(),
                paymentId: paymentId,
                loanId: _selectedLoan!.loanId,
                allocationType: 'INTEREST',
                amountLoanMinor: (toApply * 100).round(),
                billingCycleId: cycle.billingCycleId,
                createdAt: now,
              ),
            );
            remaining -= toApply;
          }
        }
        if (_declaredType != 'CANCEL' || !_dailyAccrualEnabled) {
          for (final cycle in currentCycles) {
            if (remaining <= 0) break;
            final toApply = remaining >= cycle.interestPending
                ? cycle.interestPending
                : remaining;
            if (toApply >= 0.01) {
              allocations.add(
                PaymentAllocation(
                  allocationId: const Uuid().v4(),
                  paymentId: paymentId,
                  loanId: _selectedLoan!.loanId,
                  allocationType: 'INTEREST',
                  amountLoanMinor: (toApply * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: now,
                ),
              );
              remaining -= toApply;
            }
          }
        }
        if (_dailyAccrualEnabled &&
            _calculatedPartialInterest > 0 &&
            remaining > 0 &&
            _declaredType == 'CANCEL') {
          final partialToApply = remaining >= _calculatedPartialInterest
              ? _calculatedPartialInterest
              : remaining;
          if (partialToApply >= 0.01) {
            allocations.add(
              PaymentAllocation(
                allocationId: const Uuid().v4(),
                paymentId: paymentId,
                loanId: _selectedLoan!.loanId,
                allocationType: 'INTEREST',
                amountLoanMinor: (partialToApply * 100).round(),
                createdAt: now,
              ),
            );
            remaining -= partialToApply;
          }
        }
        if (_declaredType != 'INTEREST' && remaining >= 0.01) {
          final toPrincipal = remaining > _selectedLoan!.principalBalance
              ? _selectedLoan!.principalBalance
              : remaining;
          if (toPrincipal >= 0.01) {
            allocations.add(
              PaymentAllocation(
                allocationId: const Uuid().v4(),
                paymentId: paymentId,
                loanId: _selectedLoan!.loanId,
                allocationType: 'PRINCIPAL',
                amountLoanMinor: (toPrincipal * 100).round(),
                createdAt: now,
              ),
            );
          }
        }
      }
      final paymentWithUnapplied = fxExcess > 0
          ? payment.copyWith(unappliedMinor: (fxExcess * 100).round())
          : payment;
      final createdPayment = await ref
          .read(paymentsProvider.notifier)
          .registerPayment(paymentWithUnapplied, allocations);
      await _handleSuccessAndRefresh(createdPayment, allocations: allocations);
    } on Exception catch (e) {
      _handleError(e);
    } finally {
      if (mounted) _updateState(() => _isLoading = false);
    }
  }
}
