part of 'cobrar_provider.dart';

// These public data objects are part of the provider API.

/// Summarizes the outstanding balance for a customer.
class CustomerDueInfo {
  /// Crea una instancia de [CustomerDueInfo] con la informaciÃƒÂ³n de deuda del cliente.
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

  /// Identificador ÃƒÂºnico del cliente.
  final String customerId;

  /// Nombre completo del cliente.
  final String customerName;

  /// Alias o nombre corto (opcional).
  final String? alias;

  /// TelÃƒÂ©fono de contacto.
  final String? phone;

  /// Frecuencia de facturaciÃƒÂ³n.
  final String billingFrequency;

  /// Saldo total de capital pendiente.
  final double totalCapitalBalance;

  /// InterÃƒÂ©s total esperado.
  final double totalInterestExpected;

  /// InterÃƒÂ©s total pendiente de pago.
  final double totalInterestPending;

  /// InterÃƒÂ©s total ya pagado.
  final double totalInterestPaid;

  /// Monto total de cuotas pendientes (para prÃƒÂ©stamos con plan).
  final double totalInstallmentAmount;

  /// Indica si el cliente tiene prÃƒÂ©stamos sin plan de pago.
  final bool hasSimpleLoans;

  /// Indica si el cliente tiene prÃƒÂ©stamos con plan de pago.
  final bool hasPlanLoans;

  /// Fecha del ÃƒÂºltimo pago realizado.
  final DateTime? lastPaymentDate;

  /// Cantidad de dÃƒÂ­as de retraso.
  final int daysOverdue;

  /// Indica si el cliente estÃƒÂ¡ legalmente en mora (ej: > 7 dÃƒÂ­as).
  final bool isInMora;

  /// Lista de deudas individuales por prÃƒÂ©stamo.
  final List<LoanDueInfo> loans;

  /// Nombre a mostrar (alias si existe, si no el nombre real).
  String get displayName => alias ?? customerName;
}

/// Model for loan due data
class LoanDueInfo {
  /// Crea informaciÃƒÂ³n detallada de deuda para un prÃƒÂ©stamo especÃƒÂ­fico.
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

  /// ID del prÃƒÂ©stamo.
  final String loanId;

  /// NÃƒÂºmero de prÃƒÂ©stamo descriptivo.
  final String? loanNumber;

  /// Saldo actual de capital.
  final double principalBalance;

  /// InterÃƒÂ©s total esperado para este prÃƒÂ©stamo.
  final double interestExpected;

  /// InterÃƒÂ©s pendiente de pago.
  final double interestPending;

  /// Fecha del prÃƒÂ³ximo vencimiento (si aplica).
  /// Fecha del prÃƒÂ³ximo vencimiento (si aplica).
  final DateTime? nextDueDate;

  /// Valor de la cuota pendiente (para prÃƒÂ©stamos con plan).
  final double installmentAmount;

  /// Indica si este prÃƒÂ©stamo tiene plan de pagos.
  final bool hasPlan;
}

/// Filter type for A Cobrar screen
/// Filtros disponibles para la pantalla "A Cobrar".
