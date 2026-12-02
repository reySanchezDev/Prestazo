part of 'billing_cycle_service.dart';

/// Missing-cycle generation and overdue status operations.
mixin BillingCycleGeneration {
  BillingCycleRepository get _cycleRepo;
  CustomerRepository get _customerRepo;

  BillingCycle _createCycle({
    required Loan loan,
    required Customer customer,
    required int cycleNumber,
    required DateTime startDate,
    required DateTime endDate,
    required int cycleDurationDays,
    bool? overrideDistributeCapital,
    double? overrideInstallmentAmount,
    double? overridePrincipalPortion,
    double? overrideInterestAmount,
  });

  /// Generate all missing cycles for a loan up to the current date (or specific reference date)
  Future<List<BillingCycle>> generateMissingCycles(
    Loan loan, {
    DateTime? referenceDate,
  }) async {
    if (loan.status == 'CLOSED') return [];

    // Get customer for other data (not frequency anymore)
    final customer = await _customerRepo.getCustomerById(loan.customerId);
    if (customer == null) return [];

    // Get existing cycles
    final existingCycles = await _cycleRepo.getBillingCyclesByLoan(loan.loanId);

    // Determine frequency from LOAN
    // PRIORITY: Use paymentFrequencyDays from DB
    // Fallback for legacy: Map standard strings to days
    final cycleDays =
        loan.paymentFrequencyDays ??
        switch (loan.billingFrequency) {
          'WEEKLY' => 7,
          'DAILY' => 1,
          'BIWEEKLY' => 15,
          'ANNUALLY' => 365,
          _ => 30, // MONTHLY default
        };

    DateTime nextStart;
    int nextCycleNumber;

    if (existingCycles.isEmpty) {
      nextStart = loan.disbursementDate;
      nextCycleNumber = 1;
    } else {
      // Sort by cycle number descending
      existingCycles.sort((a, b) => b.cycleNumber.compareTo(a.cycleNumber));
      final lastCycle = existingCycles.first;

      // Next cycle starts day after last cycle ends
      nextStart = lastCycle.periodEndDate.add(const Duration(days: 1));
      nextCycleNumber = lastCycle.cycleNumber + 1;
    }

    // Use reference date if provided, otherwise now.
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final generatedCycles = <BillingCycle>[];

    // Logic:
    // If Plan Loan: Generate until we reach planInstallmentsTotal
    // If Manual Loan: Generate until nextStart is in future ("Lazy Generation")
    final isPlanLoan =
        loan.planId != null && (loan.planInstallmentsTotal ?? 0) > 0;
    final maxPlanCycles = loan.planInstallmentsTotal ?? 0;

    // Rounding Logic Variables (Same as generateInitialSchedule)
    double? baseInstallment;
    double? basePrincipal;
    double? baseInterest;
    final totalPrincipal = loan.principalOriginal;
    double totalInterest = 0;

    // Accumulators (Must be initialized with sums from EXISTING cycles if partial update,
    // but regenerateFutureCycles deletes ALL relevant cycles usually.
    // For safety, if existingCycles is not empty, we should sum them?
    // regenerateFutureCycles logic: deletes "future" cycles (no payment).
    // If we have PAID cycles, they remain in 'existingCycles'. We must account for them!)

    double accumInstallment = 0;
    double accumPrincipal = 0;

    if (isPlanLoan) {
      final n = maxPlanCycles;
      final r = loan.monthlyInterestRate;
      final precision = CurrencyUtils.getCurrencyPrecision(loan.currencyCode);

      // We need to verify if distribute is enabled
      // We can check loan.distributeCapitalAndInterest directly as confirmed in previous fix
      // But let's be safe and check plan if needed (omitted for brevity, loan snapshot usually correct due to V30)
      final effectiveDistribute = loan.distributeCapitalAndInterest ?? false;

      if (effectiveDistribute) {
        // Calculate Equivalent Months
        double equivalentMonths;
        if (cycleDays >= 28 && cycleDays <= 31) {
          equivalentMonths = n.toDouble();
        } else {
          final totalDays = n * cycleDays;
          final daysPerMonth = loan.loanDaysPerMonth ?? 30;
          equivalentMonths = totalDays / daysPerMonth;
        }

        totalInterest = _roundMoney(
          totalPrincipal * (r / 100) * equivalentMonths,
          precision: precision,
        );
        final totalDebt = totalPrincipal + totalInterest;

        baseInstallment = _roundMoney(totalDebt / n, precision: precision);
        basePrincipal = _roundMoney(totalPrincipal / n, precision: precision);
        baseInterest = _roundMoney(
          baseInstallment - basePrincipal,
          precision: precision,
        );

        // If there are existing cycles (e.g. Paid ones), we must add them to accumulators
        for (final c in existingCycles) {
          accumInstallment += c.installmentExpected ?? 0;
          accumPrincipal += c.principalPortion ?? 0;
        }
      }
    }

    while (true) {
      // Break conditions
      if (isPlanLoan) {
        if (nextCycleNumber > maxPlanCycles) break;
      } else {
        // Lazy Generation for non-plan loans
        if (nextStart.isAfter(today)) break;
      }

      final nextEnd = nextStart.add(Duration(days: cycleDays - 1));

      // Determine overrides for Level Installment (Banking Rounding)
      double overrideInst = 0;
      double overridePrin = 0;
      double overrideInt = 0;

      if (baseInstallment != null) {
        final precision = CurrencyUtils.getCurrencyPrecision(loan.currencyCode);
        if (nextCycleNumber < maxPlanCycles) {
          overrideInst = baseInstallment;
          overridePrin = basePrincipal!;
          overrideInt = baseInterest!;
        } else {
          // Last Cycle: Adjust for rounding
          overrideInst = _roundMoney(
            (totalPrincipal + totalInterest) - accumInstallment,
            precision: precision,
          );
          overridePrin = _roundMoney(
            totalPrincipal - accumPrincipal,
            precision: precision,
          );
          overrideInt = _roundMoney(
            overrideInst - overridePrin,
            precision: precision,
          );
        }

        accumInstallment += overrideInst;
        accumPrincipal += overridePrin;
      }

      final cycle = _createCycle(
        loan: loan,
        customer: customer,
        cycleNumber: nextCycleNumber,
        startDate: nextStart,
        endDate: nextEnd,
        cycleDurationDays: cycleDays,
        overrideInstallmentAmount: overrideInst,
        overridePrincipalPortion: overridePrin,
        overrideInterestAmount: overrideInt,
        // Pass distribute override to ensure _createCycle takes the values
        overrideDistributeCapital: baseInstallment != null ? true : null,
      );

      await _cycleRepo.insertBillingCycles([cycle]);
      generatedCycles.add(cycle);

      nextStart = nextEnd.add(const Duration(days: 1));
      nextCycleNumber++;

      if (generatedCycles.length > 200) break; // Safety fuse
    }
    // Update overdue status for old cycles immediately
    if (generatedCycles.isNotEmpty || existingCycles.isNotEmpty) {
      await _updateOverdueStatus(loan.loanId, referenceDate: referenceDate);
    }

    return generatedCycles;
  }

  /// Regenerate future cycles for a loan.
  /// DELETES all cycles that have no payments (interestPaid == 0) and are not closed.
  /// Then regenerates cycles from the loan start date.
  /// This is used when loan terms (capital, rate, disbursement date) are edited.
  Future<void> regenerateFutureCycles(Loan loan) async {
    // 1. Get all cycles
    final allCycles = await _cycleRepo.getBillingCyclesByLoan(loan.loanId);

    // 2. Identify cycles safe to delete (no payments made)
    final cyclesToDelete = allCycles.where((c) {
      // Keep PAID, PARTIAL, CAPITALIZED
      // Delete PENDING, OVERDUE if interestPaid is 0
      final hasPayments = c.interestPaid > 0;
      final isClosed = c.status == 'PAID' || c.status == 'CAPITALIZED';
      return !hasPayments && !isClosed;
    }).toList();

    // 3. Delete them
    for (final cycle in cyclesToDelete) {
      await _cycleRepo.deleteBillingCycle(cycle.billingCycleId);
    }

    // 4. Regenerate
    // logic inside generateMissingCycles handles skipping existing cycles (PAID ones)
    // because it checks existingCycles and starts from the last one.
    // However, if we deleted ALL cycles, it starts from loan.disbursementDate.
    // This is exactly what we want.
    await generateMissingCycles(loan);
  }

  /// Update cycle statuses to OVERDUE if past due date
  Future<void> _updateOverdueStatus(
    String loanId, {
    DateTime? referenceDate,
  }) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final cycles = await _cycleRepo.getPendingCyclesByLoan(loanId);

    for (final cycle in cycles) {
      final dueDate = DateTime(
        cycle.dueDate.year,
        cycle.dueDate.month,
        cycle.dueDate.day,
      );

      // If due date is strictly before today, it is overdue.
      if (dueDate.isBefore(today) &&
          cycle.status == 'PENDING' &&
          cycle.interestPending > 0) {
        final updated = cycle.copyWith(status: 'OVERDUE', updatedAt: now);
        await _cycleRepo.updateBillingCycle(updated);
      }
    }
  }
}
