part of 'payment_service.dart';

/// Algoritmo de asignaciÃ³n de pagos y sus dependencias de dominio.
extension PaymentServiceAllocations on PaymentService {
  /// Calculate suggested allocations for a payment amount
  ///
  /// Uses the interest calculation service to determine how to
  /// distribute the payment between interest and principal
  Future<List<PaymentAllocation>> calculateAllocations({
    required Loan loan,
    required double paymentAmount,
    required String paymentId,
    required DateTime paymentDate,
    required String paymentType,
    bool dailyAccrualEnabled = false,
  }) async {
    final allocations = <PaymentAllocation>[];

    // Get pending billing cycles
    final pendingCycles = await _billingCycleRepository.getPendingCyclesByLoan(
      loan.loanId,
    );

    // Calculate debt using centralized service
    final calculation = _interestService.calculateTotalDebt(
      loan: loan,
      pendingCycles: pendingCycles,
      paymentDate: paymentDate,
      paymentType: paymentType,
      dailyAccrualEnabled: dailyAccrualEnabled,
    );

    // --- ROBUSTNESS: Corrective Context for Legacy/Migrated Loans ---
    // If the Loan has a Plan ID, but the 'distributeCapitalAndInterest' snapshot is missing or false
    // (typical for loans created before V30 fix or migrated incorrectly),
    // we MUST fetch the original Plan to know the intended behavior.
    var robustDistribute = loan.distributeCapitalAndInterest ?? false;

    if (!robustDistribute &&
        loan.planId != null &&
        _paymentPlanRepository != null) {
      try {
        final plan = await _paymentPlanRepository.getById(loan.planId!);
        if (plan != null && plan.distributeCapitalAndInterest) {
          robustDistribute = true;
        }
      } on Exception catch (_) {
        // Fail silently if repo fails, fall back to snapshot
      }
    }
    // ----------------------------------------------------------------

    var remaining = paymentAmount;

    // Allocate to billing cycles (oldest first)
    if (remaining > 0) {
      final sortedCycles = pendingCycles.toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

      for (final cycle in sortedCycles) {
        if (remaining <= 0) break;

        // --- LEVEL INSTALLMENT DETECTION ---
        // A cycle is Level Installment if:
        //   1) It has installmentExpected > 0 (new data), OR
        //   2) The Loan Plan dictates distributeCapitalAndInterest = true (robustDistribute)
        final isLevelInstallment =
            (cycle.installmentExpected ?? 0) > 0 ||
            (loan.planId != null && robustDistribute);

        final interestPending = cycle.interestPending;

        // --- CASE 1: LEVEL INSTALLMENT (CUOTA NIVELADA) ---
        // Pay the FULL installment for this cycle (Interest + Principal) BEFORE moving to the next.
        if (isLevelInstallment) {
          // Calculate amounts needed for this cycle
          // installmentPending includes both Interest and Principal for the cycle
          final installmentPending =
              cycle.installmentPending ?? interestPending;

          // Principal portion = Installment - Interest
          var principalNeeded = (installmentPending - interestPending).clamp(
            0.0,
            double.infinity,
          );

          // Fallback: If principalNeeded is 0 but we know it's Level Installment, use cycle.principalPortion
          if (principalNeeded <= 0 && (cycle.principalPortion ?? 0) > 0) {
            principalNeeded = cycle.principalPortion!;
          }

          // Step 1: Pay Interest for this cycle
          if (interestPending > 0 && remaining > 0) {
            final interestToAllocate = remaining.clamp(0.0, interestPending);
            if (interestToAllocate > 0) {
              allocations.add(
                PaymentAllocation(
                  allocationId: '${paymentId}_INT_${cycle.billingCycleId}',
                  paymentId: paymentId,
                  loanId: loan.loanId,
                  allocationType: 'INTEREST',
                  amountLoanMinor: (interestToAllocate * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: DateTime.now(),
                ),
              );
              remaining -= interestToAllocate;
            }
          }

          // Step 2: Pay Principal for this cycle (Level Installment portion)
          if (principalNeeded > 0 && remaining > 0) {
            final principalToAllocate = remaining.clamp(0.0, principalNeeded);
            if (principalToAllocate > 0) {
              allocations.add(
                PaymentAllocation(
                  allocationId: '${paymentId}_PRIN_${cycle.billingCycleId}',
                  paymentId: paymentId,
                  loanId: loan.loanId,
                  allocationType: 'PRINCIPAL',
                  amountLoanMinor: (principalToAllocate * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: DateTime.now(),
                ),
              );
              remaining -= principalToAllocate;
            }
          }

          // NOTE: For Level Installment, we do NOT move to the next cycle
          // until this cycle's installment is fully paid.
          // However, if there's remaining money after paying this cycle's full installment,
          // the loop will naturally continue to the next cycle.
        } else {
          // --- CASE 2: TRADITIONAL LOAN (Solo Intereses) ---
          // Only pay Interest for this cycle. Principal is paid separately later.
          if (interestPending > 0) {
            final interestToAllocate = remaining.clamp(0.0, interestPending);
            if (interestToAllocate > 0) {
              allocations.add(
                PaymentAllocation(
                  allocationId: '${paymentId}_INT_${cycle.billingCycleId}',
                  paymentId: paymentId,
                  loanId: loan.loanId,
                  allocationType: 'INTEREST',
                  amountLoanMinor: (interestToAllocate * 100).round(),
                  billingCycleId: cycle.billingCycleId,
                  createdAt: DateTime.now(),
                ),
              );
              remaining -= interestToAllocate;
            }
          }
        }
      }
    }

    // Then, allocate to proportional/current interest if any
    if (calculation.proportionalInterest > 0 && remaining > 0) {
      final currentCycle = pendingCycles
          .where((c) => c.dueDate.isAfter(paymentDate))
          .toList();

      if (currentCycle.isNotEmpty) {
        final interestToAllocate = remaining.clamp(
          0.0,
          calculation.proportionalInterest,
        );
        if (interestToAllocate > 0) {
          allocations.add(
            PaymentAllocation(
              allocationId: '${paymentId}_INT_PROP',
              paymentId: paymentId,
              loanId: loan.loanId,
              allocationType: 'INTEREST',
              amountLoanMinor: (interestToAllocate * 100).round(),
              billingCycleId: currentCycle.first.billingCycleId,
              createdAt: DateTime.now(),
            ),
          );
          remaining -= interestToAllocate;
        }
      }
    }

    // Finally, allocate remaining to principal
    if (remaining > 0) {
      final principalToAllocate = remaining.clamp(0.0, loan.principalBalance);
      if (principalToAllocate > 0) {
        allocations.add(
          PaymentAllocation(
            allocationId: '${paymentId}_PRINCIPAL',
            paymentId: paymentId,
            loanId: loan.loanId,
            allocationType: 'PRINCIPAL',
            amountLoanMinor: (principalToAllocate * 100).round(),
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    return allocations;
  }
}
