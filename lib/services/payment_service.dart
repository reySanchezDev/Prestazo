/// Payment Service
///
/// Handles business logic for payment processing, including:
/// - Payment validation
/// - Loan balance updates
/// - Billing cycle updates
/// - Loan closure logic
library;

import 'package:prestamos_app/data/models/loan.dart';
import 'package:prestamos_app/data/models/payment.dart';
import 'package:prestamos_app/data/models/payment_allocation.dart';
import 'package:prestamos_app/data/repositories/billing_cycle_repository.dart';
import 'package:prestamos_app/data/repositories/loan_repository.dart';
import 'package:prestamos_app/data/repositories/payment_plan_repository.dart';
import 'package:prestamos_app/data/repositories/payment_repository.dart';
import 'package:prestamos_app/services/interest_calculation_service.dart';

part 'payment_allocations.dart';

/// Stable identifiers for payment-domain messages.
///
/// They are intentionally not user-facing text. The presentation layer must
/// translate them with the active localization catalog.
abstract final class PaymentMessageCodes {
  /// Payment amount is not positive.
  static const invalidAmount = 'payment_invalid_amount';

  /// The loan is already closed.
  static const loanClosed = 'payment_loan_closed';

  /// Payment completed and closed the loan.
  static const loanClosedAutomatically = 'loan_closed_automatically';

  /// Payment completed a capital recovery.
  static const loanClosedByRecovery = 'loan_closed_by_recovery';

  /// Payment record was not found.
  static const paymentNotFound = 'payment_not_found';

  /// Payment was already voided.
  static const paymentAlreadyVoided = 'payment_already_voided';
}

/// Result of a payment operation
/// Resultado de una operación de pago.
class PaymentResult {
  /// Crea una instancia de [PaymentResult].
  const PaymentResult({
    required this.payment,
    required this.remainingBalance,
    this.loanClosed = false,
    this.message,
  });

  /// El objeto de pago registrado.
  final Payment payment;

  /// Indica si el préstamo fue cancelado totalmente con este pago.
  final bool loanClosed;

  /// Saldo principal pendiente después del pago.
  final double remainingBalance;

  /// Mensaje informativo opcional sobre el resultado.
  final String? message;
}

/// Service for processing payments with business logic
class PaymentService {
  /// Crea un [PaymentService] con los repositorios y servicios necesarios.
  PaymentService({
    required PaymentRepository paymentRepository,
    required LoanRepository loanRepository,
    required BillingCycleRepository billingCycleRepository,
    InterestCalculationService? interestService,
    PaymentPlanRepository? paymentPlanRepository,
  }) : _paymentRepository = paymentRepository,
       _loanRepository = loanRepository,
       _billingCycleRepository = billingCycleRepository,
       _interestService =
           interestService ?? InterestCalculationService.instance,
       _paymentPlanRepository = paymentPlanRepository;
  final PaymentRepository _paymentRepository;
  final LoanRepository _loanRepository;
  final BillingCycleRepository _billingCycleRepository;
  final InterestCalculationService _interestService;
  final PaymentPlanRepository? _paymentPlanRepository;

  /// Process a payment with full business logic
  ///
  /// This method:
  /// 1. Validates the payment
  /// 2. Creates allocations for interest and principal
  /// 3. Updates the loan balance
  /// 4. Updates billing cycles
  /// 5. Closes the loan if fully paid
  Future<PaymentResult> processPayment({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    required Loan loan,
  }) async {
    // Validate payment amount
    if (payment.amountPaymentMinor <= 0) {
      throw PaymentValidationException(PaymentMessageCodes.invalidAmount);
    }

    // Validate loan is active
    if (!loan.isActive) {
      throw PaymentValidationException(PaymentMessageCodes.loanClosed);
    }

    // Process the payment through repository
    final processedPayment = await _paymentRepository
        .insertPaymentWithAllocations(payment, allocations);

    // Get updated loan to check if it was closed
    final updatedLoan = await _loanRepository.getLoanById(loan.loanId);
    final loanClosed = updatedLoan?.isClosed ?? false;
    final remainingBalance = updatedLoan?.principalBalance ?? 0;

    return PaymentResult(
      payment: processedPayment,
      loanClosed: loanClosed,
      remainingBalance: remainingBalance,
      message: loanClosed ? PaymentMessageCodes.loanClosedAutomatically : null,
    );
  }

  /// Process a capital recovery payment
  ///
  /// This is used when the loan is being cancelled/recovered
  /// without considering pending interest
  Future<PaymentResult> processRecoveryPayment({
    required Payment payment,
    required List<PaymentAllocation> allocations,
    required bool restrictCustomer,
    required String? restrictionReason,
  }) async {
    final processedPayment = await _paymentRepository.registerRecoveryPayment(
      payment: payment,
      allocations: allocations,
      restrictCustomer: restrictCustomer,
      restrictionReason: restrictionReason,
    );

    return PaymentResult(
      payment: processedPayment,
      loanClosed: true,
      remainingBalance: 0,
      message: PaymentMessageCodes.loanClosedByRecovery,
    );
  }

  /// Void a payment and reverse its effects
  Future<void> voidPayment({
    required String paymentId,
    required String reason,
  }) async {
    // Get the payment first
    final payment = await _paymentRepository.getPaymentById(paymentId);
    if (payment == null) {
      throw PaymentValidationException(PaymentMessageCodes.paymentNotFound);
    }

    if (payment.isVoided) {
      throw PaymentValidationException(
        PaymentMessageCodes.paymentAlreadyVoided,
      );
    }

    // Void the payment (the repository handles the reversal logic)
    await _paymentRepository.voidPayment(paymentId, reason);
  }
}

/// Exception thrown when payment validation fails
/// Excepción lanzada cuando falla la validación de un pago.
class PaymentValidationException implements Exception {
  /// Crea una instancia de [PaymentValidationException] con el mensaje proporcionado.
  PaymentValidationException(this.message);

  /// Mensaje descriptivo del error de validación.
  final String message;

  @override
  String toString() => 'PaymentValidationException: $message';
}
