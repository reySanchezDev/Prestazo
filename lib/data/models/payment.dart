import 'package:equatable/equatable.dart';
import 'package:prestamos_app/core/constants/app_status.dart';

part 'payment_serialization.dart';

/// Payment model - Matches V25 schema with minor units (Int64)
/// Includes backward-compatible fields for smooth migration
class Payment extends Equatable {
  /// Crea un [Payment] que representa un abono o cancelación de préstamo.
  const Payment({
    required this.paymentId,
    required this.loanId,
    required this.amountPaymentMinor,
    required this.amountBaseMinor,
    required this.amountLoanMinor,
    required this.paymentCurrency,
    required this.loanCurrency,
    required this.baseCurrency,
    required this.idempotencyKey,
    required this.payloadHash,
    required this.createdAt,
    required this.updatedAt,
    this.rateId,
    this.rateTypeUsed,
    this.rateValueUsed,
    this.rateDateUsed,
    this.referenceRateValue,
    this.fxProfitBaseMinor = 0,
    this.fxStatus = 'NONE',
    this.status = AppStatus.paymentValid,
    this.voidReasonKey,
    this.voidedAt,
    this.legacyMigratedAt,
    this.legacyAmbiguous = false,
    this.unappliedMinor = 0,
    // Deprecated params
    String? customerId,
    String? receiptNumber,
    String? declaredType,
    String? notes,
  }) : _customerId = customerId,
       _receiptNumber = receiptNumber,
       _declaredType = declaredType,
       _notes = notes;

  /// Create from database map
  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      paymentId: map['payment_id'] as String,
      loanId: map['loan_id'] as String,
      amountPaymentMinor: map['amount_payment_minor'] as int,
      amountBaseMinor: map['amount_base_minor'] as int,
      amountLoanMinor: map['amount_loan_minor'] as int,
      paymentCurrency: map['payment_currency'] as String,
      loanCurrency: map['loan_currency'] as String,
      baseCurrency: map['base_currency'] as String,
      rateId: map['rate_id'] as String?,
      rateTypeUsed: map['rate_type_used'] as String?,
      rateValueUsed: (map['rate_value_used'] as num?)?.toDouble(),
      rateDateUsed: map['rate_date_used'] as String?,
      referenceRateValue: (map['reference_rate_value'] as num?)?.toDouble(),
      fxProfitBaseMinor: map['fx_profit_base_minor'] as int? ?? 0,
      fxStatus: map['fx_status'] as String? ?? 'NONE',
      status: map['status'] as String? ?? AppStatus.paymentValid,
      voidReasonKey: map['void_reason_key'] as String?,
      voidedAt: map['voided_at'] != null
          ? DateTime.parse(map['voided_at'] as String)
          : null,
      idempotencyKey: map['idempotency_key'] as String,
      payloadHash: map['payload_hash'] as String,
      legacyMigratedAt: map['legacy_migrated_at'] != null
          ? DateTime.parse(map['legacy_migrated_at'] as String)
          : null,
      legacyAmbiguous: (map['legacy_ambiguous'] as int? ?? 0) == 1,
      unappliedMinor: map['unapplied_minor'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      // Try to read deprecated fields from joined queries
      customerId: map['customer_id'] as String?,
      receiptNumber: map['receipt_number']?.toString(),
    );
  }

  /// Identificador único del pago.
  final String paymentId;

  /// Identificador del préstamo al que se aplica el pago.
  final String loanId;

  // Amounts in minor units (centavos)
  /// Monto pagado en unidades menores (centavos) de la moneda de pago.
  final int amountPaymentMinor;

  /// Monto equivalente en unidades menores de la moneda base.
  final int amountBaseMinor;

  /// Monto equivalente en unidades menores de la moneda del préstamo.
  final int amountLoanMinor;

  // Currencies (all required)
  /// Código de la moneda en la que se realizó el pago.
  final String paymentCurrency;

  /// Código de la moneda del préstamo.
  final String loanCurrency;

  /// Código de la moneda base de la aplicación.
  final String baseCurrency;

  // FX tracking
  /// Identificador de la tasa de cambio utilizada (opcional).
  final String? rateId;

  /// Tipo de tasa utilizada (BUY, SELL, MID, MANUAL).
  final String? rateTypeUsed;

  /// Valor nominal de la tasa de cambio aplicada.
  final double? rateValueUsed;

  /// Fecha de la tasa de cambio utilizada.
  final String? rateDateUsed;

  /// Valor de referencia de la tasa de cambio.
  final double? referenceRateValue;

  /// Ganancia por diferencial cambiario en moneda base (V25).
  final int fxProfitBaseMinor;

  /// Estado de la transacción cambiaria (NONE, APPLIED, PENDING).
  final String fxStatus;

  // Status & VOID
  /// Estado del pago (VALID, VOIDED).
  final String status;

  /// Razón de la anulación (si aplica).
  final String? voidReasonKey;

  /// Fecha y hora de la anulación.
  final DateTime? voidedAt;

  // Idempotency
  /// Clave única para prevenir pagos duplicados.
  final String idempotencyKey;

  /// Hash del contenido para verificar integridad.
  final String payloadHash;

  // Legacy migration
  /// Fecha de migración desde sistemas anteriores.
  final DateTime? legacyMigratedAt;

  /// Indica si el registro migrado tiene ambigüedades.
  final bool legacyAmbiguous;

  // Unapplied amount (overpayment)
  /// Monto no aplicado (excedente) en unidades menores.
  final int unappliedMinor;

  // Timestamps
  /// Fecha de creación del registro.
  final DateTime createdAt;

  /// Fecha de última actualización.
  final DateTime updatedAt;

  // === DEPRECATED FIELDS (for backward compatibility) ===
  final String? _customerId;
  final String? _receiptNumber;
  final String? _declaredType;
  final String? _notes;

  /// Check if payment is valid
  bool get isValid => status == AppStatus.paymentValid;

  /// Check if payment is voided
  bool get isVoided => status == AppStatus.paymentVoided;

  /// Get amount in major units (for display)
  /// Obtiene el monto pagado en unidades principales (ej: 100.00).
  double get amountPayment => amountPaymentMinor / 100.0;

  /// Obtiene el monto en moneda base en unidades principales.
  double get amountBase => amountBaseMinor / 100.0;

  /// Obtiene el monto aplicado al préstamo en unidades principales.
  double get amountLoan => amountLoanMinor / 100.0;

  /// Obtiene la ganancia cambiaria en unidades principales.
  double get fxProfitBase => fxProfitBaseMinor / 100.0;

  /// Obtiene el monto no aplicado en unidades principales.
  double get unapplied => unappliedMinor / 100.0;

  // === BACKWARD COMPATIBILITY GETTERS ===

  /// @deprecated Use amountPayment instead
  /// @deprecated Usar [amountPayment] en su lugar.
  double get amount => amountPayment;

  /// @deprecated El ID del cliente ahora se deriva del préstamo asociado.
  String? get customerId => _customerId;

  /// @deprecated Usar [createdAt] para la fecha del pago.
  DateTime get paymentDate => createdAt;

  /// @deprecated Número de recibo físico.
  String? get receiptNumber => _receiptNumber;

  /// @deprecated Usar [voidReasonKey] en su lugar.
  String? get voidReason => voidReasonKey;

  /// @deprecated Usar [fxProfitBase].
  double? get exchangeProfit => fxProfitBaseMinor != 0 ? fxProfitBase : null;

  /// @deprecated Usar [rateValueUsed].
  double? get exchangeRateApplied => rateValueUsed;

  /// @deprecated Tipo declarado (sin uso actual).
  String get declaredType => _declaredType ?? 'MIXED';

  /// @deprecated Notas u observaciones.
  String? get notes => _notes;

  @override
  List<Object?> get props => [
    paymentId,
    loanId,
    amountPaymentMinor,
    amountBaseMinor,
    amountLoanMinor,
    paymentCurrency,
    loanCurrency,
    baseCurrency,
    rateId,
    rateTypeUsed,
    rateValueUsed,
    rateDateUsed,
    referenceRateValue,
    fxProfitBaseMinor,
    fxStatus,
    status,
    voidReasonKey,
    voidedAt,
    idempotencyKey,
    payloadHash,
    legacyMigratedAt,
    legacyAmbiguous,
    unappliedMinor,
    createdAt,
    updatedAt,
  ];
}
