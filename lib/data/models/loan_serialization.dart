part of 'loan.dart';

/// Operaciones de persistencia y copia del modelo [Loan].
extension LoanSerialization on Loan {
  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'loan_id': loanId,
      'customer_id': customerId,
      'principal_original': principalOriginal,
      'principal_balance': principalBalance,
      'monthly_interest_rate': monthlyInterestRate,
      'rate_unit': rateUnit,
      'billing_frequency': billingFrequency,
      'disbursement_date': disbursementDate.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'status': status,
      'closed_at': closedAt?.toIso8601String(),
      'notes': notes,
      'loan_number': loanNumber,
      'currency_code': currencyCode,
      'applied_exchange_rate': appliedExchangeRate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'payment_frequency_days': paymentFrequencyDays,
      'plan_id': planId,
      'plan_installments_total': planInstallmentsTotal,
      'distribute_capital_and_interest': distributeCapitalAndInterest ?? false
          ? 1
          : 0,
      'end_date_calculated': endDateCalculated?.toIso8601String().split('T')[0],
      // V32: Financial Policy snapshot
      'loan_day_count_convention': loanDayCountConvention,
      'loan_days_per_month': loanDaysPerMonth,
      'loan_days_per_year': loanDaysPerYear,
      'loan_proration_rule': loanProrationRule,
      'loan_rounding_decimals': loanRoundingDecimals,
      'loan_rounding_mode': loanRoundingMode,
    };
  }

  /// Copy with modifications
  Loan copyWith({
    double? principalOriginal,
    double? principalBalance,
    double? monthlyInterestRate,
    String? billingFrequency,
    DateTime? disbursementDate,
    DateTime? endDate,
    String? status,
    DateTime? closedAt,
    String? notes,
    String? loanNumber,
    String? currencyCode,
    double? appliedExchangeRate,
    DateTime? updatedAt,
    int? paymentFrequencyDays,
    String? planId,
    int? planInstallmentsTotal,
    bool? distributeCapitalAndInterest,
    DateTime? endDateCalculated,
    // V32: Financial Policy snapshot
    String? loanDayCountConvention,
    int? loanDaysPerMonth,
    int? loanDaysPerYear,
    String? loanProrationRule,
    int? loanRoundingDecimals,
    String? loanRoundingMode,
  }) {
    return Loan(
      loanId: loanId,
      customerId: customerId,
      principalOriginal: principalOriginal ?? this.principalOriginal,
      principalBalance: principalBalance ?? this.principalBalance,
      monthlyInterestRate: monthlyInterestRate ?? this.monthlyInterestRate,
      rateUnit: rateUnit,
      billingFrequency: billingFrequency ?? this.billingFrequency,
      disbursementDate: disbursementDate ?? this.disbursementDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      closedAt: closedAt ?? this.closedAt,
      notes: notes ?? this.notes,
      loanNumber: loanNumber ?? this.loanNumber,
      currencyCode: currencyCode ?? this.currencyCode,
      appliedExchangeRate: appliedExchangeRate ?? this.appliedExchangeRate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      paymentFrequencyDays: paymentFrequencyDays ?? this.paymentFrequencyDays,
      planId: planId ?? this.planId,
      planInstallmentsTotal:
          planInstallmentsTotal ?? this.planInstallmentsTotal,
      distributeCapitalAndInterest:
          distributeCapitalAndInterest ?? this.distributeCapitalAndInterest,
      endDateCalculated: endDateCalculated ?? this.endDateCalculated,
      // V32: Financial Policy snapshot
      loanDayCountConvention:
          loanDayCountConvention ?? this.loanDayCountConvention,
      loanDaysPerMonth: loanDaysPerMonth ?? this.loanDaysPerMonth,
      loanDaysPerYear: loanDaysPerYear ?? this.loanDaysPerYear,
      loanProrationRule: loanProrationRule ?? this.loanProrationRule,
      loanRoundingDecimals: loanRoundingDecimals ?? this.loanRoundingDecimals,
      loanRoundingMode: loanRoundingMode ?? this.loanRoundingMode,
    );
  }
}
