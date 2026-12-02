import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _TestLocaleNotifier extends LocaleNotifier {
  _TestLocaleNotifier(Locale initialLocale) {
    state = initialLocale;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('PrestamosApp renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localeProvider.overrideWith(
            (ref) => _TestLocaleNotifier(AppLocales.es),
          ),
        ],
        child: const PrestamosApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(PrestamosApp), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('PrestamosApp changes visible navigation language', (
    WidgetTester tester,
  ) async {
    final localeNotifier = _TestLocaleNotifier(AppLocales.es);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localeProvider.overrideWith((ref) => localeNotifier)],
        child: const PrestamosApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Inicio'), findsOneWidget);

    localeNotifier.state = AppLocales.en;
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });
}
