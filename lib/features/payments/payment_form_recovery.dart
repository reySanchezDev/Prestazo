part of 'payment_form_screen.dart';

extension _PaymentFormRecovery on _PaymentFormScreenState {
  Future<void> _submitRecovery(double amount, S l10n) async {
    if (_declaredType == 'RECOVERY') {
      // 1. First Warning: Close without interest?
      final initialConfirmation = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: AppText(S.of(context).recoverLoan),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber,
                size: 48,
                color: AppColors.danger,
              ),
              const SizedBox(height: 16),
              AppText(
                S
                    .of(context)
                    .recoverLoanDescription(
                      _currencySymbol,
                      _formatMoney(amount),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: AppText(S.of(context).cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              child: AppText(S.of(context).approveRecovery),
            ),
          ],
        ),
      );

      if (initialConfirmation != true) return;

      // 2. Second Dialog: Restriction & Reason
      var restrictCustomer = false;
      final reasonController =
          TextEditingController(); // Local controller for dialog

      if (!mounted) return;
      final secondConfirmation = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            title: AppText(S.of(context).finalizeRecovery),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(S.of(context).recoveryNotePrompt),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    hintText: S.of(context).recoveryReasonHint,
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: restrictCustomer,
                      onChanged: (val) {
                        setStateDialog(() => restrictCustomer = val ?? false);
                      },
                    ),
                    Expanded(
                      child: AppText(
                        S.of(context).markRestricted,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: AppText(S.of(context).cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: AppText(S.of(context).finalizeRecovery),
              ),
            ],
          ),
        ),
      );

      if (secondConfirmation != true) return;

      // 3. EXECUTE RECOVERY (Dynamic Allocation)
      _updateState(() => _isLoading = true);
      try {
        final now = DateTime.now();
        final paymentId = const Uuid().v4();
        final idempotencyKey = const Uuid().v4();

        // Calculate amounts (Loan vs Base)
        final amountMinor = (amount * 100).round();
        final settingsValue = ref.read(appSettingsProvider).value;
        final baseCurrency = settingsValue?.baseCurrency ?? 'NIO';
        final loanCurrency = _selectedLoan!.currencyCode;
        final payCurrency = _paymentCurrency ?? loanCurrency;

        final appliedRate =
            (_paymentCurrency != null && _paymentCurrency != loanCurrency)
            ? double.tryParse(_exchangeRateController.text.replaceAll(',', '.'))
            : null;

        var amountLoanMinor = amountMinor;
        var amountBaseMinor =
            amountMinor; // Approx if conversion not applied yet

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
          amountBaseMinor = amountLoanMinor;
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
          rateValueUsed: appliedRate,
          rateTypeUsed: appliedRate != null ? 'MANUAL' : null,
          idempotencyKey: idempotencyKey,
          payloadHash: IdempotencyService.computePayloadHash(
            loanId: _selectedLoan!.loanId,
            isoDate: now.toIso8601String().split('T')[0],
            paymentCurrency: payCurrency,
            amountPaymentMinor: amountMinor,
            rateType: null,
            rateValue: null,
          ),
          createdAt: now,
          updatedAt: now,
          customerId: _selectedCustomer!.customerId,
          receiptNumber: 'PENDING',
          declaredType: 'RECOVERY',
          notes: reasonController.text.isNotEmpty
              ? reasonController.text
              : l10n.recoveryOfCapital,
        );

        // CREATE ALLOCATIONS dynamically based on _calculateAllocation results
        final allocations = <PaymentAllocation>[];

        void addAllocation(String type, double val, {String? cycleId}) {
          if (val >= 0.01) {
            allocations.add(
              PaymentAllocation(
                allocationId: const Uuid().v4(),
                paymentId: paymentId,
                loanId: _selectedLoan!.loanId,
                allocationType: type,
                amountLoanMinor: (val * 100).round(),
                billingCycleId: cycleId,
                createdAt: now,
              ),
            );
          }
        }

        // 1. Overdue Interest
        var remainingForRecovery = _toOverdueInterest;
        for (final cycle in _pendingCycles.where((c) => c.isOverdue)) {
          if (remainingForRecovery <= 0) break;
          final toPay = remainingForRecovery >= cycle.interestPending
              ? cycle.interestPending
              : remainingForRecovery;
          addAllocation('INTEREST', toPay, cycleId: cycle.billingCycleId);
          remainingForRecovery -= toPay;
        }

        // 2. Current Interest
        remainingForRecovery = _toCurrentInterest;
        if (remainingForRecovery > 0) {
          final currentCycle = _pendingCycles.firstWhere(
            (c) => !c.isOverdue && c.status != 'PAID',
            orElse: () => _pendingCycles.last,
          );
          addAllocation(
            'INTEREST',
            remainingForRecovery,
            cycleId: currentCycle.billingCycleId,
          );
        }

        // 3. Principal (Generic)
        addAllocation('PRINCIPAL', _toPrincipal);

        final createdPayment = await ref
            .read(paymentRepositoryProvider)
            .registerRecoveryPayment(
              payment: payment,
              allocations: allocations,
              restrictCustomer: restrictCustomer,
              restrictionReason: restrictCustomer
                  ? reasonController.text
                  : null,
            );

        // Success & Refresh
        await _handleSuccessAndRefresh(
          createdPayment,
          allocations: allocations,
        );
      } on Exception catch (e) {
        _handleError(e);
      } finally {
        if (mounted) _updateState(() => _isLoading = false);
      }
      return;
    }
  }
}
