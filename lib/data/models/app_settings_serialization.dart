part of 'app_settings.dart';

// Persistence implementation shares the model library's private state.

/// Persistence and copy helpers for [AppSettings].
mixin AppSettingsSerialization {
  AppSettings get _settings => this as AppSettings;

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'settings_id': _settings.settingsId,
      'base_currency': _settings.baseCurrency,
      'capitalize_unpaid_interest': _settings.capitalizeUnpaidInterest ? 1 : 0,
      'moratorium_days': _settings.moratoriumDays,
      'payment_apply_order': _settings.paymentApplyOrder,
      'derive_biweekly_rate': _settings.deriveBiweeklyRate ? 1 : 0,
      'receipt_next_number': _settings.receiptNextNumber,
      'loan_next_number': _settings.loanNextNumber,
      'available_capital': _settings.availableCapital,
      'validate_capital': _settings.validateCapital ? 1 : 0,
      'daily_accrual_enabled': _settings.dailyAccrualEnabled ? 1 : 0,
      'allow_multiple_loans': _settings.allowMultipleLoans ? 1 : 0,
      'validate_dni': _settings.validateDni ? 1 : 0,
      'validate_dni_format': _settings.validateDniFormat ? 1 : 0,
      'dni_mask': _settings.dniMask,
      'company_name': _settings.companyName,
      'show_company_name': _settings.showCompanyName ? 1 : 0,
      'company_ruc': _settings.companyRuc,
      'show_company_ruc': _settings.showCompanyRuc ? 1 : 0,
      'company_phone': _settings.companyPhone,
      'show_company_phone': _settings.showCompanyPhone ? 1 : 0,
      'company_cell': _settings.companyCell,
      'show_company_cell': _settings.showCompanyCell ? 1 : 0,
      'company_whatsapp': _settings.companyWhatsapp,
      'show_company_whatsapp': _settings.showCompanyWhatsapp ? 1 : 0,
      'company_address': _settings.companyAddress,
      'show_company_address': _settings.showCompanyAddress ? 1 : 0,
      'company_logo_path': _settings.companyLogoPath,
      'show_company_logo': _settings.showCompanyLogo ? 1 : 0,
      'backup_path': _settings.backupPath,
      'share_receipts_whatsapp': _settings.shareReceiptsWhatsApp ? 1 : 0,
      'company_country_code': _settings.companyCountryCode,
      'show_disbursement_signatures': _settings.showDisbursementSignatures
          ? 1
          : 0,
      'show_payment_signatures': _settings.showPaymentSignatures ? 1 : 0,
      'disbursement_legend': _settings.disbursementLegend,
      'show_disbursement_legend': _settings.showDisbursementLegend ? 1 : 0,
      'payment_legend': _settings.paymentLegend,
      'show_payment_legend': _settings.showPaymentLegend ? 1 : 0,
      'enable_capital_restriction': _settings.enableCapitalRestriction ? 1 : 0,
      'capital_restriction_days': _settings.capitalRestrictionDays,
      'report_currency': _settings.reportCurrency,
      'exchange_rate': _settings.exchangeRate,
      'backup_frequency': _settings.backupFrequency,
      'backup_retention_days': _settings.backupRetentionDays,
      'backup_on_loan_creation': _settings.backupOnLoanCreation ? 1 : 0,
      'backup_on_payment': _settings.backupOnPayment ? 1 : 0,
      'backup_schedule_time': _settings.backupScheduleTime,
      'backup_custom_name': _settings.backupCustomName,
      'backup_retries': _settings.backupRetries,
      'allow_manual_exchange_rate': _settings.allowManualExchangeRate ? 1 : 0,
      'disbursement_rate_type': _settings.disbursementRateType,
      'payment_rate_type': _settings.paymentRateType,
      'recovery_priority': _settings.recoveryPriority,
      'collection_plan_days': _settings.collectionPlanDays,
      'created_at': _settings.createdAt.toIso8601String(),
      'updated_at': _settings.updatedAt.toIso8601String(),
    };
  }

  /// Copy with modifications
  AppSettings copyWith({
    String? baseCurrency,
    bool? capitalizeUnpaidInterest,
    int? moratoriumDays,
    String? paymentApplyOrder,
    bool? deriveBiweeklyRate,
    String? receiptNextNumber,
    String? loanNextNumber,
    double? availableCapital,
    bool? validateCapital,
    bool? dailyAccrualEnabled,
    bool? allowMultipleLoans,
    bool? validateDni,
    bool? validateDniFormat,
    String? dniMask,
    String? companyName,
    bool? showCompanyName,
    String? companyRuc,
    bool? showCompanyRuc,
    String? companyPhone,
    bool? showCompanyPhone,
    String? companyCell,
    bool? showCompanyCell,
    String? companyWhatsapp,
    bool? showCompanyWhatsapp,
    String? companyAddress,
    bool? showCompanyAddress,
    String? companyLogoPath,
    bool? showCompanyLogo,
    String? backupPath,
    bool? shareReceiptsWhatsApp,
    String? companyCountryCode,
    bool? showDisbursementSignatures,
    bool? showPaymentSignatures,
    String? disbursementLegend,
    bool? showDisbursementLegend,
    String? paymentLegend,
    bool? showPaymentLegend,
    bool? enableCapitalRestriction,
    int? capitalRestrictionDays,
    String? reportCurrency,
    double? exchangeRate,
    String? backupFrequency,
    int? backupRetentionDays,
    bool? backupOnLoanCreation,
    bool? backupOnPayment,
    String? backupScheduleTime,
    String? backupCustomName,
    int? backupRetries,
    bool? allowManualExchangeRate,
    String? disbursementRateType,
    String? paymentRateType,
    String? recoveryPriority,
    int? collectionPlanDays,
    DateTime? updatedAt,
  }) {
    return AppSettings(
      settingsId: _settings.settingsId,
      baseCurrency: baseCurrency ?? _settings.baseCurrency,
      capitalizeUnpaidInterest:
          capitalizeUnpaidInterest ?? _settings.capitalizeUnpaidInterest,
      moratoriumDays: moratoriumDays ?? _settings.moratoriumDays,
      paymentApplyOrder: paymentApplyOrder ?? _settings.paymentApplyOrder,
      deriveBiweeklyRate: deriveBiweeklyRate ?? _settings.deriveBiweeklyRate,
      receiptNextNumber: receiptNextNumber ?? _settings.receiptNextNumber,
      loanNextNumber: loanNextNumber ?? _settings.loanNextNumber,
      availableCapital: availableCapital ?? _settings.availableCapital,
      validateCapital: validateCapital ?? _settings.validateCapital,
      dailyAccrualEnabled: dailyAccrualEnabled ?? _settings.dailyAccrualEnabled,
      allowMultipleLoans: allowMultipleLoans ?? _settings.allowMultipleLoans,
      validateDni: validateDni ?? _settings.validateDni,
      validateDniFormat: validateDniFormat ?? _settings.validateDniFormat,
      dniMask: dniMask ?? _settings.dniMask,
      companyName: companyName ?? _settings.companyName,
      showCompanyName: showCompanyName ?? _settings.showCompanyName,
      companyRuc: companyRuc ?? _settings.companyRuc,
      showCompanyRuc: showCompanyRuc ?? _settings.showCompanyRuc,
      companyPhone: companyPhone ?? _settings.companyPhone,
      showCompanyPhone: showCompanyPhone ?? _settings.showCompanyPhone,
      companyCell: companyCell ?? _settings.companyCell,
      showCompanyCell: showCompanyCell ?? _settings.showCompanyCell,
      companyWhatsapp: companyWhatsapp ?? _settings.companyWhatsapp,
      showCompanyWhatsapp: showCompanyWhatsapp ?? _settings.showCompanyWhatsapp,
      companyAddress: companyAddress ?? _settings.companyAddress,
      showCompanyAddress: showCompanyAddress ?? _settings.showCompanyAddress,
      companyLogoPath: companyLogoPath ?? _settings.companyLogoPath,
      showCompanyLogo: showCompanyLogo ?? _settings.showCompanyLogo,
      backupPath: backupPath ?? _settings.backupPath,
      shareReceiptsWhatsApp:
          shareReceiptsWhatsApp ?? _settings.shareReceiptsWhatsApp,
      companyCountryCode: companyCountryCode ?? _settings.companyCountryCode,
      showDisbursementSignatures:
          showDisbursementSignatures ?? _settings.showDisbursementSignatures,
      showPaymentSignatures:
          showPaymentSignatures ?? _settings.showPaymentSignatures,
      disbursementLegend: disbursementLegend ?? _settings.disbursementLegend,
      showDisbursementLegend:
          showDisbursementLegend ?? _settings.showDisbursementLegend,
      paymentLegend: paymentLegend ?? _settings.paymentLegend,
      showPaymentLegend: showPaymentLegend ?? _settings.showPaymentLegend,
      enableCapitalRestriction:
          enableCapitalRestriction ?? _settings.enableCapitalRestriction,
      capitalRestrictionDays:
          capitalRestrictionDays ?? _settings.capitalRestrictionDays,
      reportCurrency: reportCurrency ?? _settings.reportCurrency,
      exchangeRate: exchangeRate ?? _settings.exchangeRate,
      backupFrequency: backupFrequency ?? _settings.backupFrequency,
      backupRetentionDays: backupRetentionDays ?? _settings.backupRetentionDays,
      backupOnLoanCreation:
          backupOnLoanCreation ?? _settings.backupOnLoanCreation,
      backupOnPayment: backupOnPayment ?? _settings.backupOnPayment,
      backupScheduleTime: backupScheduleTime ?? _settings.backupScheduleTime,
      backupCustomName: backupCustomName ?? _settings.backupCustomName,
      backupRetries: backupRetries ?? _settings.backupRetries,
      allowManualExchangeRate:
          allowManualExchangeRate ?? _settings.allowManualExchangeRate,
      disbursementRateType:
          disbursementRateType ?? _settings.disbursementRateType,
      paymentRateType: paymentRateType ?? _settings.paymentRateType,
      recoveryPriority: recoveryPriority ?? _settings.recoveryPriority,
      collectionPlanDays: collectionPlanDays ?? _settings.collectionPlanDays,
      createdAt: _settings.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Get remaining capital (available - used)
  /// Calcula el capital restante disponible para prestar.
  double getRemainingCapital(double capitalColocado) {
    if (_settings.availableCapital <= 0) return double.infinity;
    return _settings.availableCapital - capitalColocado;
  }
}

/// Factory implementation for database-backed settings.
class AppSettingsFactory {
  /// Creates settings from the database representation.
  static AppSettings fromMap(Map<String, dynamic> map) {
    return AppSettings(
      settingsId: map['settings_id'] as String? ?? 'global',
      baseCurrency: map['base_currency'] as String? ?? 'NIO',
      capitalizeUnpaidInterest:
          (map['capitalize_unpaid_interest'] as int? ?? 0) == 1,
      moratoriumDays: map['moratorium_days'] as int? ?? 1,
      paymentApplyOrder:
          map['payment_apply_order'] as String? ?? 'INTEREST_FIRST',
      deriveBiweeklyRate: (map['derive_biweekly_rate'] as int? ?? 1) == 1,
      receiptNextNumber: map['receipt_next_number']?.toString() ?? '1',
      loanNextNumber: map['loan_next_number']?.toString() ?? '1',
      availableCapital: (map['available_capital'] as num?)?.toDouble() ?? 0,
      validateCapital: (map['validate_capital'] as int? ?? 0) == 1,
      dailyAccrualEnabled: (map['daily_accrual_enabled'] as int? ?? 0) == 1,
      allowMultipleLoans: (map['allow_multiple_loans'] as int? ?? 0) == 1,
      validateDni: (map['validate_dni'] as int? ?? 0) == 1,
      validateDniFormat: (map['validate_dni_format'] as int? ?? 0) == 1,
      dniMask: map['dni_mask'] as String?,
      companyName: map['company_name'] as String?,
      showCompanyName: (map['show_company_name'] as int? ?? 0) == 1,
      companyRuc: map['company_ruc'] as String?,
      showCompanyRuc: (map['show_company_ruc'] as int? ?? 0) == 1,
      companyPhone: map['company_phone'] as String?,
      showCompanyPhone: (map['show_company_phone'] as int? ?? 0) == 1,
      companyCell: map['company_cell'] as String?,
      showCompanyCell: (map['show_company_cell'] as int? ?? 0) == 1,
      companyWhatsapp: map['company_whatsapp'] as String?,
      showCompanyWhatsapp: (map['show_company_whatsapp'] as int? ?? 0) == 1,
      companyAddress: map['company_address'] as String?,
      showCompanyAddress: (map['show_company_address'] as int? ?? 0) == 1,
      companyLogoPath: map['company_logo_path'] as String?,
      showCompanyLogo: (map['show_company_logo'] as int? ?? 0) == 1,
      backupPath: map['backup_path'] as String?,
      shareReceiptsWhatsApp: (map['share_receipts_whatsapp'] as int? ?? 0) == 1,
      companyCountryCode: map['company_country_code'] as String?,
      showDisbursementSignatures:
          (map['show_disbursement_signatures'] as int? ?? 1) == 1,
      showPaymentSignatures: (map['show_payment_signatures'] as int? ?? 1) == 1,
      disbursementLegend: map['disbursement_legend'] as String?,
      showDisbursementLegend:
          (map['show_disbursement_legend'] as int? ?? 0) == 1,
      paymentLegend: map['payment_legend'] as String?,
      showPaymentLegend: (map['show_payment_legend'] as int? ?? 0) == 1,
      enableCapitalRestriction:
          (map['enable_capital_restriction'] as int? ?? 1) == 1,
      capitalRestrictionDays: map['capital_restriction_days'] as int? ?? 10,
      reportCurrency: map['report_currency'] as String? ?? 'NIO',
      exchangeRate: (map['exchange_rate'] as num?)?.toDouble() ?? 1.0,
      backupFrequency: map['backup_frequency'] as String? ?? 'NONE',
      backupRetentionDays: map['backup_retention_days'] as int? ?? 30,
      backupOnLoanCreation: (map['backup_on_loan_creation'] as int? ?? 0) == 1,
      backupOnPayment: (map['backup_on_payment'] as int? ?? 0) == 1,
      backupScheduleTime: map['backup_schedule_time'] as String?,
      backupCustomName: map['backup_custom_name'] as String?,
      backupRetries: map['backup_retries'] as int? ?? 3,
      allowManualExchangeRate:
          (map['allow_manual_exchange_rate'] as int? ?? 0) == 1,
      disbursementRateType: map['disbursement_rate_type'] as String? ?? 'SELL',
      paymentRateType: map['payment_rate_type'] as String? ?? 'BUY',
      recoveryPriority: map['recovery_priority'] as String? ?? 'CAPITAL_FIRST',
      collectionPlanDays: map['collection_plan_days'] as int? ?? 3,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
