import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presentation screens use centralized UI colors', () {
    final root = Directory('lib/features');
    final violations = <String>[];

    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsStringSync().split('\n');
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index];
        if (RegExp(r'(?<!App)\bColors\.|Color\(0x').hasMatch(line)) {
          violations.add('${entity.path}:${index + 1}: $line');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Use AppColors or Theme.of(context).colorScheme for screen UI colors.',
    );
  });

  test('presentation screens do not force a locale', () {
    final root = Directory('lib/features');
    final violations = <String>[];

    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final content = entity.readAsStringSync();
      if (content.contains("'es_NI'") || content.contains('"es_NI"')) {
        violations.add(entity.path);
      }
    }

    expect(violations, isEmpty);
  });

  test('project UI code does not force the Spanish locale', () {
    final root = Directory('lib');
    final violations = <String>[];

    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          entity.path.contains(
            '${Platform.pathSeparator}l10n${Platform.pathSeparator}',
          )) {
        continue;
      }
      final content = entity.readAsStringSync();
      if (content.contains("'es_NI'") || content.contains('"es_NI"')) {
        violations.add(entity.path);
      }
    }

    expect(violations, isEmpty);
  });

  test('shared Flutter UI code does not use direct color literals', () {
    final roots = [
      Directory('lib/presentation'),
      Directory('lib/core/widgets'),
    ];
    final violations = <String>[];
    final directColor = RegExp(r'(?<!App)\bColors\.|Color\(0x');

    for (final root in roots) {
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final lines = entity.readAsStringSync().split('\n');
        for (var index = 0; index < lines.length; index++) {
          if (directColor.hasMatch(lines[index])) {
            violations.add('${entity.path}:${index + 1}');
          }
        }
      }
    }

    expect(violations, isEmpty);
  });

  test('application code keeps UI colors out of feature layers', () {
    final root = Directory('lib');
    final violations = <String>[];
    final directColor = RegExp(r'(?<!App)\bColors\.|Color\(0x');

    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith('.dart') ||
          entity.path.contains(
            '${Platform.pathSeparator}l10n${Platform.pathSeparator}',
          ) ||
          entity.path.endsWith('app_colors.dart') ||
          entity.path.endsWith('pdf_generator_service.dart')) {
        continue;
      }
      final lines = entity.readAsStringSync().split('\n');
      for (var index = 0; index < lines.length; index++) {
        if (directColor.hasMatch(lines[index])) {
          violations.add('${entity.path}:${index + 1}');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Feature code must use AppColors or Theme color tokens.',
    );
  });

  test('domain services do not contain user-facing Spanish messages', () {
    final paymentService = File(
      'lib/services/payment_service.dart',
    ).readAsStringSync();
    final pdfService = File(
      'lib/services/pdf_generator_service.dart',
    ).readAsStringSync();

    expect(paymentService, isNot(contains('No se puede')));
    expect(paymentService, isNot(contains('Préstamo cerrado')));
    expect(pdfService, isNot(contains("['Concepto', 'Monto']")));
    expect(pdfService, isNot(contains('Otros/Fees')));
  });

  test('plan money inputs resolve their symbol from selected currency', () {
    final planForm = File(
      'lib/features/settings/plan_form_financial_view.dart',
    ).readAsStringSync();

    expect(planForm, contains('currencyCode: _selectedCurrencyCode'));
    expect(planForm, contains('AppMoneyField'));
    expect(planForm, isNot(contains('Icons.attach_money')));
  });

  test('reported UI regressions remain centralized and non-placeholder', () {
    final monetarySettings = File(
      'lib/features/settings/monetary_settings_screen.dart',
    ).readAsStringSync();
    final loanSubmission = File(
      'lib/features/loans/loan_form_submission.dart',
    ).readAsStringSync();
    final customerItems = File(
      'lib/features/customers/customers_screen_items.dart',
    ).readAsStringSync();

    expect(monetarySettings, contains('if (_availableCapital > 0)'));
    expect(monetarySettings, contains('_capitalController.clear()'));
    expect(loanSubmission, isNot(contains(r"'El monto C\$")));
    expect(
      customerItems,
      isNot(contains('contrastTextColor ?? theme.colorScheme.outline')),
    );
  });
}
