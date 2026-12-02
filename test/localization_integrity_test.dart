import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';

void main() {
  final esFile = File('lib/l10n/app_es.arb');
  final enFile = File('lib/l10n/app_en.arb');

  test('Spanish and English catalogs have the same message keys', () {
    final es = jsonDecode(esFile.readAsStringSync()) as Map<String, dynamic>;
    final en = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;

    final esKeys = es.keys.where((key) => !key.startsWith('@')).toSet();
    final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();

    expect(
      enKeys.difference(esKeys),
      isEmpty,
      reason: 'Keys missing in Spanish: ${enKeys.difference(esKeys)}',
    );
    expect(
      esKeys.difference(enKeys),
      isEmpty,
      reason: 'Keys missing in English: ${esKeys.difference(enKeys)}',
    );

    for (final key in esKeys) {
      final hasPlaceholders =
          RegExp(r'\{\w+\}').hasMatch(es[key]?.toString() ?? '') ||
          RegExp(r'\{\w+\}').hasMatch(en[key]?.toString() ?? '');
      if (hasPlaceholders) {
        expect(
          es.containsKey('@$key'),
          isTrue,
          reason: 'Missing Spanish placeholder metadata for $key',
        );
        expect(
          en.containsKey('@$key'),
          isTrue,
          reason: 'Missing English placeholder metadata for $key',
        );
      }
    }
  });

  test('PDF generation does not force a language', () {
    final source = File(
      'lib/services/pdf_generator_service.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("S.delegate.load(const Locale('es'))")));
  });

  test(
    'generated catalogs resolve distinct Spanish and English UI text',
    () async {
      final es = await S.delegate.load(AppLocales.es);
      final en = await S.delegate.load(AppLocales.en);

      expect(es.settings, 'Configuraciones');
      expect(en.settings, 'Settings');
      expect(es.currencyCalculator, isNot(en.currencyCalculator));
      expect(es.reportsMenu, isNot(en.reportsMenu));
    },
  );
}
