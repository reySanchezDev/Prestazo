/// Billing Cycle Service
///
/// Centralized service for billing cycle management.
/// Handles:
/// - Automatic generation of missing cycles
/// - Cycle status updates
/// - Cycle date calculations
library;

import 'dart:math';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/data/models/billing_cycle.dart';
import 'package:prestamos_app/data/models/customer.dart';
import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/repositories/billing_cycle_repository.dart';
import 'package:prestamos_app/data/repositories/customer_repository.dart';
import 'package:prestamos_app/data/repositories/loan_repository.dart';
import 'package:prestamos_app/data/repositories/payment_plan_repository.dart';

part 'billing_cycle_generation.dart';
part 'billing_cycle_schedule.dart';

double _roundMoney(double value, {int precision = 2}) {
  final factor = pow(10, precision);
  return (value * factor).round() / factor.toDouble();
}

/// Service for billing cycle management
class BillingCycleService with BillingCycleGeneration, BillingCycleSchedule {
  /// Crea un [BillingCycleService] con los repositorios necesarios.
  BillingCycleService({
    required BillingCycleRepository cycleRepository,
    required CustomerRepository customerRepository,
    required LoanRepository loanRepository,
    required PaymentPlanRepository planRepository,
  }) : _cycleRepo = cycleRepository,
       _customerRepo = customerRepository,
       _loanRepo = loanRepository,
       _planRepo = planRepository;
  @override
  final BillingCycleRepository _cycleRepo;
  @override
  final CustomerRepository _customerRepo;
  final LoanRepository _loanRepo;
  @override
  final PaymentPlanRepository _planRepo;

  /// Validates if a customer can have a new loan based on settings
  Future<bool> validateNewLoan(
    String customerId, {
    bool allowMultipleLoans = false,
  }) async {
    if (allowMultipleLoans) return true;

    final loans = await _loanRepo.getLoansByCustomerId(customerId);
    final activeLoans = loans.where((l) => l.status == 'ACTIVE').toList();

    return activeLoans.isEmpty;
  }

  /// Alias for generating missing cycles, specifically used when checking for overdue status
  Future<List<BillingCycle>> generateOverdueCycles(Loan loan) async {
    return generateMissingCycles(loan);
  }

  /// Calculate the next due date based on frequency
  DateTime calculateNextDueDate(DateTime fromDate, String frequency) {
    final days = switch (frequency) {
      'WEEKLY' => 6,
      'DAILY' => 0,
      'BIWEEKLY' => 14,
      _ => 29, // MONTHLY
    };
    return fromDate.add(Duration(days: days));
  }

  /// Get all overdue cycles for a loan
  Future<List<BillingCycle>> getOverdueCycles(String loanId) async {
    final cycles = await _cycleRepo.getPendingCyclesByLoan(loanId);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return cycles.where((c) {
      final dueDate = DateTime(c.dueDate.year, c.dueDate.month, c.dueDate.day);
      return dueDate.isBefore(today);
    }).toList();
  }

  /// Get current (running) cycle for a loan
  Future<BillingCycle?> getCurrentCycle(String loanId) async {
    final cycles = await _cycleRepo.getPendingCyclesByLoan(loanId);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    try {
      return cycles.firstWhere((c) {
        final startDate = DateTime(
          c.periodStartDate.year,
          c.periodStartDate.month,
          c.periodStartDate.day,
        );
        final endDate = DateTime(
          c.periodEndDate.year,
          c.periodEndDate.month,
          c.periodEndDate.day,
        );
        return !today.isBefore(startDate) && !today.isAfter(endDate);
      });
    } on Exception catch (_) {
      return null;
    }
  }
}
