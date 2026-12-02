/// Model for raw customer due data from database
class CustomerDueRow {
  /// Crea una fila de datos de deuda de cliente desde la base de datos.
  const CustomerDueRow({
    required this.customerId,
    required this.fullName,
    required this.billingFrequency,
    required this.loanId,
    required this.principalBalance,
    required this.dueDate,
    required this.interestExpected,
    required this.interestPaid,
    required this.interestPending,
    this.alias,
    this.phone,
    this.billingCycleId,
    this.cycleStatus,
    this.lastPaymentDate,
  });

  /// Crea una instancia de [CustomerDueRow] desde un mapa de la base de datos.
  factory CustomerDueRow.fromMap(Map<String, dynamic> map) {
    return CustomerDueRow(
      customerId: map['customer_id'] as String,
      fullName: map['full_name'] as String,
      alias: map['alias'] as String?,
      phone: map['phone'] as String?,
      billingFrequency: map['billing_frequency'] as String,
      loanId: map['loan_id'] as String,
      principalBalance: (map['principal_balance'] as num?)?.toDouble() ?? 0,
      billingCycleId: map['billing_cycle_id'] as String?,
      dueDate: map['due_date'] as String,
      interestExpected: (map['interest_expected'] as num?)?.toDouble() ?? 0,
      interestPaid: (map['interest_paid'] as num?)?.toDouble() ?? 0,
      interestPending: (map['interest_pending'] as num?)?.toDouble() ?? 0,
      cycleStatus: map['cycle_status'] as String?,
      lastPaymentDate: map['last_payment_date'] as String?,
    );
  }

  /// ID del cliente.
  final String customerId;

  /// Nombre completo del cliente.
  final String fullName;

  /// Alias del cliente (si tiene).
  final String? alias;

  /// Teléfono registrado.
  final String? phone;

  /// Frecuencia de facturación del préstamo.
  final String billingFrequency;

  /// ID del préstamo.
  final String loanId;

  /// Saldo capital actual.
  final double principalBalance;

  /// ID del ciclo de facturación (opcional).
  final String? billingCycleId;

  /// Fecha de vencimiento (ISO String).
  final String dueDate;

  /// Interés total esperado para el ciclo.
  final double interestExpected;

  /// Interés ya pagado.
  final double interestPaid;

  /// Interés pendiente de pago.
  final double interestPending;

  /// Estado del ciclo (si aplica).
  final String? cycleStatus;

  /// Fecha del último pago (ISO String).
  final String? lastPaymentDate;
}
