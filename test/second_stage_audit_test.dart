import 'package:flutter_test/flutter_test.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';

void main() {
  group('Auditoría de segunda etapa', () {
    test('formatea montos con separadores de miles', () {
      expect(
        CurrencyUtils.formatAmount(1234567.8, currencyCode: 'NIO'),
        '1,234,567.80',
      );
    });

    test('respeta la precisión de monedas sin decimales', () {
      expect(CurrencyUtils.formatAmount(1234567, currencyCode: 'JPY'), '1,234,567');
    });

    test('conserva el signo de montos negativos', () {
      expect(CurrencyUtils.formatAmount(-1250.5, currencyCode: 'USD'), '-1,250.50');
    });
  });
}
