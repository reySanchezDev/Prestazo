part of 'cobrar_provider.dart';

// These public data objects are part of the provider API.

/// Summarizes the outstanding balance for a customer.
class CustomerDueInfo {
  /// Crea una instancia de [CustomerDueInfo] con la información de deuda del cliente.
  const CustomerDueInfo({
    required this.customerId,
    required this.customerName,
    required this.billingFrequency,
    required this.totalCapitalBalance,
    required this.totalInterestExpected,
    required this.totalInterestPending,
    required this.totalInterestPaid,
    required this.totalInstallmentAmount,
    required this.hasSimpleLoans,
    required this.hasPlanLoans,
    required this.daysOverdue,
    required this.isInMora,
    required this.loans,
    this.alias,
    this.phone,
    this.lastPaymentDate,
  });

  /// Identificador único del cliente.
  final String customerId;

  /// Nombre completo del cliente.
  final String customerName;

  /// Alias o nombre corto (opcional).
  final String? alias;

  /// Teléfono de contacto.
  final String? phone;

  /// Frecuencia de facturación.
  final String billingFrequency;

  /// Saldo total de capital pendiente.
  final double totalCapitalBalance;

  /// Interés total esperado.
  final double totalInterestExpected;

  /// Interés total pendiente de pago.
  final double totalInterestPending;

  /// Interés total ya pagado.
  final double totalInterestPaid;

  /// Monto total de cuotas pendientes (para préstamos con plan).
  final double totalInstallmentAmount;

  /// Indica si el cliente tiene préstamos sin plan de pago.
  final bool hasSimpleLoans;

  /// Indica si el cliente tiene préstamos con plan de pago.
  final bool hasPlanLoans;

  /// Fecha del último pago realizado.
  final DateTime? lastPaymentDate;

  /// Cantidad de días de retraso.
  final int daysOverdue;

  /// Indica si el cliente está legalmente en mora (ej: > 7 días).
  final bool isInMora;

  /// Lista de deudas individuales por préstamo.
  final List<LoanDueInfo> loans;

  /// Nombre a mostrar (alias si existe, si no el nombre real).
  String get displayName => alias ?? customerName;
}

/// Model for loan due data
class LoanDueInfo {
  /// Crea información detallada de deuda para un préstamo específico.
  const LoanDueInfo({
    required this.loanId,
    required this.principalBalance,
    required this.interestExpected,
    required this.interestPending,
    this.loanNumber,
    this.nextDueDate,
    this.installmentAmount = 0,
    this.hasPlan = false,
  });

  /// ID del préstamo.
  final String loanId;

  /// Número de préstamo descriptivo.
  final String? loanNumber;

  /// Saldo actual de capital.
  final double principalBalance;

  /// Interés total esperado para este préstamo.
  final double interestExpected;

  /// Interés pendiente de pago.
  final double interestPending;

  /// Fecha del próximo vencimiento (si aplica).
  /// Fecha del próximo vencimiento (si aplica).
  final DateTime? nextDueDate;

  /// Valor de la cuota pendiente (para préstamos con plan).
  final double installmentAmount;

  /// Indica si este préstamo tiene plan de pagos.
  final bool hasPlan;
}

/// Filter type for A Cobrar screen
/// Filtros disponibles para la pantalla "A Cobrar".
