import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/theme_provider.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/presentation/router.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize FFI for Desktop (Windows/Linux/MacOS)
  if (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Catch Flutter errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Error log for debugging
    debugPrint('[Flutter Engine Error] ${details.exception}');
  };

  // Custom error widget for release mode
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return _LocalizedErrorWidget(details: details);
  };

  runApp(const ProviderScope(child: PrestamosApp()));
}

/// Widget principal de la aplicaciÃƒÂ³n con soporte para tema dinÃƒÂ¡mico y localizaciÃƒÂ³n.
class PrestamosApp extends ConsumerWidget {
  /// Crea una instancia de [PrestamosApp].
  const PrestamosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch theme mode for reactive updates
    final themeMode = ref.watch(themeModeProvider);
    // Watch locale for reactive updates
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => S.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocales.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        // 1. Check for more specific match (languageCode + countryCode)
        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode &&
              supportedLocale.countryCode == locale?.countryCode) {
            return supportedLocale;
          }
        }

        // 2. Check for language code match
        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }

        // 3. Fallback to English (Default)
        return AppLocales.en;
      },
      routerConfig: appRouter,
    );
  }
}

class _LocalizedErrorWidget extends StatelessWidget {
  const _LocalizedErrorWidget({required this.details});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.danger,
                size: 48,
              ),
              const SizedBox(height: 16),
              AppText(
                S.of(context).appErrorTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              AppText(
                S.of(context).genericError(details.exception.toString()),
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
