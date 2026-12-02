part of 'currency_service.dart';

/// Compatibilidad de tasas y agregaciÃ³n multi-moneda.
mixin CurrencyLegacyMethods {
  /// Repositorio de tasas de cambio.
  ExchangeRateRepository get _exchangeRateRepo;

  /// Ajustes monetarios activos.
  AppSettings get _settings;

  /// Obtiene la tasa de hoy con su dirección de conversión.
  Future<({double rate, bool isDirect})?> getTodayRateWithDirection(
    String source,
    String target,
  );

  /// Verifica si existe una tasa válida para hoy.
  Future<bool> hasTodayRate(String source, String target);

  // LEGACY METHODS (for backward compatibility)
  // ============================================

  /// Obtiene la tasa de cambio entre dos monedas para un tipo dado (BUY, SELL, MID).
  Future<double> getRate(
    String source,
    String target, {
    String type = 'MID',
  }) async {
    if (source == target) return 1.0;
    final todayRate = await _exchangeRateRepo.getTodayRate(source, target);
    if (todayRate != null) {
      switch (type) {
        case 'BUY':
          return todayRate.buyRate;
        case 'SELL':
          return todayRate.sellRate;
        case 'MID':
        default:
          return todayRate.averageRate;
      }
    }
    final reverseToday = await _exchangeRateRepo.getTodayRate(target, source);
    if (reverseToday != null) {
      switch (type) {
        case 'BUY':
          return reverseToday.sellRate > 0 ? reverseToday.sellRate : 1.0;
        case 'SELL':
          return reverseToday.buyRate > 0 ? reverseToday.buyRate : 1.0;
        case 'MID':
        default:
          return reverseToday.averageRate > 0 ? reverseToday.averageRate : 1.0;
      }
    }
    final latestRate = await _exchangeRateRepo.getLatestRate(source, target);
    if (latestRate != null) {
      switch (type) {
        case 'BUY':
          return latestRate.buyRate;
        case 'SELL':
          return latestRate.sellRate;
        case 'MID':
        default:
          return latestRate.averageRate;
      }
    }
    return 1.0;
  }

  /// Obtiene la tasa de cambio para desembolsos configurada en los ajustes.
  Future<double> getDisbursementRate(String source, String target) async {
    return getRate(source, target, type: _settings.disbursementRateType);
  }

  /// Obtiene la tasa de cambio actual (MID) entre dos monedas.
  Future<double> getCurrentRate(String source, String target) async {
    return getRate(source, target);
  }

  /// Obtiene la tasa de cambio para pagos configurada en los ajustes.
  Future<double> getPaymentRate(String source, String target) async {
    return getRate(source, target, type: _settings.paymentRateType);
  }

  /// Aggregate amounts from multiple currencies into Display Currency.
  /// Uses ISO 4217 Banking Standard:
  /// 1. Normalize each amount to Base Currency
  /// 2. Sum all normalized values
  /// 3. Convert total to Display Currency
  Future<double> aggregateMultiCurrencyToDisplay(
    Map<String, double> amountsByCurrency,
    CurrencyContext context,
  ) async {
    double totalInBase = 0;
    final baseCurrency = context.baseCurrency.code;

    // Phase 1: Normalize all amounts to Base Currency
    for (final entry in amountsByCurrency.entries) {
      final fromCode = entry.key;
      final amount = entry.value;

      if (fromCode == baseCurrency) {
        // Already in base currency
        totalInBase += amount;
      } else {
        // Need to convert to base using direction-aware logic
        final rateResult = await getTodayRateWithDirection(
          fromCode,
          baseCurrency,
        );
        if (rateResult != null && rateResult.rate > 0) {
          totalInBase += FinanceEngine.convertWithDirection(
            amount,
            rateResult.rate,
            isDirect: rateResult.isDirect,
          );
        }
        // If no rate, skip this amount (silent fallback)
      }
    }

    // Phase 2: Convert total to Display Currency
    if (context.isSameCurrency) {
      return totalInBase;
    }

    final displayRateResult = await getTodayRateWithDirection(
      baseCurrency,
      context.displayCurrency.code,
    );

    if (displayRateResult == null || displayRateResult.rate <= 0) {
      return totalInBase; // Fallback to base if no rate
    }

    return FinanceEngine.convertWithDirection(
      totalInBase,
      displayRateResult.rate,
      isDirect: displayRateResult.isDirect,
    );
  }

  /// Backward-compatible alias for aggregateMultiCurrencyToDisplay
  Future<double> sumToDisplay(
    Map<String, double> amountsByCurrency,
    CurrencyContext context,
  ) => aggregateMultiCurrencyToDisplay(amountsByCurrency, context);

  /// Aggregate amounts from multiple currencies into Base Currency only.
  /// This is Phase 1 of aggregateMultiCurrencyToDisplay - stops before display conversion.
  Future<double> aggregateMultiCurrencyToBase(
    Map<String, double> amountsByCurrency,
    CurrencyContext context,
  ) async {
    double totalInBase = 0;
    final baseCurrency = context.baseCurrency.code;

    for (final entry in amountsByCurrency.entries) {
      final fromCode = entry.key;
      final amount = entry.value;

      if (fromCode == baseCurrency) {
        totalInBase += amount;
      } else {
        final rateResult = await getTodayRateWithDirection(
          fromCode,
          baseCurrency,
        );
        if (rateResult != null && rateResult.rate > 0) {
          totalInBase += FinanceEngine.convertWithDirection(
            amount,
            rateResult.rate,
            isDirect: rateResult.isDirect,
          );
        }
      }
    }
    return totalInBase;
  }

  /// Verifica si existe una tasa de cambio registrada para el día de hoy.
  Future<bool> hasRateForToday(String source, String target) async {
    return hasTodayRate(source, target);
  }
}
