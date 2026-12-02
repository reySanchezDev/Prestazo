part of 'payment_form_screen.dart';

extension _PaymentFormSuccess on _PaymentFormScreenState {
  Future<void> _handleSuccessAndRefresh(
    Payment? createdPayment, {
    required List<PaymentAllocation> allocations,
  }) async {
    if (mounted) {
      // 1. Calculate Receipt Data BEFORE refreshing providers
      // Because refreshing will clear _pendingCycles (moving them to paid)
      String? paymentPeriod;
      String? installmentNumber;
      String? paymentStatus;

      if (createdPayment != null) {
        final paidBillingCycleIds = allocations
            .map((a) => a.billingCycleId)
            .where((id) => id != null)
            .toSet();

        // Use the snapshot of _pendingCycles from BEFORE this payment
        final paidCycles = _pendingCycles
            .where((c) => paidBillingCycleIds.contains(c.billingCycleId))
            .toList();

        if (paidCycles.isNotEmpty) {
          paidCycles.sort(
            (a, b) => a.periodStartDate.compareTo(b.periodStartDate),
          );
          final start = paidCycles.first.periodStartDate;
          final end = paidCycles.last.periodEndDate;
          // Manual formatting dd/MM/yyyy
          String fmt(DateTime d) =>
              '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
          paymentPeriod = '${fmt(start)} - ${fmt(end)}';

          final numbers = paidCycles.map((c) => c.cycleNumber).toList()..sort();
          if (numbers.isNotEmpty) {
            installmentNumber = numbers.length == 1
                ? numbers.first.toString()
                : '${numbers.first} - ${numbers.last}';
          }

          // Calculate Payment Status (Completo vs Parcial)
          var allCompleted = true;
          for (final cycle in paidCycles) {
            final cycleAllocations = allocations.where(
              (a) => a.billingCycleId == cycle.billingCycleId,
            );
            final totalAllocated = cycleAllocations.fold<double>(
              0,
              (sum, a) => sum + a.amount,
            );

            // Use installmentPending if available (Plan), else interestPending (Simple)
            final pending = cycle.installmentPending ?? cycle.interestPending;
            if (totalAllocated < pending - 0.01) {
              allCompleted = false;
              break;
            }
          }
          paymentStatus = allCompleted ? 'Pago Completo' : 'Pago Parcial';
        }
      }

      // Refresh ALL related providers to update UI everywhere
      ref
        ..invalidate(appSettingsProvider) // Force settings refresh
        ..invalidate(cobrarProvider)
        ..invalidate(loansProvider)
        ..invalidate(
          activeLoansByCustomerProvider(_selectedCustomer!.customerId),
        )
        ..invalidate(loansByCustomerProvider(_selectedCustomer!.customerId))
        ..invalidate(allPaymentsProvider)
        // Refresh loan detail and billing cycles for the specific loan
        ..invalidate(loanByIdProvider(_selectedLoan!.loanId))
        ..invalidate(billingCyclesByLoanProvider(_selectedLoan!.loanId))
        ..invalidate(paymentsByLoanProvider(_selectedLoan!.loanId));

      // Refresh dashboard stats
      await ref.read(dashboardProvider.notifier).refresh();

      // Invalidate loan calculation cache to force update on previous screen
      ref.invalidate(loanCalculationProvider);
      if (_selectedLoan != null) {
        ref
          ..invalidate(loanByIdProvider(_selectedLoan!.loanId))
          ..invalidate(pendingBillingCyclesProvider(_selectedLoan!.loanId));

        // CRITICAL: Refresh local _pendingCycles to prevent stale data
        // on consecutive payments within the same session
        await _loadPendingCycles(_selectedLoan!.loanId);
      }

      // TRIGGER AUTO BACKUP
      final backupSettings = ref.read(appSettingsProvider).value;
      if (backupSettings != null && backupSettings.backupOnPayment) {
        unawaited(
          ref
              .read(backupServiceProvider)
              .createBackup(customName: backupSettings.backupCustomName),
        );
      }

      // Check for WhatsApp Auto-Share
      if (createdPayment != null) {
        final settings = await ref
            .read(settingsRepositoryProvider)
            .getSettings();
        if (settings.shareReceiptsWhatsApp) {
          final customer = _selectedCustomer!;
          if (WhatsAppService.isValidNumber(customer.phone) && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: AppText(S.of(context).sendingToWhatsApp)),
            );

            // Use LOAN currency for client-facing documents, not global settings
            FiatCurrency loanCurrency;
            try {
              loanCurrency = FiatCurrency.fromCode(_selectedLoan!.currencyCode);
            } on Exception catch (_) {
              loanCurrency = FiatCurrency.fromCode('NIO');
            }

            // FETCH FRESH LOAN OBJECT to ensure PDF has updated balance
            final locale = Localizations.localeOf(context);
            Loan? updatedLoan;
            try {
              updatedLoan = await ref.read(
                loanByIdProvider(_selectedLoan!.loanId).future,
              );
            } on Exception catch (_) {
              // Ignore error fetching updated loan
            }

            // Fetch next installment date
            final nextCycle = await ref
                .read(billingCycleRepositoryProvider)
                .getCurrentCycle(_selectedLoan!.loanId);
            final nextInstallmentDate = nextCycle?.dueDate;

            if (!mounted) return;
            await WhatsAppService.sharePaymentReceipt(
              payment: createdPayment,
              loan: updatedLoan ?? _selectedLoan!, // Use fresh or fallback
              customer: customer,
              allocations: allocations,
              settings: settings,
              locale: locale,
              currencySymbol: loanCurrency.symbol ?? loanCurrency.code,
              nextInstallmentDate: nextInstallmentDate,
              paymentPeriod: paymentPeriod,
              installmentNumber: installmentNumber,
              paymentStatus: paymentStatus,
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: AppText(S.of(context).noValidWhatsAppNumber),
                backgroundColor: AppColors.warning,
              ),
            );
          }
        }
      }

      if (mounted) {
        // Show success snackbar first
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).paymentSuccess),
            backgroundColor: AppColors.success,
          ),
        );

        // Check if loan is paid off (balance = 0) and show rating dialog
        if (!mounted) return;
        final updatedLoan = await ref.read(
          loanByIdProvider(_selectedLoan!.loanId).future,
        );
        if (updatedLoan != null && updatedLoan.principalBalance <= 0) {
          if (!mounted) return;
          await _showRatingDialog();
        }

        if (mounted) {
          context.pop();
        }
      }
    }
  }
}
