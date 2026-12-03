/// Utility to map country codes to currency codes
class CurrencyUtils {
  /// Símbolo usado mientras aún no se ha cargado la configuración monetaria.
  static const String defaultDisplaySymbol = r'$';

  /// Obtiene el código de moneda a partir del código de país (ISO 3166-1 alpha-2).
  static String getCurrencyCodeFromCountry(String? countryCode) {
    if (countryCode == null) return 'USD';

    // Common mappings (Expanded as needed)
    const map = {
      'NI': 'NIO', // Nicaragua
      'US': 'USD', // USA
      'CR': 'CRC', // Costa Rica
      'HN': 'HNL', // Honduras
      'GT': 'GTQ', // Guatemala
      'MX': 'MXN', // Mexico
      'CO': 'COP', // Colombia
      'PE': 'PEN', // Peru
      'ES': 'EUR', // Spain
      'SV': 'USD', // El Salvador (USD)
      'PA': 'USD', // Panama (USD/PAB)
      'EC': 'USD', // Ecuador (USD)
    };

    return map[countryCode.toUpperCase()] ?? 'USD';
  }

  /// Get currency symbol from currency code
  static String getCurrencySymbol(String currencyCode) {
    const symbols = {
      'NIO': r'C$',
      'USD': r'$',
      'EUR': '€',
      'CRC': '₡',
      'HNL': 'L',
      'GTQ': 'Q',
      'MXN': r'$',
      'COP': r'$',
      'PEN': 'S/',
    };
    return symbols[currencyCode.toUpperCase()] ?? currencyCode;
  }

  /// Get decimal precision for a currency (Default 2)
  static int getCurrencyPrecision(String currencyCode) {
    // In the future, this can be loaded from AppSettings or a DB table.
    // For now, most supported currencies use 2 decimals.
    // Exceptions like JPY (0) or BHD (3) can be added here.
    const precisions = {
      'CLF': 4, // Example: Fundos in Chile
      'JPY': 0, // Yen
      'BHD': 3, // Bahrain Dinar
      'KWD': 3, // Kuwait Dinar
      'OMR': 3, // Oman Rial
      'TND': 3, // Tunisian Dinar
    };
    return precisions[currencyCode.toUpperCase()] ?? 2;
  }

  /// Formatea un monto con separadores de miles y precisión de la moneda.
  ///
  /// La aplicación utiliza coma para miles y punto para decimales en sus
  /// vistas operativas. La regla vive aquí para evitar formatos divergentes.
  static String formatAmount(double amount, {required String currencyCode}) {
    final precision = getCurrencyPrecision(currencyCode);
    final absolute = amount.abs().toStringAsFixed(precision);
    final parts = absolute.split('.');
    final digits = parts.first;
    final grouped = digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]},',
    );
    final formatted = precision == 0 ? grouped : '$grouped.${parts[1]}';
    return amount < 0 ? '-$formatted' : formatted;
  }
}
