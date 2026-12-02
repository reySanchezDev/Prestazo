part of 'interest_calculation_service.dart';

/// Debt calculation operations extracted from the central interest service.
mixin InterestDebtCalculation {
  /// Calculate total debt for a loan based on payment type and settings.
  InterestCalculationResult calculateTotalDebt({
    required Loan loan,
    required List<BillingCycle> pendingCycles,
    required DateTime paymentDate,
    required String paymentType,
    required bool dailyAccrualEnabled,
  }) {
    final paymentDateOnly = DateTime(
      paymentDate.year,
      paymentDate.month,
      paymentDate.day,
    );

    if (loan.principalBalance < 1 || !loan.isActive) {
      return LoanCalculationResult(
        overdueCycles: [],
        currentCycle: null,
        overdueInterest: 0,
        currentCycleInterest: 0,
        proportionalInterest: 0,
        partialDays: 0,
        totalPendingInterest: 0,
        principalBalance: loan.principalBalance,
      );
    }

    final overdueCycles = <BillingCycle>[];
    BillingCycle? currentCycle;
    for (final cycle in pendingCycles) {
      final dueDate = DateTime(
        cycle.dueDate.year,
        cycle.dueDate.month,
        cycle.dueDate.day,
      );
      if (dueDate.isBefore(paymentDateOnly)) {
        overdueCycles.add(cycle);
      } else if (currentCycle == null ||
          cycle.periodStartDate.isBefore(currentCycle.periodStartDate)) {
        currentCycle = cycle;
      }
    }

    final overdueInterest = overdueCycles.fold<double>(
      0,
      (sum, cycle) => sum + cycle.interestPending,
    );
    double currentCycleInterest = 0;
    double partialInterest = 0;
    var partialDays = 0;

    if (currentCycle != null) {
      final cycleStart = DateTime(
        currentCycle.periodStartDate.year,
        currentCycle.periodStartDate.month,
        currentCycle.periodStartDate.day,
      );
      if (paymentType == 'CANCEL') {
        var accrualStart = cycleStart;
        if (dailyAccrualEnabled &&
            overdueCycles.isNotEmpty &&
            loan.loanProrationRule != 'EXACT_DAYS') {
          final latestDueDate = overdueCycles
              .map((cycle) => cycle.dueDate)
              .reduce((a, b) => a.isAfter(b) ? a : b);
          accrualStart = DateTime(
            latestDueDate.year,
            latestDueDate.month,
            latestDueDate.day,
          );
        }
        partialDays = paymentDateOnly.difference(accrualStart).inDays;
        if (partialDays < 1) partialDays = 1;
        final daysPerMonth = loan.loanDaysPerMonth ?? 30;
        final useExactDays =
            loan.loanProrationRule == 'EXACT_DAYS' ||
            (dailyAccrualEnabled &&
                overdueCycles.isNotEmpty &&
                loan.loanProrationRule != 'EXACT_DAYS');
        if (useExactDays) {
          final monthlyInterest =
              loan.principalBalance * (loan.monthlyInterestRate / 100);
          partialInterest = monthlyInterest * partialDays / daysPerMonth;
        } else {
          final cycleEnd = DateTime(
            currentCycle.periodEndDate.year,
            currentCycle.periodEndDate.month,
            currentCycle.periodEndDate.day,
          );
          final cycleLengthDays = cycleEnd.difference(cycleStart).inDays;
          final effectiveCycleLength = cycleLengthDays > 0
              ? cycleLengthDays
              : daysPerMonth;
          partialInterest =
              currentCycle.interestExpected *
              partialDays /
              effectiveCycleLength;
        }
        currentCycleInterest = _roundMoney(partialInterest);
      } else if (paymentType == 'INTEREST') {
        currentCycleInterest = 0;
      } else if (paymentType == 'MIXED') {
        final isLevelInstallment =
            loan.planId != null && (loan.distributeCapitalAndInterest ?? false);
        currentCycleInterest = isLevelInstallment
            ? currentCycle.interestPending
            : 0;
      }
    }

    double? totalOverrideAmount;
    if (paymentType == 'CANCEL' &&
        loan.planId != null &&
        pendingCycles.isNotEmpty) {
      totalOverrideAmount = pendingCycles.fold<double>(
        0,
        (sum, cycle) => sum + (cycle.installmentPending ?? 0),
      );
    }

    final totalPendingInterestRaw = overdueInterest + currentCycleInterest;
    final totalPendingInterest = totalOverrideAmount != null
        ? totalOverrideAmount - loan.principalBalance
        : totalPendingInterestRaw;
    final finalPendingInterest = totalPendingInterest < 0
        ? 0.0
        : totalPendingInterest;

    return LoanCalculationResult(
      overdueCycles: overdueCycles,
      currentCycle: currentCycle,
      overdueInterest: _roundMoney(overdueInterest),
      currentCycleInterest: _roundMoney(currentCycleInterest),
      proportionalInterest: _roundMoney(partialInterest),
      partialDays: partialDays,
      totalPendingInterest: _roundMoney(finalPendingInterest),
      principalBalance: loan.principalBalance,
    );
  }

  double _roundMoney(double value) => (value * 100).round() / 100;
}
