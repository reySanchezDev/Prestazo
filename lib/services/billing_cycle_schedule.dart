part of 'billing_cycle_service.dart';

/// Initial schedule and cycle construction operations.
mixin BillingCycleSchedule {
  BillingCycleRepository get _cycleRepo;
  CustomerRepository get _customerRepo;
  PaymentPlanRepository get _planRepo;

  /// Generate initial schedule for a new loan
  Future<void> generateInitialSchedule(Loan loan) async {
    // Determine number of cycles to generate
    var cyclesToGenerate = 1;

    // If it's a planned loan (Plan ID exists + Total Installments > 0)
    // We generate the full schedule
    if (loan.planId != null && (loan.planInstallmentsTotal ?? 0) > 0) {
      cyclesToGenerate = loan.planInstallmentsTotal!;
    }

    final frequency = loan.billingFrequency;
    // PRIORITY: Use paymentFrequencyDays from DB
    final cycleDays =
        loan.paymentFrequencyDays ??
        switch (frequency) {
          'WEEKLY' => 7,
          'DAILY' => 1,
          'BIWEEKLY' => 15,
          'ANNUALLY' => 365,
          _ => 30, // MONTHLY
        };

    // Calculate start/end dates for each cycle
    // Cycle 1 starts on Disbursement Date
    var nextStart = loan.disbursementDate;
    final now = DateTime.now();

    final cycles = <BillingCycle>[];

    // START FIX: V30 Fallback for Plan Data
    // If loan snapshot says distribute is FALSE (or null), but it IS a plan loan,
    // verify against the actual Plan in DB to be safe (handling snapshot failures).
    var effectiveDistribute = loan.distributeCapitalAndInterest ?? false;

    // V33: Also get termValue and termUnit from plan for correct interest calculation
    double? planTermMonths;

    if (loan.planId != null) {
      final plan = await _planRepo.getById(loan.planId!);
      if (plan != null) {
        if (!effectiveDistribute) {
          effectiveDistribute = plan.distributeCapitalAndInterest;
        }
        // V33: Calculate term in months from plan's termValue and termUnit
        // termUnit can be: Months, Weeks, Days
        final termValue = plan.termValue;
        final termUnit = plan.termUnit.toLowerCase();
        if (termUnit.contains('month') || termUnit == 'meses') {
          planTermMonths = termValue.toDouble();
        } else if (termUnit.contains('week') || termUnit == 'semanas') {
          planTermMonths = termValue * 7 / 30.0;
        } else if (termUnit.contains('day') || termUnit == 'dÃ­as') {
          planTermMonths = termValue / 30.0;
        } else {
          // Default: assume months
          planTermMonths = termValue.toDouble();
        }
      }
    }
    // END FIX

    // Calculate Totals for Level Installment Adjustment (Rounding)
    double? baseInstallment;
    double? basePrincipal;
    double? baseInterest;
    final totalPrincipal = loan.principalOriginal;
    double totalInterest = 0;

    // Accumulators
    double accumInstallment = 0;
    double accumPrincipal = 0;
    // double accumInterest = 0;

    // Define precision for use in calculations and loop
    final precision = CurrencyUtils.getCurrencyPrecision(loan.currencyCode);

    if (effectiveDistribute &&
        loan.planInstallmentsTotal != null &&
        loan.planInstallmentsTotal! > 0) {
      final n = loan.planInstallmentsTotal!;
      final r = loan.monthlyInterestRate;

      // V33: Use planTermMonths from plan if available, otherwise calculate
      double equivalentMonths;
      if (planTermMonths != null) {
        // USE PLAN'S TERM (CORRECT)
        equivalentMonths = planTermMonths;
      } else if (cycleDays >= 28 && cycleDays <= 31) {
        // Monthly frequency = number of cycles equals months
        equivalentMonths = n.toDouble();
      } else {
        // Fallback: calculate from days (legacy behavior)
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
      // Note: baseInterest might not be exactly TotalInterest / N due to derivation,
      // but Installment = Principal + Interest holds.
    }

    for (var i = 1; i <= cyclesToGenerate; i++) {
      // End date = Start + Duration - 1
      final nextEnd = nextStart.add(Duration(days: cycleDays - 1));

      // Determine overrides for Level Installment
      double overrideInst = 0;
      double overridePrin = 0;
      double overrideInt = 0;

      if (effectiveDistribute && baseInstallment != null) {
        if (i < cyclesToGenerate) {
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
        // accumInterest += overrideInt;
      }

      final cycle = _createCycle(
        loan: loan,
        customer:
            await _customerRepo.getCustomerById(loan.customerId) ??
            Customer(
              customerId: 'unknown',
              fullName: 'Unknown',
              billingFrequency: 'MONTHLY',
              createdAt: now,
              updatedAt: now,
            ), // Fallback if customer missing (rare)
        cycleNumber: i,
        startDate: nextStart,
        endDate: nextEnd,
        cycleDurationDays: cycleDays,
        overrideDistributeCapital: effectiveDistribute,
        overrideInstallmentAmount: overrideInst,
        overridePrincipalPortion: overridePrin,
        overrideInterestAmount: overrideInt,
      );

      cycles.add(cycle);

      // Next start = End + 1
      nextStart = nextEnd.add(const Duration(days: 1));
    }

    if (cycles.isNotEmpty) {
      await _cycleRepo.insertBillingCycles(cycles);
    }
  }

  /// Create a new billing cycle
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
  }) {
    final now = DateTime.now();
    final frequency = loan.billingFrequency;

    // Calculate expected interest
    double interestExpected;
    double? installmentExpected;
    double? principalPortion;

    // RULE: If Loan has a Payment Plan AND "Distribute Capital & Interest" is TRUE
    // Use Level Installment (Flat Interest)
    // "Cuota Nivelada" logic: (Principal + TotalInterest) / N

    // Use override if provided (from generatingInitialSchedule), otherwise use loan snapshot
    final distribute =
        overrideDistributeCapital ??
        (loan.distributeCapitalAndInterest ?? false);

    final useLevelInstallment =
        loan.planId != null &&
        (loan.planInstallmentsTotal ?? 0) > 0 &&
        distribute;

    if (useLevelInstallment) {
      final n = loan.planInstallmentsTotal ?? 0;
      final r = loan.monthlyInterestRate; // e.g. 10.0

      // Calculate Equivalent Months
      // If frequency is Monthly (approx 30 days), equivalent months = N
      // Otherwise, calc based on total days (N * duration) / 30
      double equivalentMonths;
      if (cycleDurationDays >= 28 && cycleDurationDays <= 31) {
        equivalentMonths = n.toDouble();
      } else {
        final totalDays = n * cycleDurationDays;
        final daysPerMonth = loan.loanDaysPerMonth ?? 30;
        equivalentMonths = totalDays / daysPerMonth;
      }

      final precision = CurrencyUtils.getCurrencyPrecision(loan.currencyCode);
      final factor = pow(10, precision);

      // Check for overrides (Banking Rounding Adjustment)
      if (overrideInstallmentAmount != null) {
        installmentExpected = overrideInstallmentAmount;
        principalPortion = overridePrincipalPortion ?? 0;
        interestExpected = overrideInterestAmount ?? 0;
      } else {
        // STANDARD CALCULATION (If no override or logic failed)

        // Total Interest = P * r * t
        final totalInterest =
            loan.principalOriginal * (r / 100) * equivalentMonths;

        // Per Installment (Unrounded first)
        final monthlyInterest = totalInterest / n;
        final monthlyPrincipal = loan.principalOriginal / n;

        // Round components using dynamic precision
        interestExpected =
            (monthlyInterest * factor).round() / factor.toDouble();
        principalPortion =
            (monthlyPrincipal * factor).round() / factor.toDouble();

        // Installment is sum of rounded parts
        installmentExpected = interestExpected + principalPortion;
      }
    } else {
      // STANDARD LOGIC (Interest on Unpaid Balance / Simple Interest for period)
      interestExpected = loan.calculateInterestForDays(cycleDurationDays);
      principalPortion = 0;
      installmentExpected = interestExpected;
    }

    return BillingCycle(
      billingCycleId: '${loan.loanId}_cycle_$cycleNumber',
      loanId: loan.loanId,
      cycleNumber: cycleNumber,
      frequency: frequency,
      periodStartDate: startDate,
      periodEndDate: endDate,
      dueDate: endDate, // Due on last day of cycle
      interestExpected: interestExpected,
      interestPending: interestExpected,
      createdAt: now,
      updatedAt: now,
      // V29: Plan fields
      installmentExpected: installmentExpected,
      installmentPending: installmentExpected,
      principalPortion: principalPortion,
    );
  }
}
