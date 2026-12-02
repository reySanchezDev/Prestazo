// This legacy persistence model keeps its field declarations centralized.
// ignore_for_file: public_member_api_docs
import 'package:equatable/equatable.dart';
part 'app_settings_serialization.dart';

class AppSettings extends Equatable with AppSettingsSerialization {
  const AppSettings({
    required this.createdAt,
    required this.updatedAt,
    this.settingsId = 'global',
    this.baseCurrency = 'NIO',
    this.capitalizeUnpaidInterest = false,
    this.moratoriumDays = 1,
    this.paymentApplyOrder = 'INTEREST_FIRST',
    this.deriveBiweeklyRate = true,
    this.receiptNextNumber = '1',
    this.loanNextNumber = '1',
    this.availableCapital = 0,
    this.validateCapital = false,
    this.dailyAccrualEnabled = false,
    this.allowMultipleLoans = false,
    this.validateDni = false,
    this.validateDniFormat = false,
    this.dniMask,
    this.companyName,
    this.showCompanyName = false,
    this.companyRuc,
    this.showCompanyRuc = false,
    this.companyPhone,
    this.showCompanyPhone = false,
    this.companyCell,
    this.showCompanyCell = false,
    this.companyWhatsapp,
    this.showCompanyWhatsapp = false,
    this.companyAddress,
    this.showCompanyAddress = false,
    this.companyLogoPath,
    this.showCompanyLogo = false,
    this.backupPath,
    this.shareReceiptsWhatsApp = false,
    this.companyCountryCode,
    this.showDisbursementSignatures = true,
    this.showPaymentSignatures = true,
    this.disbursementLegend,
    this.showDisbursementLegend = false,
    this.paymentLegend,
    this.showPaymentLegend = false,
    this.enableCapitalRestriction = true,
    this.capitalRestrictionDays = 10,
    this.reportCurrency = 'NIO',
    this.exchangeRate = 1.0,
    this.backupFrequency = 'NONE',
    this.backupRetentionDays = 30,
    this.backupOnLoanCreation = false,
    this.backupOnPayment = false,
    this.backupScheduleTime,
    this.backupCustomName,
    this.backupRetries = 3,
    this.allowManualExchangeRate = false,
    this.disbursementRateType = 'SELL',
    this.paymentRateType = 'BUY',
    this.recoveryPriority = 'CAPITAL_FIRST',
    this.collectionPlanDays = 3,
  });

  factory AppSettings.defaults() {
    final now = DateTime.now();
    return AppSettings(createdAt: now, updatedAt: now);
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) =>
      AppSettingsFactory.fromMap(map);

  final String settingsId;

  final String baseCurrency;

  final bool capitalizeUnpaidInterest;

  final int moratoriumDays;

  final String paymentApplyOrder;

  final bool deriveBiweeklyRate;

  final String receiptNextNumber;

  final String loanNextNumber;

  final double availableCapital;

  final bool validateCapital;

  final bool dailyAccrualEnabled;

  final bool allowMultipleLoans;

  final bool validateDni;

  final bool validateDniFormat;

  final String? dniMask;

  final String? companyName;

  final bool showCompanyName;

  final String? companyRuc;

  final bool showCompanyRuc;

  final String? companyPhone;

  final bool showCompanyPhone;

  final String? companyCell;

  final bool showCompanyCell;

  final String? companyWhatsapp;

  final bool showCompanyWhatsapp;

  final String? companyAddress;

  final bool showCompanyAddress;

  final String? companyLogoPath;

  final bool showCompanyLogo;

  final String? backupPath;

  final bool shareReceiptsWhatsApp;

  final String? companyCountryCode;

  final bool showDisbursementSignatures;

  final bool showPaymentSignatures;

  final String? disbursementLegend;

  final bool showDisbursementLegend;

  final String? paymentLegend;

  final bool showPaymentLegend;

  final bool enableCapitalRestriction;

  final int capitalRestrictionDays;

  final String reportCurrency;

  final double exchangeRate;

  final String backupFrequency;

  final int backupRetentionDays;

  final bool backupOnLoanCreation;

  final bool backupOnPayment;

  final String? backupScheduleTime;

  final String? backupCustomName;

  final int backupRetries;

  final bool allowManualExchangeRate;
  final String disbursementRateType;

  final String paymentRateType;
  final String recoveryPriority;

  final int collectionPlanDays;

  final DateTime createdAt;

  final DateTime updatedAt;
  @override
  List<Object?> get props => [
    settingsId,
    baseCurrency,
    capitalizeUnpaidInterest,
    moratoriumDays,
    paymentApplyOrder,
    deriveBiweeklyRate,
    receiptNextNumber,
    loanNextNumber,
    availableCapital,
    validateCapital,
    dailyAccrualEnabled,
    allowMultipleLoans,
    validateDni,
    validateDniFormat,
    dniMask,
    companyName,
    showCompanyName,
    companyRuc,
    showCompanyRuc,
    companyPhone,
    showCompanyPhone,
    companyCell,
    showCompanyCell,
    companyWhatsapp,
    showCompanyWhatsapp,
    companyAddress,
    showCompanyAddress,
    companyLogoPath,
    showCompanyLogo,
    backupPath,
    shareReceiptsWhatsApp,
    companyCountryCode,
    showDisbursementSignatures,
    showPaymentSignatures,
    disbursementLegend,
    showDisbursementLegend,
    paymentLegend,
    showPaymentLegend,
    enableCapitalRestriction,
    capitalRestrictionDays,
    reportCurrency,
    exchangeRate,
    backupFrequency,
    backupRetentionDays,
    backupOnLoanCreation,
    backupOnPayment,
    backupScheduleTime,
    backupCustomName,
    backupRetries,
    allowManualExchangeRate,
    disbursementRateType,
    paymentRateType,
    recoveryPriority,
    collectionPlanDays,
    createdAt,
    updatedAt,
  ];
}
