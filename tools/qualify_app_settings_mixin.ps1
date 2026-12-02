$file = 'lib/data/models/app_settings_serialization.dart'
$text = Get-Content -LiteralPath $file -Raw
$text = $text.Replace('mixin AppSettingsSerialization {', "mixin AppSettingsSerialization {`n  AppSettings get _settings => this as AppSettings;")
$text = $text.Replace('this.', '_settings.')
$toMapStart = $text.IndexOf('  Map<String, dynamic> toMap()')
$toMapEnd = $text.IndexOf('  /// Copy with modifications', $toMapStart)
$before = $text.Substring(0, $toMapStart)
$map = $text.Substring($toMapStart, $toMapEnd - $toMapStart)
$after = $text.Substring($toMapEnd)
$fields = @('settingsId','baseCurrency','capitalizeUnpaidInterest','moratoriumDays','paymentApplyOrder','deriveBiweeklyRate','receiptNextNumber','loanNextNumber','availableCapital','validateCapital','dailyAccrualEnabled','allowMultipleLoans','validateDni','validateDniFormat','dniMask','companyName','showCompanyName','companyRuc','showCompanyRuc','companyPhone','showCompanyPhone','companyCell','showCompanyCell','companyWhatsapp','showCompanyWhatsapp','companyAddress','showCompanyAddress','companyLogoPath','showCompanyLogo','backupPath','shareReceiptsWhatsApp','companyCountryCode','showDisbursementSignatures','showPaymentSignatures','disbursementLegend','showDisbursementLegend','paymentLegend','showPaymentLegend','enableCapitalRestriction','capitalRestrictionDays','reportCurrency','exchangeRate','backupFrequency','backupRetentionDays','backupOnLoanCreation','backupOnPayment','backupScheduleTime','backupCustomName','backupRetries','allowManualExchangeRate','disbursementRateType','paymentRateType','recoveryPriority','collectionPlanDays','createdAt','updatedAt')
foreach ($field in $fields) { $map = [regex]::Replace($map, "(:\s*)$field\b", '${1}_settings.' + $field) }
$text = $before + $map + $after
$text = [regex]::Replace($text, '(?s)(double getRemainingCapital.*?\{)(.*?)(\n  \})', '$1$2'.Replace('availableCapital', '_settings.availableCapital')+'$3')
[IO.File]::WriteAllText((Resolve-Path $file), $text, [Text.UTF8Encoding]::new($false))
