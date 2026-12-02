part of 'payment.dart';

/// Operaciones de persistencia y copia del modelo [Payment].
extension PaymentSerialization on Payment {
  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'payment_id': paymentId,
      'loan_id': loanId,
      'customer_id': _customerId, // CRITICAL: Required NOT NULL
      'amount_payment_minor': amountPaymentMinor,
      'amount_base_minor': amountBaseMinor,
      'amount_loan_minor': amountLoanMinor,
      'payment_currency': paymentCurrency,
      'loan_currency': loanCurrency,
      'base_currency': baseCurrency,
      'rate_id': rateId,
      'rate_type_used': rateTypeUsed,
      'rate_value_used': rateValueUsed,
      'rate_date_used': rateDateUsed,
      'reference_rate_value': referenceRateValue,
      'fx_profit_base_minor': fxProfitBaseMinor,
      'fx_status': fxStatus,
      'status': status,
      'void_reason_key': voidReasonKey,
      'voided_at': voidedAt?.toIso8601String(),
      'idempotency_key': idempotencyKey,
      'payload_hash': payloadHash,
      'declared_type': _declaredType ?? 'MIXED', // Required with DEFAULT
      'receipt_number': _receiptNumber, // CRITICAL: Required NOT NULL
      'notes': _notes,
      'legacy_migrated_at': legacyMigratedAt?.toIso8601String(),
      'legacy_ambiguous': legacyAmbiguous ? 1 : 0,
      'unapplied_minor': unappliedMinor,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copy with modifications
  Payment copyWith({
    String? status,
    String? voidReasonKey,
    DateTime? voidedAt,
    DateTime? updatedAt,
    int? unappliedMinor,
    int? fxProfitBaseMinor,
    String? fxStatus,
    String? receiptNumber,
  }) {
    return Payment(
      paymentId: paymentId,
      loanId: loanId,
      amountPaymentMinor: amountPaymentMinor,
      amountBaseMinor: amountBaseMinor,
      amountLoanMinor: amountLoanMinor,
      paymentCurrency: paymentCurrency,
      loanCurrency: loanCurrency,
      baseCurrency: baseCurrency,
      rateId: rateId,
      rateTypeUsed: rateTypeUsed,
      rateValueUsed: rateValueUsed,
      rateDateUsed: rateDateUsed,
      referenceRateValue: referenceRateValue,
      fxProfitBaseMinor: fxProfitBaseMinor ?? this.fxProfitBaseMinor,
      fxStatus: fxStatus ?? this.fxStatus,
      status: status ?? this.status,
      voidReasonKey: voidReasonKey ?? this.voidReasonKey,
      voidedAt: voidedAt ?? this.voidedAt,
      idempotencyKey: idempotencyKey,
      payloadHash: payloadHash,
      legacyMigratedAt: legacyMigratedAt,
      legacyAmbiguous: legacyAmbiguous,
      unappliedMinor: unappliedMinor ?? this.unappliedMinor,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      customerId: _customerId,
      receiptNumber: receiptNumber ?? _receiptNumber,
      declaredType: _declaredType,
      notes: _notes,
    );
  }
}
