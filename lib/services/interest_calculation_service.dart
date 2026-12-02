/// Interest Calculation Service.
///
/// Centralized service for all interest calculations in the app.
/// This service handles:
/// - Monthly and biweekly interest calculation
/// - Partial interest (days mora) calculation
/// - Total debt calculation based on payment type
/// - Cycle interest calculations
library;

import 'package:prestamos_app/data/models/billing_cycle.dart';
import 'package:prestamos_app/data/models/loan.dart';

part 'interest_debt_calculation.dart';

/// CENTRALIZED Loan Calculation Result
///
/// This class is the SINGLE SOURCE OF TRUTH for all loan calculations.
/// All UI components, validation, and reports MUST use this.
/// Resultado centralizado de los cÃ¡lculos de un prÃ©stamo.
/// Esta clase es la Ãºnica fuente de verdad para todos los cÃ¡lculos.
class LoanCalculationResult {
  /// Crea una instancia de [LoanCalculationResult].
  const LoanCalculationResult({
    required this.overdueCycles,
    required this.currentCycle,
    required this.overdueInterest,
    required this.currentCycleInterest,
    required this.proportionalInterest,
    required this.partialDays,
    required this.totalPendingInterest,
    required this.principalBalance,
  });

  /// List of overdue cycles (due date < today)
  final List<BillingCycle> overdueCycles;

  /// Current running cycle (due date >= today), if any
  final BillingCycle? currentCycle;

  /// Interest from overdue cycles (ALWAYS charged in full)
  final double overdueInterest;

  /// Interest from current cycle (varies by payment type)
  final double currentCycleInterest;

  /// Proportional interest for days elapsed in current cycle (CANCEL only)
  final double proportionalInterest;

  /// Number of overdue cycles
  int get overdueCyclesCount => overdueCycles.length;

  /// Days elapsed in current cycle (for proportional)
  final int partialDays;

  /// Total pending interest (overdue + current as applicable)
  final double totalPendingInterest;

  /// Principal balance
  final double principalBalance;

  /// Total debt (principal + totalPendingInterest)
  double get totalDebt => principalBalance + totalPendingInterest;

  @override
  String toString() =>
      'LoanCalculationResult('
      'overdueInterest: $overdueInterest, '
      'currentCycleInterest: $currentCycleInterest, '
      'proportionalInterest: $proportionalInterest, '
      'totalPendingInterest: $totalPendingInterest, '
      'totalDebt: $totalDebt, '
      'partialDays: $partialDays, '
      'overdueCyclesCount: $overdueCyclesCount)';
}

/// Alias for backward compatibility
typedef InterestCalculationResult = LoanCalculationResult;

/// Result of payment allocation calculation
/// Resultado de la distribuciÃ³n de un pago.
class PaymentDistribution {
  /// Crea una instancia de [PaymentDistribution].
  const PaymentDistribution({
    required this.toOverdueInterest,
    required this.toCurrentInterest,
    required this.toPrincipal,
    required this.remainingAmount,
  });

  /// Monto destinado a cubrir intereses moratorios.
  final double toOverdueInterest;

  /// Monto destinado a cubrir intereses corrientes.
  final double toCurrentInterest;

  /// Monto destinado a cubrir el capital.
  final double toPrincipal;

  /// Monto sobrante despuÃ©s de la distribuciÃ³n.
  final double remainingAmount;
}

/// Servicio centralizado para cÃ¡lculos de intereses.
class InterestCalculationService with InterestDebtCalculation {
  InterestCalculationService._();

  /// Instancia Ãºnica (singleton) de [InterestCalculationService].
  static final InterestCalculationService instance =
      InterestCalculationService._();

  // ============================================================
  // STATIC HELPER METHODS - Can be called without instance
  // ============================================================

  /// Calculate total overdue interest from a list of billing cycles.
  /// ONLY includes cycles where due_date < today.
  /// This is the SINGLE SOURCE OF TRUTH for pending interest calculations.
  static double calculateOverdueInterest(List<BillingCycle> cycles) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final result = cycles
        .where((c) => c.dueDate.isBefore(todayOnly))
        .fold<double>(0, (sum, c) => sum + c.interestPending);
    return (result * 100).round() / 100; // Round to 2 decimals
  }

  /// Get only overdue cycles from a list (due_date < today).
  static List<BillingCycle> getOverdueCycles(List<BillingCycle> cycles) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    return cycles.where((c) => c.dueDate.isBefore(todayOnly)).toList();
  }

  /// Get count of overdue cycles
  static int getOverdueCyclesCount(List<BillingCycle> cycles) {
    return getOverdueCycles(cycles).length;
  }

  /// Check if any cycle is overdue
  static bool hasOverdueCycles(List<BillingCycle> cycles) {
    return getOverdueCyclesCount(cycles) > 0;
  }

  /// Calculate days since oldest overdue cycle
  static int getDaysOverdue(List<BillingCycle> cycles) {
    final overdue = getOverdueCycles(cycles);
    if (overdue.isEmpty) return 0;

    // Sort by due date ascending to get oldest
    overdue.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final oldestDueDate = overdue.first.dueDate;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    return todayOnly.difference(oldestDueDate).inDays;
  }

  // ============================================================
  // INSTANCE METHODS
  // ============================================================

  /// Calculate how a payment amount should be allocated
  /// Centralizes the business rules: Overdue > Current > Principal
  /// Calculate how a payment amount should be allocated
  /// Centralizes the business rules: Overdue > Current > Principal
  PaymentDistribution calculatePaymentAllocation({
    required Loan loan,
    required double paymentAmount,
    required List<BillingCycle> pendingCycles,
    required String paymentType, // CANCEL, INTEREST, MIXED, PRINCIPAL, RECOVERY
    required bool dailyAccrualEnabled,
    DateTime? paymentDate,
    String recoveryPriority = 'CAPITAL_FIRST',
  }) {
    // 1. Calculate debt state first
    final debtCalc = calculateTotalDebt(
      loan: loan,
      pendingCycles: pendingCycles,
      paymentDate: paymentDate ?? DateTime.now(),
      paymentType: paymentType,
      dailyAccrualEnabled: dailyAccrualEnabled,
    );

    var remaining = paymentAmount;
    double toOverdue = 0;
    double toCurrent = 0;
    double toPrincipal = 0;

    // Logic Branch: Capital First or Interest First?
    // Capital First applies ONLY if Type is RECOVERY AND user configured CAPITAL_FIRST.
    final prioritizeCapital =
        paymentType == 'RECOVERY' && recoveryPriority == 'CAPITAL_FIRST';

    // A. Capital First Allocation (Step 1 of 2)
    if (prioritizeCapital && remaining > 0) {
      final maxPrincipal = loan.principalBalance;
      toPrincipal = remaining > maxPrincipal ? maxPrincipal : remaining;
      remaining -= toPrincipal;
    }

    // B. Allocating to Overdue Interest (Priority 1 or 2)
    if (remaining > 0 && debtCalc.overdueInterest > 0) {
      toOverdue = remaining >= debtCalc.overdueInterest
          ? debtCalc.overdueInterest
          : remaining;
      remaining -= toOverdue;
    }

    // C. Allocating to Current Interest (Priority 2 or 3)
    // Only if payment type allows it
    double targetCurrentInterest = 0;

    if (paymentType == 'CANCEL' && dailyAccrualEnabled) {
      targetCurrentInterest = debtCalc.proportionalInterest;
    } else {
      targetCurrentInterest = debtCalc.currentCycleInterest;
    }

    if (remaining > 0 && targetCurrentInterest > 0) {
      toCurrent = remaining >= targetCurrentInterest
          ? targetCurrentInterest
          : remaining;
      remaining -= toCurrent;
    }

    // D. Allocating to Principal (Priority 3 or 1-Residue)
    // If NOT Capital First, allocate to principal here at the end.
    // OR if Capital First, verify if we missed anything (unlikely unless logic above failed)
    if (!prioritizeCapital && paymentType != 'INTEREST' && remaining > 0) {
      final maxPrincipal = loan.principalBalance;
      toPrincipal = remaining > maxPrincipal ? maxPrincipal : remaining;
      // remaining -= toPrincipal;
    } else if (prioritizeCapital && remaining > 0) {
      // If prioritizeCapital was true, we allocated principal FIRST.
      // But if user paid WAY more than Principal + Interest, the remainder is technically "Extra Capital" or "Prepayment"?
      // Current logic caps Principal at loan.principalBalance.
      // So remaining is truly extra. We leave it as remaining.
    }

    return PaymentDistribution(
      toOverdueInterest: _roundMoney(toOverdue),
      toCurrentInterest: _roundMoney(toCurrent),
      toPrincipal: _roundMoney(toPrincipal),
      remainingAmount: _roundMoney(
        remaining > 0 ? remaining - (!prioritizeCapital ? toPrincipal : 0) : 0,
      ),
    );
  }

  /// Calculate monthly interest for a loan
  double calculateMonthlyInterest(Loan loan) {
    return _roundMoney(
      loan.principalBalance * (loan.monthlyInterestRate / 100),
    );
  }

  /// Calculate biweekly interest for a loan (half of monthly)
  double calculateBiweeklyInterest(Loan loan) {
    return _roundMoney(calculateMonthlyInterest(loan) / 2);
  }

  /// Calculate daily interest rate based on monthly rate and policy
  double calculateDailyInterest(Loan loan) {
    final daysPerMonth = loan.loanDaysPerMonth ?? 30;
    return _roundMoney(calculateMonthlyInterest(loan) / daysPerMonth);
  }

  /// Round to 2 decimal places for money
  @override
  double _roundMoney(double value) => (value * 100).round() / 100;
}
